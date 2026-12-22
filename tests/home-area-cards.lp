%
% Area cards at the top of the governance programme (E20-D12 and E20-D13)
%
% Run: cyberismo calc run tests/home-area-cards.lp
%
% Home N1 (ismsa_nq41qqwn) is made from ismsa/templates/moduleHome2. Its area cards are at the top
% of the programme, and each area card has a hidden list "Activities". The home has the asset
% and risk management library. "Manage the assets of the organisation" is in the list of Assets.
% The two other activities are still in the list of Foundation, where the button of the library
% creates them.
%
% Home S5 (ismsa_cqt2nqt9) is older: its area pages are under the list "Activities", and its
% page "Assets and risks" is the page of the two areas Assets and Risks.
%

ismsa_acFixture(ismsa_nq41qqwn).
ismsa_acFixture(ismsa_nkxc5j33).
ismsa_acFixture(ismsa_yb6z74qb).
ismsa_acFixture(ismsa_2rl9b4j4).
ismsa_acFixture(ismsa_lfrehnrd).
ismsa_acFixture(ismsa_8xhe1nv1).
ismsa_acFixture(ismsa_6wl0uf6b).
ismsa_acFixture(ismsa_wcpc9gb4).

result(("FAIL fixture missing", Card)) :-
    ismsa_acFixture(Card),
    not card(Card).

%
% Structure
%

result(("FAIL no area cards", ismsa_nq41qqwn)) :-
    not ismsa_homeHasTopAreaCards(ismsa_nq41qqwn).

result(("FAIL area cards in an older programme", ismsa_cqt2nqt9)) :-
    ismsa_homeHasTopAreaCards(ismsa_cqt2nqt9).

result(("FAIL area cards target in a programme with area cards", ismsa_nq41qqwn)) :-
    ismsa_homeNeedsTopAreaCards(ismsa_nq41qqwn).

% Each of the five areas has its card in N1 (E20-D18)

ismsa_acArea("foundation"; "assets"; "risks"; "operations"; "evaluation").

result(("FAIL more than five areas", Area)) :-
    ismsa_area(Area, _, _),
    not ismsa_acArea(Area).

% Each group names one of the areas, and each area has one rank and one label (E20-D18). A group of
% another module that names an area that does not exist gets no tile and no area card.

result(("FAIL group of an area that does not exist", Group, Area)) :-
    ismsa_homeStepGroupArea(Group, Area),
    not ismsa_area(Area, _, _).

result(("FAIL group has more than one area", Group)) :-
    ismsa_homeStepGroupArea(Group, _),
    #count { A : ismsa_homeStepGroupArea(Group, A) } > 1.

result(("FAIL area has more than one rank or label", Area)) :-
    ismsa_area(Area, _, _),
    #count { R, L : ismsa_area(Area, R, L) } > 1.

result(("FAIL area without a card", Area)) :-
    ismsa_acArea(Area),
    not ismsa_acAreaCardAtTop(Area).

ismsa_acAreaCardAtTop(Area) :-
    ismsa_homeAreaCard(ismsa_nq41qqwn, Area, Card),
    parent(Card, ismsa_nq41qqwn),
    ismsa_areaActivityList(Card, _).

%
% Placement of the activities
%

% Activity, the list of its area
ismsa_acExpectPlace(ismsa_lfrehnrd, ismsa_yb6z74qb).
ismsa_acExpectPlace(ismsa_6wl0uf6b, ismsa_yb6z74qb).
ismsa_acExpectPlace(ismsa_8xhe1nv1, ismsa_2rl9b4j4).

result(("FAIL activity not placed in the list of its area", Control, List)) :-
    ismsa_acExpectPlace(Control, List),
    not ismsa_activityParent(ismsa_nq41qqwn, Control, List).

result(("FAIL activity placed elsewhere", Control, Other)) :-
    ismsa_activityParent(ismsa_nq41qqwn, Control, Other),
    not ismsa_acExpectPlace(Control, Other).

% The two activities in the list of Foundation are moved. The activity that is already in its
% list is not.

ismsa_acExpectMove(ismsa_6wl0uf6b, ismsa_yb6z74qb).
ismsa_acExpectMove(ismsa_8xhe1nv1, ismsa_2rl9b4j4).

