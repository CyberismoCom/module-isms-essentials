#!/usr/bin/env python3
"""Render test of the reports of a programme with area cards (E20-D12).

Run from the project root:

    python3 tests/area-cards-reports.py

The test renders reports of test homes N1 (ismsa_nq41qqwn), C1
(ismsa_yt892ym6), I1 (ismsa_9tkdylid), and others with the cyberismo command-line tool, and checks that the
output has the expected text. The .lp tests check the calculations, but they cannot see what a
report renders. The test does not change the project.

The test passes when it prints "PASS" and exits with 0.
"""
import base64
import json
import os
import re
import subprocess
import sys
import tempfile

# (report, card, text that the output must contain, what the check means)
CHECKS = [
    ('homeContent', 'ismsa_tunfxhm0', 'Information security management basics. Missing: Improvements.',
     'the notice of a partly added library in L7 names the list that the library misses'),
    ('homeDashboard', 'ismsa_nq41qqwn', '3 cards of evidence are not in their places yet',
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
    ('homeDocuments', 'ismsa_z2b44k4i', 'ismsa_4c00ahul',
     'the Documents list shows the area card that a document is under'),
    # The list Own controls of L1 (ismsa_oc1l1st1), and a risk of L1 with a control in it
    ('riskTreatmentPlan', 'ismsa_84bjwait', '<<ismsa_oc1ctrl1>>',
     'the treatment plan of a risk shows a control that is linked to the risk and not under it'),
    ('riskTreatmentPlan', 'ismsa_84bjwait', 'A new control is created in the list',
     'the treatment plan names the list of the new controls'),
    ('ownControls', 'ismsa_oc1l1st1', '<<ismsa_84bjwait>>',
     'the list Own controls shows the risk that its control mitigates'),
    # Home C1 (ismsa_yt892ym6): the content measures of Assets and Risks (E20-D15, E20-D16)
    ('homeDashboard', 'ismsa_yt892ym6', 'Asset management: 33%',
     'the tile Asset management shows the share of the assets that are evaluated'),
    ('homeDashboard', 'ismsa_yt892ym6', 'Risk management: 33%, 1 too high',
     'the tile Risk management shows the share of the open risks with a treatment plan, and the risks over the acceptable level'),
    ('areaContentSummary', 'ismsa_lqjfube6', '1 of 3 assets evaluated',
     'the card Assets shows the summary of the assets'),
    ('areaContentSummary', 'ismsa_lqjfube6', 'No classification',
     'the card Assets shows that a draft asset is not classified'),
    ('areaContentSummary', 'ismsa_lqjfube6', '1 failed check',
     'the card Assets shows the asset with a failed policy check'),
    ('areaContentSummary', 'ismsa_lqjfube6', '1 inactive asset is not counted',
     'the card Assets counts the inactive assets apart'),
    ('areaContentSummary', 'ismsa_6omm3oo3', '1 of 3 open risks have a treatment plan',
     'the card Risks shows the summary of the risks'),
    ('areaContentSummary', 'ismsa_6omm3oo3', 'Over the acceptable level (Low)',
     'the card Risks lists the risks over the acceptable level'),
    ('areaContentSummary', 'ismsa_6omm3oo3', '(Analysed)',
     'the card Risks lists the analysed risk without a treatment plan'),
    # C1 also has the list Own controls (ismsa_occ1l1st) under the card Risks. Its key sorts before
    # the key of the list Risks, so a report that takes any list of the area links to the wrong one.
    ('areaContentSummary', 'ismsa_6omm3oo3', 'ismsa_t82na2u9.adoc[Risks]',
     'the link "Risks" of the summary opens the list Risks, and not another list of the area'),
    # E20-D41: the documents are under the list Documents, and each area card lists the documents of
    # its area. In N1, the approved asset management process is still under the card Asset
    # management (ismsa_4c00ahul), and the draft one is under Documents (ismsa_z2b44k4i).
    ('areaPage', 'ismsa_4c00ahul', '.Documents of this area',
     'an area card lists the documents of its area'),
    ('areaPage', 'ismsa_4c00ahul', '|<<ismsa_6pui5jrd>>',
     'an area card lists a document under Documents that is evidence of an activity of the area'),
    ('areaPage', 'ismsa_4c00ahul', 'The documents of all areas are in the list <<ismsa_z2b44k4i>>',
     'an area card points to the list Documents'),
    ('homeDocuments', 'ismsa_z2b44k4i', '|<<ismsa_6pui5jrd>>\n|Draft\n|<<ismsa_4c00ahul>>',
     'the Documents list shows the area of a document under it, from its activity'),
    ('installLibraries', 'ismsa_nq41qqwn', 'The lists go to their area cards',
     'the library button says where its lists go'),
    ('homeDashboard', 'ismsa_9tkdylid', 'Work done in each area. Click a tile to open the area.',
     'the legend is short, so that the tiles do not cut it off'),
    ('homeDocuments', 'ismsa_6zjh4vyd', 'has no current documents yet',
     'the empty Documents card says where the documents are'),
    ('homeDocuments', 'ismsa_wx1u7gyh', '<<ismsa_m72tyk05>>, <<ismsa_kw2h7vr9>>',
     'a document of two activities shows both activities, for example the training and awareness plan'),
    # E20-D31: each step of "All steps" names the area card of its activity. Home L7 (ismsa_tunfxhm0)
    # has all libraries. The training is in the group "Plan continuous improvement", but in the
    # area Foundation.
    ('gettingStarted', 'ismsa_tunfxhm0', '[Run security training and awareness] (not started, area Foundation)',
     'a step names its area, also when the area is not the area of most steps of its group'),
    ('gettingStarted', 'ismsa_tunfxhm0', '[Handle nonconformities and improvements] (not started, area Evaluation and improvement)',
     'a step names its area'),
    # E20 I6: L10 (ismsa_85xta2fg) answers "yes" only to the AI question. Step 5 says why it adds
    # the asset and risk management library.
    ('homeSetUp', 'ismsa_85xta2fg', 'Asset and risk management (needed by AI use basics), AI use basics',
     'step 5 names the library that needs an included library'),
    # E20 I5: L1 (ismsa_g04dsanv) has no ISO/IEC 27001 library, so the coverage asks to add it
    ('homeLibraryCoverage', 'ismsa_g04dsanv', 'Add the ISO/IEC 27001 library for these',
     'the coverage asks to add the ISO/IEC 27001 library when the programme does not have it'),
    # E20-D34 (N5): without the ISO/IEC 27001 library, the coverage keeps the text of a starter kit.
    ('homeContent', 'ismsa_g04dsanv', 'It does not mean ready for certification',
     'the coverage of L1 says that the programme is not ready for certification'),
    ('homeContent', 'ismsa_g04dsanv', 'These are in the ISO/IEC 27001 library.',
     'the coverage of L1 says that the ISO/IEC 27001 library has the work for certification'),
    # E20-D34 (N4): the check of an empty list has the neutral chip "Not started" in the status block
    # and on the area card, and another check of the activity has the red chip "Needs attention".
    ('activityStatus', 'ismsa_8xhe1nv1', '* [.badge.neutral]*Not started* The Risks list of this governance programme has no risks.',
     'the status block of the risk activity of N1 shows the check of the empty Risks list with a neutral chip'),
    ('areaPage', 'ismsa_ci61mi74', '* [.badge.neutral]*Not started* The Risks list of this governance programme has no risks.',
     'the Risks card of N1 shows the check of the empty Risks list with a neutral chip'),
    ('activityStatus', 'ismsa_t9byp5bg', '* [.badge.danger]*Needs attention* Some risks in the Risks list are still open.',
     'the status block of the risk activity of L1 shows a check that is not of an empty list with a red chip'),
]

# (report, card, parameters, text that the output must contain, what the check means)
WITH_PARAMETERS = [
    # E20-D30 (M1): L7 has the activity "Handle nonconformities and improvements", but not the
    # Improvements list. The notice names the library that is partly added.
    ('homeSetUp', 'ismsa_tunfxhm0', {'notice': True},
     'does not have all the content of this library that you chose: Information security management basics',
     'the notice names a library that is partly added'),
    # L5 (ismsa_qu1v00mj) has an open question and two libraries that are not added in full. The
    # notice shows both, so that the open question does not hide the libraries.
    ('homeSetUp', 'ismsa_qu1v00mj', {'notice': True}, '*Answers:*',
     'the notice shows the open question'),
    ('homeSetUp', 'ismsa_qu1v00mj', {'notice': True}, 'these libraries that you chose: Asset and risk management, NIS2 basics',
     'the notice shows the libraries also while a question is open'),
    # E20-D41: the Documents card of a programme with area cards has the buttons that create
    # documents.
    ('homeRegisterContent', 'ismsa_6zjh4vyd', {'register': 'processes'}, 'Add other documents here',
     'the Documents card of a programme with area cards has the buttons that create documents'),
]

# (report, card, parameters, text that the output must not contain, what the check means)
ABSENT = [
    # E20-D34 (N5): only a programme with the ISO/IEC 27001 library names the certification body.
    ('homeContent', 'ismsa_g04dsanv', {}, 'certification body',
     'the coverage of L1, without the ISO/IEC 27001 library, does not say that the library covers the clauses'),
    ('homeSetUp', 'ismsa_b9ndxx9h', {}, '(needed by',
     'step 5 of L11 gives no reason, because L11 answers "yes" to the question about the asset risks'),
    ('areaPage', 'ismsa_lqjfube6', {}, 'Write a policy, a process, or a plan of this area here',
     'an area card has no buttons that create documents: they are on the list Documents (E20-D41)'),
    ('installLibraries', 'ismsa_nq41qqwn', {}, 'area cards Asset management and Risk management',
     'the lists of the information security management library go to Foundation and to Evaluation and improvement, so the text does not name Assets and Risks'),
]


def render(report, card, folder, parameters=None):
    params = os.path.join(folder, 'params.json')
    with open(params, 'w') as f:
        json.dump({'name': 'ismsa/reports/' + report,
                   'parameters': {'cardKey': card, **(parameters or {})}}, f)
    r = subprocess.run(['cyberismo', 'report', params],
                       capture_output=True, text=True)
    out = r.stdout + r.stderr
    # The widgets are SVG images. Their labels are in the aria-label attributes, and the legend
    # is in text elements.
    for image in re.findall(r'base64,([A-Za-z0-9+/=]+)', out):
        svg = base64.b64decode(image).decode()
        out += '\n' + '\n'.join(re.findall(r'aria-label="([^"]*)"', svg))
        out += '\n' + '\n'.join(re.findall(r'>([^<>]+)<', svg))
    return out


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
        for report, card, parameters, text, meaning in WITH_PARAMETERS:
            out = render(report, card, folder, parameters)
            if 'rror' in out:
                failures.append(f'{report} on {card}: the output has an error')
            if text not in out:
                failures.append(f'{report} on {card}: {meaning} ("{text}" not found)')
        for report, card, parameters, text, meaning in ABSENT:
            out = render(report, card, folder, parameters)
            if 'rror' in out:
                failures.append(f'{report} on {card}: the output has an error')
            if text in out:
                failures.append(f'{report} on {card}: {meaning} ("{text}" found)')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
