#!/usr/bin/env python3
"""Render test of the reports of a programme with area cards (E20-D12).

Run from the project root:

    python3 tests/area-cards-reports.py

The test renders reports of test home N1 (ismsa_nq41qqwn) with the
cyberismo command-line tool, and checks that the output has the expected
text. The .lp tests check the calculations, but they cannot see what a
report renders. The test does not change the project.

The test passes when it prints "PASS" and exits with 0.
"""
import json
import os
import subprocess
import sys
import tempfile

# (report, card, text that the output must contain, what the check means)
CHECKS = [
    ('homeDashboard', 'ismsa_nq41qqwn', '4 cards of evidence are not in their places yet',
     'the dashboard of N1 shows the notice of the button "Move the cards"'),
    ('homeDashboard', 'ismsa_nq41qqwn', '3 lists are not under their area cards yet',
     'the notice counts the lists Risks, Incidents, and Compliance requirements that are still on the home'),
    ('areaPage', 'ismsa_ci61mi74', 'activity_ismsa_egy50w0a',
     'the Risks card shows the activity of its list that is in no step'),
    ('areaPage', 'ismsa_ci61mi74', 'Add an activity',
     'the Risks card has the button that adds an activity to its list'),
    ('dashboard', 'ismsa_nq41qqwn', '<<ismsa_4c00ahul>>',
     'the table of "Owners and status" has a row for the Assets card'),
    ('homeContent', 'ismsa_nq41qqwn', 'Owners and status',
     'the home card shows "Owners and status", because the Activities lists are hidden'),
    ('homeDocuments', 'ismsa_z2b44k4i', 'ismsa_lfrehnrd',
     'the Documents list shows the activity of a document under an area card'),
]


def render(report, card, folder):
    params = os.path.join(folder, 'params.json')
    with open(params, 'w') as f:
        json.dump({'name': 'ismsa/reports/' + report,
                   'parameters': {'cardKey': card}}, f)
    r = subprocess.run(['cyberismo', 'report', params],
                       capture_output=True, text=True)
    return r.stdout + r.stderr


def main():
    failures = []
    cache = {}
    reported = set()
    with tempfile.TemporaryDirectory() as folder:
        for report, card, text, meaning in CHECKS:
            key = (report, card)
            if key not in cache:
                cache[key] = render(report, card, folder)
            if 'rror' in cache[key] and key not in reported:
                reported.add(key)
                failures.append(f'{report} on {card}: the output has an error')
            if text not in cache[key]:
                failures.append(f'{report} on {card}: {meaning} ("{text}" not found)')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