result(("FAIL activity not moved", Control, List)) :-
    ismsa_acExpectMove(Control, List),
    not ismsa_activityToMove(ismsa_nq41qqwn, Control, List).

result(("FAIL unexpected move", Control, List)) :-
    ismsa_activityToMove(ismsa_nq41qqwn, Control, List),
    not ismsa_acExpectMove(Control, List).

%
% The tree and the counts
%

% The lists "Activities" of the area cards are hidden, and they and their activities are counted

result(("FAIL list Activities not hidden and counted", List)) :-
    ismsa_areaActivityList(Page, List),
    parent(Page, ismsa_nq41qqwn),
    not ismsa_hiddenButCounted(List).

result(("FAIL activity not counted", Control)) :-
    ismsa_acExpectPlace(Control, _),
    not ismsa_countedCard(Control).

% The area cards with activities are shown. The cards of the areas without activities are hidden.
% N1 has no assets and no risks, so its cards Assets and Risks show no progress
% (tests/area-cards-content.lp).

result(("FAIL area card hidden", Card)) :-
    Card = (ismsa_4c00ahul; ismsa_ci61mi74),
    hiddenInTreeView(Card).

result(("FAIL area card without activities not hidden", Card)) :-
    Card = (ismsa_k9mijr9j; ismsa_jjkvc6qu),
    not hiddenInTreeView(Card).

result(("FAIL progress on an area card with nothing to measure", Card)) :-
    Card = (ismsa_4c00ahul; ismsa_ci61mi74),
    field(Card, "progress", _).

% Assets and Risks are two areas with their own tiles, and each tile opens its own card

result(("FAIL tile does not open the area card", Area, Card)) :-
    (Area, Card) = (("assets", ismsa_4c00ahul); ("risks", ismsa_ci61mi74)),
    not ismsa_homeAreaTarget(ismsa_nq41qqwn, Area, Card).

% The suppliers belong to Assets (E20-D13)

result(("FAIL suppliers not in Assets")) :-
    not ismsa_homeStepGroupArea("suppliers", "assets").

%
% The page "Assets and risks" of an older programme
%

result(("FAIL old page is not the page of both areas", Area)) :-
    Area = ("assets"; "risks"),
    not ismsa_homeAreaCard(ismsa_cqt2nqt9, Area, ismsa_wcpc9gb4).

% The page has three steps: two of Assets (manage the assets, and the security of the
% suppliers) and one of Risks. The test marks the step of the suppliers as done, so the areas
% have different progress (50 and 0), and the page shows the share of all its steps.

field(ismsa_o4oqjadr, "base/fieldTypes/assessment", "ok").

result(("FAIL old page does not show the progress of its three steps", V)) :-
    field(ismsa_wcpc9gb4, "progress", V),
    V != 33.

result(("FAIL old page has more than one progress value", ismsa_wcpc9gb4)) :-
    #count { V : field(ismsa_wcpc9gb4, "progress", V) } > 1.

result(("FAIL old page has no progress", ismsa_wcpc9gb4)) :-
    not field(ismsa_wcpc9gb4, "progress", _).



% The test makes the page also the page of a test area, which has no steps. A page is hidden only
% when none of its areas has a step.

ismsa_areaCardIdentifier("ismsa_area_assetsRisks", "acTestArea").

result(("FAIL old page hidden when one of its areas has no step", ismsa_wcpc9gb4)) :-
    hiddenInTreeView(ismsa_wcpc9gb4).

result(("FAIL test fixture: the test area has steps in S5")) :-
    ismsa_homeAreaStep(ismsa_cqt2nqt9, "acTestArea", _).

result(("FAIL test fixture: supplier activity", ismsa_o4oqjadr)) :-
    not field(ismsa_o4oqjadr, "base/fieldTypes/identifier", "ismsa_control_manage-supplier-security").

%
% Placement of the lists and the evidence (step 2 of the revamp)
%
% N1 has the asset and risk lists. The list "Assets" (ismsa_lgmx3kjw) is under the Assets card.
% The list "Risks" (ismsa_bvx7rhub) is still on the home card, where the button of the library
% creates it. The lists Incidents and Compliance requirements are still on the home card, as in a
% programme made before E20-D19, so they move to Operations and Foundation.
%

