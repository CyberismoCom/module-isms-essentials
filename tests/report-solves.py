#!/usr/bin/env python3
"""Test that the pages of a governance programme need few solves.

Run from the project root:

    python3 tests/report-solves.py

A report with a query solves the whole project once, also when it is nested in another report. A
report with an empty query, such as a widget of the base module, needs no solve. The test reads the
reports, and checks that:

- the reports of the home card, the area cards, and the status block of an activity do not nest a
  report with a query, except the ones in ALLOWED. The test follows the nested reports to the end,
  so a report with an empty query cannot hide a report with a query.
- no report has a query that gives only an empty result. Such a report needs no query: write the
  template without the loop over the results.

The test passes when it prints "PASS" and exits with 0.
"""
import glob
import os
import re
import sys

# The reports that need one solve, and the nested reports with a query that they may have.
ALLOWED = {
    'homeContent': set(),
    'areaPage': set(),
    'areaContentSummary': set(),
    # Only for a control outside a governance programme. The first report nests the second one.
    'activityStatus': {'ismsa/reports/internalControlAssessment', 'ismsa/reports/evidenceAssessments'},
}

FOLDERS = {'ismsa': '.cards/local/reports', 'base': '.cards/modules/base/reports'}


def read(name, file):
    """The text of a file of a report."""
    prefix, _, report = name.split('/')
    with open(os.path.join(FOLDERS[prefix], report, file)) as f:
        return f.read()


def query(name):
    """The query of a report without its comments."""
    return re.sub(r'(?m)^\s*%.*$', '', read(name, 'query.lp.hbs')).strip()


def nested_reports(name, template=read):
    """The reports that a report nests, directly or through other reports.

    Returns a dictionary from each nested report to the report that nests it, and the reports with a
    macro that does not start with a fixed name.
    """
    parents = {}
    unclear = []
    waiting = [name]
    while waiting:
        report = waiting.pop()
        text = template(report, 'index.adoc.hbs')
        names = re.findall(r'\{\{#report\}\}\s*"name":\s*"([^"{]+)"', text)
        if len(names) != len(re.findall(r'\{\{\s*#report\b', text)):
            unclear.append(report)
        for nested in names:
            if nested not in parents:
                parents[nested] = report
                if nested != name:
                    waiting.append(nested)
    return parents, unclear


# A small set of templates to check nested_reports: "a" nests "c" through "b", and "c" nests "a"
EXAMPLE = {
    'a': '{{#report}}\n  "name": "b"\n{{/report}}',
    'b': '{{#report}} "name": "c" {{/report}}',
    'c': '{{#report}} "name": "a" {{/report}} {{#report}} "cardKey": "x", "name": "d" {{/report}}',
}


def main():
    failures = []
    if nested_reports('a', lambda name, file: EXAMPLE[name]) != ({'b': 'a', 'c': 'b', 'a': 'c'}, ['c']):
        failures.append('the check is wrong for the example')
    for report, allowed in ALLOWED.items():
        parents, unclear = nested_reports('ismsa/reports/' + report)
        for name in unclear:
            failures.append(f'{report}: a report macro in {name} does not start with a fixed name')
        for name in sorted(set(parents) - allowed):
            if query(name):
                failures.append(f'{report} nests {name} (in {parents[name]}), which is one more solve')
    for path in sorted(glob.glob(FOLDERS['ismsa'] + '/*/query.lp.hbs')):
        report = os.path.basename(os.path.dirname(path))
        if re.fullmatch(r'result\(\w+\)\.', query('ismsa/reports/' + report)):
            failures.append(f'{report}: the query gives only an empty result')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
