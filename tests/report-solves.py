#!/usr/bin/env python3
"""Test that the pages of a governance programme need few solves.

Run from the project root:

    python3 tests/report-solves.py

A report with a query solves the whole project once, also when it is nested in another report. A
report with an empty query, such as a widget of the base module, needs no solve. The test reads the
reports, and checks that:

- the reports of the home card, the area cards, and the status block of an activity do not nest a
  report with a query, except the ones in ALLOWED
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
    # Only for a control outside a governance programme
    'activityStatus': {'ismsa/reports/internalControlAssessment'},
}

FOLDERS = {'ismsa': '.cards/local/reports', 'base': '.cards/modules/base/reports'}


def query(name):
    """The query of a report without its comments."""
    prefix, _, report = name.split('/')
    with open(os.path.join(FOLDERS[prefix], report, 'query.lp.hbs')) as f:
        return re.sub(r'(?m)^\s*%.*$', '', f.read()).strip()


def main():
    failures = []
    for report, allowed in ALLOWED.items():
        with open(os.path.join(FOLDERS['ismsa'], report, 'index.adoc.hbs')) as f:
            template = f.read()
        nested = re.findall(r'\{\{#report\}\}\s*"name":\s*"([^"{]+)"', template)
        if len(nested) != template.count('{{#report}}'):
            failures.append(f'{report}: a report macro does not start with a fixed name')
        for name in sorted(set(nested) - allowed):
            if query(name):
                failures.append(f'{report} nests {name}, which is one more solve')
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
