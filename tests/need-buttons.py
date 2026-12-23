#!/usr/bin/env python3
"""Check the buttons "Mark as needed" and "Mark as not needed" of an open activity.

Run from the project root:

    python3 tests/need-buttons.py

The area card (ismsa/reports/areaPage) and the status block of an activity
(ismsa/reports/activityStatus) each have a copy of these buttons, because each nested report with a
query is one more solve of the whole project. The command-line tool does not render buttons, so this
test reads the templates. It checks that:

- the block of the buttons is the same in both reports
- each button makes the transition that its label names, on the activity of the block
- the button "Mark as not needed" is there only when the activity has a justification
- the workflow of the activities has both transitions from the state "Open".

tests/area-cards-reports.py checks when the block and its texts show.

The test passes when it prints "PASS" and exits with 0.
"""
import json
import re
import sys

REPORTS = ['areaPage', 'activityStatus']
OPEN = '{{#if (eq this.workflowState "Open")}}'
JUSTIFIED = '{{#if this.[base/fieldTypes/justification]}}'
BUTTONS = ['Mark as needed', 'Mark as not needed']


def if_block(template, start):
    """The text of the {{#if}} block that starts with the tag start, and the text of its else part."""
    begin = template.index(start) + len(start)
    depth = 1
    middle = None
    for tag in re.finditer(r'\{\{(#if|/if|else)\b[^}]*\}\}', template[begin:]):
        if tag.group(1) == '#if':
            depth += 1
        elif tag.group(1) == '/if':
            depth -= 1
        elif depth == 1:
            middle = tag
        if depth == 0:
            end = begin + tag.start()
            if middle:
                return template[begin:begin + middle.start()], template[begin + middle.end():end]
            return template[begin:end], ''
    raise ValueError(f'the block {start} does not end')


def buttons(text):
    """The label and the program of each button in the text."""
    found = []
    for action in re.findall(r'\{\{#action\}\}(.*?)\{\{/action\}\}', text, re.S):
        label = re.search(r'"buttonLabel": "([^"]*)"', action).group(1)
        programs = re.findall(r'\{\{#quoted\}\}(.*?)\{\{/quoted\}\}', action, re.S)
        found.append((label, [' '.join(program.split()) for program in programs]))
    return found


def main():
    failures = []
    blocks = {}
    for report in REPORTS:
        with open(f'.cards/local/reports/{report}/index.adoc.hbs') as f:
            template = f.read()
        if template.count(OPEN) != 1 or template.count(JUSTIFIED) != 1:
            failures.append(f'{report}: the template does not have one block for an open activity')
            continue
        blocks[report] = if_block(template, OPEN)
        block = blocks[report][0]
        expected = [(label, [f'transition({{{{this.key}}}}, "{label}").']) for label in BUTTONS]
        if buttons(block) != expected:
            failures.append(f'{report}: the buttons are {buttons(block)}, and not {expected}')
        if JUSTIFIED not in block or buttons(if_block(block, JUSTIFIED)[0]) != expected[1:]:
            failures.append(f'{report}: "Mark as not needed" is not the button of an activity with a justification')
    if len(blocks) == len(REPORTS) and len(set(blocks.values())) != 1:
        failures.append(f'the block of an open activity is not the same in {" and ".join(REPORTS)}')
    with open('.cards/local/workflows/internalControl.json') as f:
        transitions = json.load(f)['transitions']
    for label in BUTTONS:
        if not any(t['name'] == label and 'Open' in t['fromState'] for t in transitions):
            failures.append(f'the workflow has no transition "{label}" from the state "Open"')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