ismsa_acFixture(ismsa_lgmx3kjw; ismsa_bvx7rhub; ismsa_4c00ahul; ismsa_ci61mi74).

ismsa_acExpectListMove(ismsa_bvx7rhub, ismsa_ci61mi74).
ismsa_acExpectListMove(ismsa_sroc2weo, ismsa_ka7t8rzr).
ismsa_acExpectListMove(ismsa_rqgukpw0, ismsa_jjkvc6qu).
% The role "AI responsible" is beside the list Security roles (E20-D62)
ismsa_acExpectListMove(ismsa_a0znzt8f, ismsa_d334qj3j).

% The test below gives the list Incidents also the identifier of "Security reviews", so the
% list has a second target: Evaluation and improvement.
ismsa_acExpectListMove(ismsa_rqgukpw0, ismsa_k9mijr9j).

result(("FAIL list not moved to its area card", List, Card)) :-
    ismsa_acExpectListMove(List, Card),
    not ismsa_listToMove(ismsa_nq41qqwn, List, Card).

result(("FAIL unexpected list move", List, Card)) :-
    ismsa_listToMove(ismsa_nq41qqwn, List, Card),
    not ismsa_acExpectListMove(List, Card).

% A list that moves has no place among the cards of the home, so the buttons do not rank it
% in the same program that moves it

result(("FAIL list to move is ordered on the home card", List)) :-
    ismsa_acExpectListMove(List, _),
    ismsa_parentOrderCard(ismsa_nq41qqwn, List, _, _).

% A document goes to the list "Documents" (ismsa_z2b44k4i, E20-D41). Other evidence goes to the
% area card of its activity, also when a list owns its topic (E20-D60).

ismsa_acExpectTarget(ismsa_lfrehnrd, "ismsa_document_asset-management-process", ismsa_z2b44k4i).
ismsa_acExpectTarget(ismsa_lfrehnrd, "ismsa_review_asset-register", ismsa_4c00ahul).
ismsa_acExpectTarget(ismsa_6wl0uf6b, "ismsa_review_supplier-security", ismsa_4c00ahul).
ismsa_acExpectTarget(ismsa_8xhe1nv1, "ismsa_document_risk-management-process", ismsa_z2b44k4i).
ismsa_acExpectTarget(ismsa_8xhe1nv1, "ismsa_review_risk-register", ismsa_ci61mi74).

% Two more homes check the area card of the activity (level 1): the Improvements list of Test home
% I1 goes to Evaluation and improvement, and the review of the Risks list in another home goes to
% its area card Risk management, and not to its Risks list.

ismsa_acExpectTarget(ismsa_aecgj8l7, "ismsa_register_improvements", ismsa_cy7zzbjt).
ismsa_acExpectTarget(ismsa_sifyy7jb, "ismsa_review_risk-register", ismsa_6omm3oo3).

result(("FAIL two evidence targets", Control, Evidence, Card)) :-
    ismsa_acExpectTarget(Control, Evidence, Card),
    ismsa_evidenceTarget(Control, Evidence, Other),
    Other != Card.

result(("FAIL evidence target", Control, Evidence, Card)) :-
    ismsa_acExpectTarget(Control, Evidence, Card),
    not ismsa_evidenceTarget(Control, Evidence, Card).

result(("FAIL unexpected evidence target", Control, Evidence, Card)) :-
    ismsa_evidenceTarget(Control, Evidence, Card),
    ismsa_closestHome(Control, ismsa_nq41qqwn),
    not ismsa_acExpectTarget(Control, Evidence, Card).

% A new home does not use the list "Security reviews". The test gives N1 a list with that
% identifier and makes it the owner of the asset management process. The process still goes to
% the list "Documents", because a document goes there before the list that owns it.

field(ismsa_rqgukpw0, "base/fieldTypes/identifier", "ismsa_register_security-reviews").
ismsa_evidenceLocation("ismsa_document_asset-management-process", "ismsa_register_security-reviews").

% Evidence that is not a document and belongs to "Security reviews" does not go to that list in
% a new home. It goes to the area card of its activity. The test makes "Manage the assets" of N1
% (ismsa_lfrehnrd) plan the annual security review, which belongs to "Security reviews".

ismsa_centralEvidence(Identifier, "ismsa_review_management-review", "Annual security review") :-
    field(ismsa_lfrehnrd, "base/fieldTypes/identifier", Identifier).

