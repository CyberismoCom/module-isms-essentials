#!/usr/bin/env python3
"""Render test of the reports of a programme with area cards (E20-D12).

Run from the project root:

    python3 tests/area-cards-reports.py

The test renders reports of test homes N1 (ismsa_nq41qqwn), C1
(ismsa_yt892ym6), I1 (ismsa_9tkdylid), and others with the cyberismo command-line tool, and checks that the
output has the expected text. The .lp tests check the calculations, but they cannot see what a
report renders. Some checks need content that the test content does not have. The test makes these
changes on a temporary copy, and it does not change the project.

The test passes when it prints "PASS" and exits with 0.
"""
import base64
import glob
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

# (report, card, text that the output must contain, what the check means)
CHECKS = [
    ('homeContent', 'ismsa_tunfxhm0', 'Information security management basics. Missing: Improvements.',
     'the notice of a partly added library in L7 names the list that the library misses'),
    ('homeContent', 'ismsa_nq41qqwn', '3 cards of evidence are not in their places yet',
     'the dashboard of N1 shows the notice of the button "Move the cards"'),
    ('homeContent', 'ismsa_nq41qqwn', '3 lists are not under their area cards yet',
     'the notice counts the lists Risks, Incidents, and Compliance requirements that are still on the home'),
    # E20-D62: N1 has the list Security roles under Foundation, and the role "AI responsible" beside it
    ('homeContent', 'ismsa_nq41qqwn', '1 security role is not in the list Security roles yet',
     'the notice counts the security role that is outside the list Security roles'),
    ('areaPage', 'ismsa_ci61mi74', 'activity_ismsa_egy50w0a',
     'the Risks card shows the activity of its list that is in no step'),
    ('areaPage', 'ismsa_ci61mi74', 'Add an activity',
     'the Risks card has the button that adds an activity to its list'),
    ('dashboard', 'ismsa_nq41qqwn', '<<ismsa_4c00ahul>>',
     'the table of "Owners and status" has a row for the Assets card'),
    ('homeContent', 'ismsa_nq41qqwn', 'Owners and status',
     'the home card shows "Owners and status", because the Activities lists are hidden'),
    # The blocks that homeContent, areaPage, and activityStatus have themselves, and not in a nested
    # report
    ('homeContent', 'ismsa_nq41qqwn', '*One activity needs attention.*',
     'the home card shows the block "Needs attention"'),
    ('homeContent', 'ismsa_nq41qqwn',
     '* <<ismsa_f2x6bkk9>>\n** Approval date is a required field. Fill in the approval date field.\n** Approver is a required field.',
     'the failed policy checks are grouped by card'),
    ('homeContent', 'ismsa_g04dsanv', '* [x] *Security response and compliance basics*: added. Chosen because',
     'the section "Libraries" lists the libraries that the answers need'),
    # The table of open requirements in "Owners and status". C1 has the open requirement Article
    # 21(2)(i) (ismsa_q7w3nx5e). The programme has one of its planned activities, "Manage the
    # assets of the organisation", and two are missing. ABSENT checks that the table does not name the first one.
    ('homeContent', 'ismsa_yt892ym6', '[Article 21(2)(i): Human resources security, access control, and asset management]',
     'the table of open requirements has a row for a requirement that is not OK'),
    ('homeContent', 'ismsa_yt892ym6', '* Manage human resources security: not in this programme. It comes from the information security management basics library.',
     'an open requirement names a missing activity and its library'),
    ('homeContent', 'ismsa_yt892ym6', '* Review access rights: not in this programme. It comes from the security operations basics library.',
     'an open requirement names each missing activity'),
    # I1 has one requirement, Article 23 (ismsa_t4k8mz2c), which is not needed. N1 has none.
    ('homeContent', 'ismsa_9tkdylid', 'No compliance requirement of the governance programme is open.',
     'a requirement that is not needed is not open'),
    ('homeContent', 'ismsa_nq41qqwn', 'The Compliance requirements list is empty.',
     'the text for an empty requirements list'),
    ('areaPage', 'ismsa_ci61mi74', 'Decide whether the governance programme needs this activity.',
     'an area card asks whether an open activity is needed'),
    ('activityStatus', 'ismsa_egy50w0a', 'Decide whether the governance programme needs this activity.',
     'the status block of an open activity asks whether the activity is needed'),
    # The list Own controls of L1 (ismsa_oc1l1st1), and a risk of L1 with a control in it
    ('riskTreatmentPlan', 'ismsa_84bjwait', '<<ismsa_oc1ctrl1>>',
     'the treatment plan of a risk shows a control that is linked to the risk and not under it'),
    ('riskTreatmentPlan', 'ismsa_84bjwait', 'A new control is created in the list',
     'the treatment plan names the list of the new controls'),
    ('ownControls', 'ismsa_oc1l1st1', '<<ismsa_84bjwait>>',
     'the list Own controls shows the risk that its control mitigates'),
    # Home C1 (ismsa_yt892ym6): the content measures of Assets and Risks (E20-D15, E20-D16)
    ('homeContent', 'ismsa_yt892ym6', 'Asset management: 33%',
     'the tile Asset management shows the share of the assets that are evaluated'),
    ('homeContent', 'ismsa_yt892ym6', 'Risk management: 33%, 1 too high',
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
    ('homeContent', 'ismsa_nq41qqwn', 'The lists go to their area cards',
     'the library button says where its lists go'),
    ('homeContent', 'ismsa_9tkdylid', 'Work done in each area. Click a tile to open the area.',
     'the legend is short, so that the tiles do not cut it off'),
    # E20-D31: each step of "All steps" names the area card of its activity. Home L7 (ismsa_tunfxhm0)
    # has all libraries. The training is in the group "Plan continuous improvement", but in the
    # area Foundation.
    ('homeContent', 'ismsa_tunfxhm0', '[Run security training and awareness] (not started, area Foundation)',
     'a step names its area, also when the area is not the area of most steps of its group'),
    ('homeContent', 'ismsa_tunfxhm0', '[Handle nonconformities and improvements] (not started, area Evaluation and improvement)',
     'a step names its area'),
    # E20 I6: step 5 says why it adds a library that no answer chose. L9 (ismsa_cgk8g484) has the
    # recommended answers and shows the guided set-up.
    ('homeContent', 'ismsa_cgk8g484', 'Security response and compliance basics (needed by Information security management basics)',
     'step 5 on the home card names the library that needs an included library'),
    # L10 (ismsa_85xta2fg) answers "yes" only to the AI question. Its home card shows the dashboard,
    # so only the deprecated report shows this reason.
    ('homeSetUp', 'ismsa_85xta2fg', 'Asset and risk management (needed by AI use basics), AI use basics',
     'step 5 of the deprecated report names the library that needs an included library'),
    # L11 (ismsa_b9ndxx9h) shows the guided set-up. ABSENT checks that its step 5 gives no reason.
    ('homeContent', 'ismsa_b9ndxx9h', 'Guided set-up',
     'the home card of L11 shows the guided set-up'),
    # E20 I5: L1 (ismsa_g04dsanv) has no ISO/IEC 27001 library, so the coverage asks to add it
    ('homeContent', 'ismsa_g04dsanv', 'Add the ISO/IEC 27001 library for these',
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
    # One check for each other block of homeContent, so that no block can disappear unnoticed
    ('homeContent', 'ismsa_nq41qqwn', 'All products and services of the test organisation',
     'the home card shows the scope description'),
    ('homeContent', 'ismsa_nq41qqwn', 'The owner of this governance programme is pass:[home&#45;n1',
     'the home card shows the owner'),
    ('homeContent', 'ismsa_nq41qqwn', "Title text 'Your next steps'",
     'the home card shows the next steps'),
    ('homeContent', 'ismsa_j2whjt1j', 'All steps are done.',
     'the home card of L12 says that no step is left'),
    ('homeContent', 'ismsa_j2whjt1j', '.New structure: area cards',
     'the home card of a programme without area cards offers to add them'),
    ('homeContent', 'ismsa_cqt2nqt9', '.Activities that need attention\n[%collapsible]\n======\n* <<ismsa_nm6ax9jg>>: The activity has failed policy checks',
     '"Needs attention" lists the activities'),
    ('homeContent', 'ismsa_cqt2nqt9', '.Open incidents\n[%collapsible]\n======\n* <<ismsa_sadxg2fg>>: Open',
     '"Needs attention" lists the open incidents'),
    ('homeContent', 'ismsa_l866q2o1', '* <<ismsa_w7znzrm5>>: the risk level is moderate, and the acceptable level is low.',
     '"Needs attention" lists the risks over the acceptable level'),
    ('homeContent', 'ismsa_l866q2o1', '* <<ismsa_1ddaiuov>>: set the initial risk level.',
     '"Needs attention" lists the risks that are not assessed'),
    ('homeContent', 'ismsa_cqt2nqt9', '* <<ismsa_l0pvmy8z>>, for <<ismsa_nm6ax9jg>>: the review was done',
     '"Needs attention" lists the reviews that are due'),
    ('homeContent', 'ismsa_nq41qqwn', '* [x] Set the owner of the governance programme',
     '"All steps" lists the steps of the set-up'),
    ('homeContent', 'ismsa_nq41qqwn', '|xref:ismsa_4c00ahul.adoc[Assets]\n|pass:[home&#45;n1&#64;example&#46;com]\n|Draft',
     '"Owners and status" has the table of the owners'),
    ('homeContent', 'ismsa_nq41qqwn', '^.^a| <<ismsa_4c00ahul>>\n^.^| Not measured\n^.^a| image::',
     '"Owners and status" has the table of the progress and the failed policy checks'),
    ('homeContent', 'ismsa_nq41qqwn', 'The NIS2 requirements as a checklist`"]:::chosen',
     'the section "Libraries" has the diagram, with the state of a library'),
    ('homeContent', 'ismsa_nq41qqwn', '*Libraries that you did not choose*\n\n* *AI use basics*: You do not use AI tools in your work.',
     'the section "Libraries" lists the libraries that the answers do not need, with the reason'),
    ('homeContent', 'ismsa_qu1v00mj', '*Libraries that the answers do not decide yet*\n\n* *AI use basics*',
     'the section "Libraries" lists the libraries that the answers do not decide'),
    # The activity has no justification. ABSENT_IN_COPY checks the activity with one.
    ('areaPage', 'ismsa_ci61mi74', 'After you write the reason, a button',
     'an area card asks for the reason before it shows the button "Mark as not needed"'),
    ('activityStatus', 'ismsa_egy50w0a', 'After you write the reason, a button',
     'the status block asks for the reason before it shows the button "Mark as not needed"'),
]

# (report, card, parameters, text that the output must contain, what the check means)
WITH_PARAMETERS = [
    # E20-D30 (M1): L7 has the activity "Handle nonconformities and improvements", but not the
    # Improvements list. The notice names the library that is partly added.
    ('homeContent', 'ismsa_tunfxhm0', {},
     'does not have all the content of this library that you chose: Information security management basics',
     'the notice names a library that is partly added'),
    # L5 (ismsa_qu1v00mj) has an open question and two libraries that are not added in full. The
    # notice shows both, so that the open question does not hide the libraries.
    ('homeContent', 'ismsa_qu1v00mj', {}, '*Answers:*',
     'the notice shows the open question'),
    ('homeContent', 'ismsa_qu1v00mj', {}, 'these libraries that you chose: Asset and risk management, NIS2 basics',
     'the notice shows the libraries also while a question is open'),
    ('homeRegisterContent', 'ismsa_z2b44k4i', {'register': 'processes'}, 'ismsa_lfrehnrd',
     'the Documents list shows the activity of a document under an area card'),
    ('homeRegisterContent', 'ismsa_z2b44k4i', {'register': 'processes'}, 'ismsa_4c00ahul',
     'the Documents list shows the area card that a document is under'),
    ('homeRegisterContent', 'ismsa_z2b44k4i', {'register': 'processes'}, '|<<ismsa_6pui5jrd>>\n|Draft\n|<<ismsa_4c00ahul>>',
     'the Documents list shows the area of a document under it, from its activity'),
    ('homeRegisterContent', 'ismsa_6zjh4vyd', {'register': 'processes'}, 'has no current documents yet',
     'the empty Documents card says where the documents are'),
    ('homeRegisterContent', 'ismsa_wx1u7gyh', {'register': 'processes'}, '<<ismsa_m72tyk05>>, <<ismsa_kw2h7vr9>>',
     'a document of two activities shows both activities, for example the training and awareness plan'),
    # E20-D41: the Documents card of a programme with area cards has the buttons that create
    # documents.
    ('homeRegisterContent', 'ismsa_6zjh4vyd', {'register': 'processes'}, 'Add other documents here',
     'the Documents card of a programme with area cards has the buttons that create documents'),
]

# The deprecated reports, which ismsa/reports/homeContent replaces, still render on N1.
DEPRECATED = ['homeSetUp', 'homeDashboard', 'gettingStarted', 'homeLibrarySection',
              'installLibraries', 'homeLibraryCoverage']

# (report, card, parameters, text that the output must not contain, what the check means)
ABSENT = [
    # E20-D34 (N5): only a programme with the ISO/IEC 27001 library names the certification body.
    ('homeContent', 'ismsa_g04dsanv', {}, 'certification body',
     'the coverage of L1, without the ISO/IEC 27001 library, does not say that the library covers the clauses'),
    ('homeContent', 'ismsa_b9ndxx9h', {}, '(needed by',
     'step 5 of L11 gives no reason, because L11 answers "yes" to the question about the asset risks'),
    ('homeContent', 'ismsa_yt892ym6', {}, 'Manage the assets of the organisation: not in this programme',
     'an open requirement does not name an activity that the programme has'),
    ('areaPage', 'ismsa_lqjfube6', {}, 'Write a policy, a process, or a plan of this area here',
     'an area card has no buttons that create documents: they are on the list Documents (E20-D41)'),
    ('homeContent', 'ismsa_nq41qqwn', {}, 'area cards Asset management and Risk management',
     'the lists of the information security management library go to Foundation and to Evaluation and improvement, so the text does not name Assets and Risks'),
]

# The temporary copy of the project has a library of another module, and a justification in the open
# activity of N1 (ismsa_egy50w0a).
COPY_FACTS = '''
ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the test library of another module",
    "ismsa/templates/testLibraryOfAnotherModule",
    "Add the test library of another module",
    "ismsa_test_library-of-another-module"
).
'''
COPY_OPEN_ACTIVITY = 'ismsa_egy50w0a'

# (report, card, parameters, text that the output must contain, what the check means)
IN_COPY = [
    ('homeContent', 'ismsa_g04dsanv', {},
     '*Libraries of other modules*',
     'the section "Libraries" has the libraries of other modules'),
    ('homeContent', 'ismsa_g04dsanv', {},
     '* [ ] *the test library of another module*: not added yet.',
     'the section "Libraries" lists the library of another module'),
    ('homeContent', 'ismsa_g04dsanv', {},
     'A click on *Add the test library of another module* adds the library',
     'the library of another module has its button'),
    ('activityStatus', COPY_OPEN_ACTIVITY, {}, 'If the programme does not need it, write why:',
     'the status block of an open activity with a justification still shows the justification'),
]

# (report, card, parameters, text that the output must not contain, what the check means)
ABSENT_IN_COPY = [
    ('areaPage', 'ismsa_ci61mi74', {}, 'After you write the reason, a button',
     'an area card shows the button "Mark as not needed" when the activity has a justification'),
    ('activityStatus', COPY_OPEN_ACTIVITY, {}, 'After you write the reason, a button',
     'the status block shows the button "Mark as not needed" when the activity has a justification'),
]


def make_copy(folder):
    """A copy of the project with the content that the test content does not have."""
    project = os.path.join(folder, 'project')
    for name in ('.cards', 'cardRoot'):
        shutil.copytree(name, os.path.join(project, name))
    with open(os.path.join(project, '.cards/local/calculations/extensions/calculation.lp'), 'a') as f:
        f.write(COPY_FACTS)
    path, = glob.glob(os.path.join(project, 'cardRoot/**', COPY_OPEN_ACTIVITY, 'index.json'),
                      recursive=True)
    with open(path) as f:
        card = json.load(f)
    card['base/fieldTypes/justification'] = 'The programme does not have this work.'
    with open(path, 'w') as f:
        json.dump(card, f, indent=4)
    return project


def render(report, card, parameters, project):
    with tempfile.TemporaryDirectory() as folder:
        params = os.path.join(folder, 'params.json')
        with open(params, 'w') as f:
            json.dump({'name': 'ismsa/reports/' + report,
                       'parameters': {'cardKey': card, **parameters}}, f)
        r = subprocess.run(['cyberismo', 'report', params, '-p', project],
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
    here = os.getcwd()
    with tempfile.TemporaryDirectory() as folder:
        copy = make_copy(folder)
        # (project, report, card, parameters, text, whether the output must contain it, meaning)
        checks = [(here, report, card, {}, text, True, meaning)
                  for report, card, text, meaning in CHECKS]
        for project, table, expected in [(here, WITH_PARAMETERS, True), (here, ABSENT, False),
                                         (copy, IN_COPY, True), (copy, ABSENT_IN_COPY, False)]:
            checks += [(project, report, card, parameters, text, expected, meaning)
                       for report, card, parameters, text, meaning in table]
        deprecated = [(here, report, 'ismsa_nq41qqwn', {}) for report in DEPRECATED]

        # Render each page once, a few at the same time
        pages = {}
        for project, report, card, parameters in [check[:4] for check in checks] + deprecated:
            pages[project, report, card, json.dumps(parameters)] = (report, card, parameters, project)
        with ThreadPoolExecutor(4) as pool:
            outputs = dict(zip(pages, pool.map(lambda page: render(*page), pages.values())))

    broken = set()
    for page, out in outputs.items():
        _, report, card, _ = page
        # A page without content is a fault too: a check of an absent text would then pass
        if 'rror' in out or not out.strip():
            line = next((line for line in out.splitlines() if 'rror' in line), 'the output is empty')
            failures.append(f'{report} on {card}: the page does not render: {line[:300]}')
            broken.add(page)
    for project, report, card, parameters, text, expected, meaning in checks:
        page = (project, report, card, json.dumps(parameters))
        if page not in broken and (text in outputs[page]) != expected:
            problem = 'not found' if expected else 'found'
            failures.append(f'{report} on {card}: {meaning} ("{text}" {problem})')
    for failure in failures:
        print('FAIL', failure)
    if failures:
        sys.exit(1)
    print('PASS')


if __name__ == '__main__':
    main()
