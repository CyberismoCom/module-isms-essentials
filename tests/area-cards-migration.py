#!/usr/bin/env python3
"""Migration test of the button "Add the area cards" (E20-D12).

Run from the project root:

    python3 tests/area-cards-migration.py

The test copies the cards and the resources of the project to a temporary
folder. For each test programme, it runs the programs of the button of the
dashboard (ismsa/reports/homeContent) one after the other, as the app does, and
applies their effects with the cyberismo command-line tool. Then it checks the
programme:

- the programme has five area cards (E20-D18), and nothing is left to move or to rank
- each activity of a step is in the list "Activities" of its area, and these
  lists are hidden
- each list is under the area card that owns it, and only Tasks and Documents
  stay at the top (E20-D19)
- the progress of the areas, the assessments of the activities, "Needs
  attention", and the due reviews are the same as before the click.

The test programmes are S5, with the area pages of a development version before 1.17.0, and L1, an
older programme with all libraries. The test takes a few minutes.

The test passes when it prints "PASS" and exits with 0.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

HOMES = {
    'ismsa_cqt2nqt9': 'S5',
    'ismsa_g04dsanv': 'L1',
}
BUTTON = 'Add the area cards'

# Facts that must not change when the button moves the cards
SNAPSHOT = '''
result(("progress", A, V)) :- ismsa_homeAreaProgress(HOME, A, V).
result(("assessment", C, V)) :-
    ismsa_closestHome(C, HOME),
    base_projectCardType(C, "ismsa/cardTypes/internalControl"),
    field(C, "base/fieldTypes/assessment", V).
result(("attention", C)) :- ismsa_homeActivityAttention(HOME, C).
result(("due", R)) :- ismsa_homeReviewDue(HOME, R, _, _, _).
'''

# Facts that show a fault after the click
INVARIANTS = '''
result(("no area cards")) :- not ismsa_homeHasTopAreaCards(HOME).
result(("area cards", N)) :- N = #count { P : ismsa_homeAreaCard(HOME, _, P) }, N != 5.
result(("still a target")) :- ismsa_homeNeedsTopAreaCards(HOME).
result(("activity to move", C, T)) :- ismsa_activityToMove(HOME, C, T).
result(("list to move", C, T)) :- ismsa_listToMove(HOME, C, T).
result(("central list to move", C, T)) :- ismsa_centralListToMove(HOME, C, T).
result(("evidence to move", C, T)) :- ismsa_evidenceToMove(HOME, C, T).
result(("rank pending", C, A)) :- ismsa_homeRegisterRank(HOME, C, A).
result(("rank first pending", C)) :- ismsa_homeRegisterRankFirst(HOME, C).
result(("step activity not in its list", C)) :-
    ismsa_homeStepControl(HOME, _, _, C),
    ismsa_activityParent(HOME, C, L),
    not parent(C, L).
result(("step activity has no list", C)) :-
    ismsa_homeStepControl(HOME, _, _, C),
    not ismsa_activityParent(HOME, C, _).
result(("area card without its list", P)) :-
    ismsa_homeAreaCard(HOME, _, P),
    not ismsa_areaActivityList(P, _).
result(("list not under its area card", L)) :-
    ismsa_listArea(I, A),
    field(L, "base/fieldTypes/identifier", I),
    ismsa_closestHome(L, HOME),
    ismsa_homeAreaCard(HOME, A, P),
    not parent(L, P).
result(("list at the top", L, I)) :-
    parent(L, HOME),
    base_projectCardType(L, T),
    T != "ismsa/cardTypes/areaPage",
    field(L, "base/fieldTypes/identifier", I),
    I != "ismsa_register_isms-tasks",
    I != "ismsa_register_processes".
result(("old area page shown", P)) :-
    base_projectCardType(P, "ismsa/cardTypes/areaPage"),
    ismsa_closestHome(P, HOME),
    not parent(P, HOME),
    not hiddenInTreeView(P).
result(("area list shown", L)) :-
    ismsa_areaActivityList(P, L),
    parent(P, HOME),
    not hiddenInTreeView(L).
'''


def run(cmd, cwd):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"{' '.join(cmd)} failed: {r.stdout[-300:]} {r.stderr[-300:]}")
    return r.stdout


def results(project, program, home):
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, 'program.lp')
        with open(path, 'w') as f:
            f.write(program.replace('HOME', home))
        out = run(['cyberismo', 'calc', 'run', path], project)
    data = json.loads(out)
    if data.get('error'):
        raise RuntimeError(data['error'])
    return sorted(r['key'] for r in data['results'])


def button_programs(project):
    text = open(os.path.join(project, '.cards/local/reports/homeContent/index.adoc.hbs')).read()
    start = text.index('"buttonLabel": "%s"' % BUTTON)
    block = text[start:text.index('{{/action}}', start)]
    return re.findall(r'\{\{#quoted\}\}(.*?)\{\{/quoted\}\}', block, re.S)


def click(project, home):
    for program in button_programs(project):
        rules = []
        for line in program.replace('{{{cardKey}}}', 'HOME').strip().splitlines():
            head, body = line.strip().split(':-', 1)
            head = head.strip()
            name, args = head[:head.index('(')], head[head.index('(') + 1:-1]
            rules.append(f'result(("{name}", {args})) :- {body.strip()}')
        for key in results(project, '\n'.join(rules) + '\n', home):
            parts = [p.strip().strip('"') for p in key.strip('()').split(',')]
            name, args = parts[0], parts[1:]
            if name == 'create':
                run(['cyberismo', 'create', 'card', args[1], args[0]], project)
            elif name == 'move':
                run(['cyberismo', 'move', args[0], args[1]], project)
            elif name == 'rank':
                run(['cyberismo', 'rank', 'card', args[0], args[1]], project)
            elif name == 'rankFirst':
                run(['cyberismo', 'rank', 'card', args[0], 'first'], project)
            else:
                raise RuntimeError(f'unknown effect {name}')


def main():
    failed = False
    with tempfile.TemporaryDirectory(prefix='ismsa-migration-') as folder:
        project = os.path.join(folder, 'project')
        for name in ('.cards', 'cardRoot'):
            shutil.copytree(name, os.path.join(project, name))
        for home, name in HOMES.items():
            before = results(project, SNAPSHOT, home)
            if not any(k.startswith('(progress') for k in before):
                print(f'FAIL {name}: no progress before the click')
                failed = True
            click(project, home)
            after = results(project, SNAPSHOT, home)
            for key in sorted(set(before) ^ set(after)):
                print(f"FAIL {name}: {'lost' if key in before else 'new'} {key}")
                failed = True
            for key in results(project, INVARIANTS, home):
                print(f'FAIL {name}: {key}')
                failed = True
    print('FAIL' if failed else 'PASS')
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