ismsa_acExpectTarget(ismsa_lfrehnrd, "ismsa_review_management-review", ismsa_4c00ahul).

% An activity that is in no step belongs to the area card whose list holds it

ismsa_acFixture(ismsa_egy50w0a).

result(("FAIL activity in no step has no area card", ismsa_egy50w0a)) :-
    not ismsa_activityAreaCard(ismsa_egy50w0a, ismsa_ci61mi74).

% Evidence that is not under its target moves there. The draft document in Documents stays there.
% The approved and the archived documents under the Assets card go to Documents (E20-D41). The draft
% review in the Assets list goes to the area card (E20-D60). The other reviews of the Assets list
% are already there.

ismsa_acExpectEvidenceMove(ismsa_f2x6bkk9, ismsa_z2b44k4i).
ismsa_acExpectEvidenceMove(ismsa_xp8y5jaj, ismsa_z2b44k4i).
ismsa_acExpectEvidenceMove(ismsa_3mqnu7h1, ismsa_4c00ahul).

result(("FAIL evidence not moved", Evidence, Card)) :-
    ismsa_acExpectEvidenceMove(Evidence, Card),
    not ismsa_evidenceToMove(ismsa_nq41qqwn, Evidence, Card).

result(("FAIL unexpected evidence move", Evidence, Card)) :-
    ismsa_evidenceToMove(ismsa_nq41qqwn, Evidence, Card),
    not ismsa_acExpectEvidenceMove(Evidence, Card).

%
% Closed records (E20-D14)
%
% The evidence of "Manage the assets of the organisation", under the Assets card and in Documents:
%

ismsa_acClosed(ismsa_cgiy1px0).   % failed review that the passed review replaces
ismsa_acClosed(ismsa_xp8y5jaj).   % archived document

ismsa_acCurrent(ismsa_3mqnu7h1).  % draft review
ismsa_acCurrent(ismsa_o0vxnvwz).  % failed review that no review replaces
ismsa_acCurrent(ismsa_f2x6bkk9).  % approved document, with an open review task
ismsa_acCurrent(ismsa_6pui5jrd).  % draft document

ismsa_acFixture(C) :- ismsa_acClosed(C).
ismsa_acFixture(C) :- ismsa_acCurrent(C).

result(("FAIL closed record shown", Card)) :-
    ismsa_acClosed(Card),
    not hiddenInTreeView(Card).

result(("FAIL closed record not counted", Card)) :-
    ismsa_acClosed(Card),
    not ismsa_countedCard(Card).

result(("FAIL current evidence hidden", Card)) :-
    ismsa_acCurrent(Card),
    hiddenInTreeView(Card).

ismsa_acEvidence(C) :- ismsa_acClosed(C).
ismsa_acEvidence(C) :- ismsa_acCurrent(C).

result(("FAIL test fixture: evidence not linked", Card)) :-
    ismsa_acEvidence(Card),
    not link(Card, ismsa_lfrehnrd, "ismsa/linkTypes/evidences").

% A closed record with work deeper under it stays visible: the passed review has a review task,
% and an open task under the review task.

result(("FAIL closed record with work hidden", Card)) :-
    Card = ismsa_wkekepim,
    hiddenInTreeView(Card).

result(("FAIL open task under a review task hidden")) :-
    hiddenInTreeView(ismsa_3bh8baq5).

ismsa_acFixture(ismsa_wkekepim).
ismsa_acFixture(ismsa_3bh8baq5).

%
% Area cards with content (E20-D12)
%
% An area card whose area has no step is hidden only while it holds nothing but its empty
% Activities lists. In N1, Foundation has no step, but its list holds two activities that the
% button has not moved yet. Evaluation and improvement has no step and holds only its empty list.
%

result(("FAIL area card with content hidden", ismsa_ka7t8rzr)) :-
    hiddenInTreeView(ismsa_ka7t8rzr).

result(("FAIL empty area card without steps shown", ismsa_k9mijr9j)) :-
    not hiddenInTreeView(ismsa_k9mijr9j).

ismsa_acFixture(ismsa_ka7t8rzr).
ismsa_acFixture(ismsa_k9mijr9j).

