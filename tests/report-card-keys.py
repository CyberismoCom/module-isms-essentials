#!/usr/bin/env python3
"""Check the card key in the loops of the report templates.

Run from the project root:

    python3 tests/report-card-keys.py

In a loop such as {{#each results}}, the name cardKey is a field of the item
of the loop, and it is empty when the query gives no such field. The button of
a risk then created a control without the link to the risk (2026-12-22). In a
loop, the card key of the report is ../cardKey. The app sets cardKey in an
action block, so the check skips these blocks. The command-line tool does not
render buttons, so this test reads the templates.

The test passes when it prints "PASS" and exits with 0.
"""
import glob
import os
import re
import sys

TAG = re.compile(r'\{\{\{?\s*(#\w+|/\w+|else\b|cardKey\b)[^}]*\}\}')


def problems(template):
    """The lines that use cardKey in a loop, outside an action block."""
    found = []
    blocks = []
    for match in TAG.finditer(template):
        name = match.group(1)
        if name.startswith('#'):
            blocks.append(name[1:])
        elif name.startswith('/'):
            blocks.pop()
        elif name == 'else':
            # The else part of a loop is outside the loop
            if blocks[-1] == 'each':
                blocks[-1] = 'else'
        elif 'each' in blocks and 'action' not in blocks:
            found.append(template.count('\n', 0, match.start()) + 1)
    return found


EXAMPLES = [
    ('{{#each results}}\n{{{cardKey}}}\n{{/each}}', [2]),
    ('{{cardKey}}{{#each results}}{{{../cardKey}}}{{/each}}{{cardKey}}', []),
    ('{{#each results}}{{else}}{{cardKey}}{{/each}}', []),
    ('{{#each results}}{{#action}}{{{cardKey}}}{{/action}}{{/each}}', []),
]


def main():
    failures = []
    for template, expected in EXAMPLES:
        if problems(template) != expected:
            failures.append(f'the check is wrong for the example {template!r}')
    paths = sorted(glob.glob('.cards/local/reports/*/index.adoc.hbs'))
    if not paths:
        failures.append('no report templates found: run the test from the project root')
    for path in paths:
        with open(os.path.join(os.path.dirname(path), 'query.lp.hbs'), encoding='utf-8') as f:
            if '"cardKey"' in f.read():
                continue
        with open(path, encoding='utf-8') as f:
            for line in problems(f.read()):
                failures.append(f'{path}:{line}: cardKey is empty in the loop, use ../cardKey')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
