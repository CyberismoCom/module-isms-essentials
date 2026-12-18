#!/usr/bin/env python3
"""Render test of the reports of the list "Improvements" (E20-D20).

Run from the project root:

    python3 tests/improvements-reports.py

The test renders reports of the fixtures of tests/improvements.lp with the
cyberismo command-line tool, and checks that the output has, or does not
have, the expected text. The command-line tool does not render the action
macro of the button "Record an improvement", so the test checks the text
above the button. The test does not change the project.

The test passes when it prints "PASS" and exits with 0.
"""
import json
import os
import subprocess
import sys
import tempfile

# (report, card, extra parameters, text, expected, what the check means)
CHECKS = [
    ('recordImprovement', 'ismsa_58k57ll6', {'source': 'incident'},
     'xref:ismsa_anydtrd3.adoc[Improvements]', True,
     'the incident of test home I1 records improvements in the list of its own programme, and not in the list of test home A (ismsa_2i5n47c6), whose card key comes first'),
    ('recordImprovement', 'ismsa_58k57ll6', {'source': 'incident'},
     '<<ismsa_yv0b2ykc>> (Open)', True,
     'the incident of test home I1 lists the improvement that was recorded from it (I1-A)'),
    ('recordImprovement', 'ismsa_k1cvgoyb', {'source': 'review'},
     'Record each nonconformity', False,
     'a card that is in no programme has no button'),
    ('improvements', 'ismsa_anydtrd3', {},
     '[.badge.danger]*2020-01-31*', True,
     'the table marks the due date of the overdue nonconformity'),
    ('improvements', 'ismsa_anydtrd3', {},
     '|2999-12-31', True,
     'the table shows the due date of the other nonconformity without a mark'),
    ('improvements', 'ismsa_x63t0ukk', {},
     '|<<ismsa_dopb9aqe>>', True,
     'the table names an improvement by its card key, so that the "|" in its title does not break the table'),
    ('improvements', 'ismsa_x63t0ukk', {},
     'observation | after', False,
     'the title with a "|" is not in the table text'),
    ('improvements', 'ismsa_c4q26606', {},
     'The list has no improvements yet.', True,
     'an empty list says that it has no improvements'),
    ('improvementSteps', 'ismsa_yv0b2ykc', {},
     'Handling of the nonconformity', True,
     'a nonconformity shows its steps'),
    ('improvementSteps', 'ismsa_dopb9aqe', {},
     'Handling of the nonconformity', False,
     'an observation does not show the steps of a nonconformity'),
    ('activityStatus', 'ismsa_aecgj8l7', {},
     'Complete the actions of the nonconformities', True,
     'the status block of the activity tells what to do with the overdue nonconformity'),
    ('activityStatus', 'ismsa_aecgj8l7', {},
     'Replace evidence', False,
     'the activity has no button that creates a second Improvements list'),
    ('homeRegisterContent', 'ismsa_anydtrd3', {'register': 'improvements'},
     '|<<ismsa_yv0b2ykc>>', True,
     'the list shows its improvements'),
]


def render(report, card, extra, folder):
    params = os.path.join(folder, 'params.json')
    parameters = {'cardKey': card}
    parameters.update(extra)
    with open(params, 'w') as f:
        json.dump({'name': 'ismsa/reports/' + report,
                   'parameters': parameters}, f)
    r = subprocess.run(['cyberismo', 'report', params],
                       capture_output=True, text=True)
    return r.stdout + r.stderr


def main():
    failures = []
    cache = {}
    reported = set()
    with tempfile.TemporaryDirectory() as folder:
        for report, card, extra, text, expected, meaning in CHECKS:
            key = (report, card, json.dumps(extra, sort_keys=True))
            if key not in cache:
                cache[key] = render(report, card, extra, folder)
            if 'rror' in cache[key] and key not in reported:
                reported.add(key)
                failures.append(f'{report} on {card}: the output has an error')
            if (text in cache[key]) != expected:
                failures.append(f'{report} on {card}: {meaning} ("{text}" '
                                f'{"not found" if expected else "found"})')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