%
% The lists Assets and Risks move only in a home with area cards. S5 has area pages, and its
% page "Assets and risks" is the page of the area Assets. The test gives one of its lists the
% identifier of the Assets list: the list must not move into the page.
%

field(ismsa_st3e400n, "base/fieldTypes/identifier", "ismsa_register_assets").

result(("FAIL list moved in a home without area cards", List, Target)) :-
    ismsa_listToMove(ismsa_cqt2nqt9, List, Target).

%
% The area of each step (E20-D18)
%
% Each step has one area. The steps whose area is not the area of their group have the areas of
% the structure plan: the notifications go to Operations, training and the security of people
% to Foundation, and the AI tools to Assets.

result(("FAIL step without one area", Group, Ordinal, N)) :-
    ismsa_homeStep(Group, Ordinal, _, _),
    N = #count { Area : ismsa_homeStepArea(Group, Ordinal, Area) },
    N != 1.

ismsa_acExpectStepArea("ismsa_control_assign-central-security-roles", "foundation").
ismsa_acExpectStepArea("ismsa_control_receive-security-issue-notifications", "operations").
ismsa_acExpectStepArea("ismsa_control_notify-about-vulnerabilities-and-incidents", "operations").
ismsa_acExpectStepArea("ismsa_control_contact-with-authorities", "foundation").
ismsa_acExpectStepArea("ismsa_control_follow-changes-in-regulation", "foundation").
ismsa_acExpectStepArea("ismsa_control_manage-supplier-security", "assets").
ismsa_acExpectStepArea("ismsa_control_ai-policy", "foundation").
ismsa_acExpectStepArea("ismsa_control_manage-ai-tools", "assets").
ismsa_acExpectStepArea("ismsa_control_ai-literacy", "foundation").
ismsa_acExpectStepArea("ismsa_control_training-and-awareness", "foundation").
ismsa_acExpectStepArea("ismsa_control_human-resources-security", "foundation").
ismsa_acExpectStepArea("ismsa_control_measure-security-effectiveness", "evaluation").
ismsa_acExpectStepArea("ismsa_control_plan-and-review-isms", "evaluation").

result(("FAIL step area", Identifier, Area)) :-
    ismsa_acExpectStepArea(Identifier, Area),
    ismsa_homeStep(Group, Ordinal, Identifier, _),
    not ismsa_homeStepArea(Group, Ordinal, Area).

% A programme of the deprecated template "ISMS home (deprecated)" does not change (release notes
% 1.17.0). Test homes ismsa_w3dawss4 and ismsa_0yp0y2y5 are of that template, and they have
% activities of steps and an old list "Activities".

result(("FAIL deprecated home needs the area cards", Home)) :-
    ismsa_homeNeedsTopAreaCards(Home),
    not ismsa_newHome(Home).

result(("FAIL test fixture: deprecated home without activities or list", Home)) :-
    Home = (ismsa_w3dawss4; ismsa_0yp0y2y5),
    not ismsa_homeStepControl(Home, _, _, _).

result(("FAIL test fixture: deprecated home without activities or list", Home)) :-
    Home = (ismsa_w3dawss4; ismsa_0yp0y2y5),
    not ismsa_homeCentralList(Home, _).

%
% Documents of the areas (E20-D41)
%
% A template that makes a document gives document evidence. A review is not document evidence. The
% draft asset management process of N1 is under Documents, and its activity gives its area: the card
% Asset management. The approved one is still under that card, so it belongs there too.
%

result(("FAIL a process is not document evidence")) :-
    not ismsa_documentEvidence("ismsa_document_asset-management-process").

result(("FAIL a review is document evidence")) :-
    ismsa_documentEvidence("ismsa_review_asset-register").

ismsa_acExpectDocumentArea(ismsa_6pui5jrd, ismsa_4c00ahul).
ismsa_acExpectDocumentArea(ismsa_f2x6bkk9, ismsa_4c00ahul).

result(("FAIL document has no area", Document, Card)) :-
    ismsa_acExpectDocumentArea(Document, Card),
    not ismsa_documentAreaCard(ismsa_nq41qqwn, Document, Card).

result(("FAIL unexpected document area", Document, Card)) :-
    ismsa_documentAreaCard(ismsa_nq41qqwn, Document, Card),
    not ismsa_acExpectDocumentArea(Document, Card).
