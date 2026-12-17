% Run with: cyberismo calc run tests/activity-status.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The fixtures are the central control assessment tests in cardRoot, under "Test content" >
% "Central control assessment tests" (see tests/central-controls.lp). The rules are in
% ismsa/calculations/activityStatus.

% ismsa_expectMissing(HomeId, ControlId, EvidenceId): the planned evidence is missing
ismsa_expectMissing("ismsa_test_cc_home-a", "ismsa_control_assign-central-security-roles", "ismsa_review_central-role-assignments").
ismsa_expectMissing("ismsa_test_cc_home-a", "ismsa_control_protect-records", "ismsa_document_records-retention-plan").
ismsa_expectMissing("ismsa_test_cc_home-b", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_cvd-policy").
ismsa_expectMissing("ismsa_test_cc_home-b", "ismsa_control_receive-security-issue-notifications", "ismsa_document_cvd-policy").

% ismsa_expectEvidence(HomeId, ControlId, EvidenceId, Assessment): counted evidence
ismsa_expectEvidence("ismsa_test_cc_home-a", "ismsa_control_contact-with-authorities", "ismsa_document_authority-contacts", "open").
ismsa_expectEvidence("ismsa_test_cc_home-a", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_cvd-policy", "ok").
ismsa_expectEvidence("ismsa_test_cc_home-a", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_incident-management-process", "ok").
ismsa_expectEvidence("ismsa_test_cc_home-b", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_incident-management-process", "ok").

% ismsa_expectNextAction(HomeId, ControlId, EvidenceId, Text)
ismsa_expectNextAction("ismsa_test_cc_home-a", "ismsa_control_contact-with-authorities", "ismsa_document_authority-contacts", "Write the document, and then approve it.").

% ismsa_expectCreate(HomeId, ControlId, EvidenceId, Template): a button creates the planned
% evidence. The test homes have no process register, so the target is the home card.
ismsa_expectCreate("ismsa_test_cc_home-b", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_cvd-policy", "ismsa/templates/coordinatedVulnerabilityDisclosurePolicy").
ismsa_expectCreate("ismsa_test_cc_home-b", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ismsa_document_incident-management-process", "ismsa/templates/incidentManagementProcess").
ismsa_expectCreate("ismsa_test_cc_home-a", "ismsa_control_protect-records", "ismsa_document_records-retention-plan", "ismsa/templates/recordsRetentionPlan").

% The number of missing pieces of planned evidence in each test home
ismsa_expectMissingCount("ismsa_test_cc_home-a", 2).
ismsa_expectMissingCount("ismsa_test_cc_home-b", 2).

ismsa_tasControl(HomeId, ControlId, Control) :-
    ismsa_activity(Control),
    ismsa_closestHome(Control, Home),
    field(Home, "base/fieldTypes/identifier", HomeId),
    field(Control, "base/fieldTypes/identifier", ControlId).

ismsa_tasCard(HomeId, Id, Card) :-
    field(Home, "base/fieldTypes/identifier", HomeId),
    ismsa_closestHome(Card, Home),
    field(Card, "base/fieldTypes/identifier", Id).

result(("FAIL missing", H, C, E)) :-
    ismsa_expectMissing(H, C, E),
    not ismsa_activityMissingEvidence(Control, E, _) : ismsa_tasControl(H, C, Control).
result(("FAIL missing", H, C, E)) :-
    ismsa_expectMissing(H, C, E),
    not ismsa_tasControl(H, C, _).

result(("FAIL missingCount", H, N)) :-
    ismsa_expectMissingCount(H, Expected),
    N = #count { Control, E : ismsa_tasControl(H, _, Control), ismsa_activityMissingEvidence(Control, E, _) },
    N != Expected.

ismsa_tasEvidencePass(H, C, E) :-
    ismsa_expectEvidence(H, C, E, A),
    ismsa_tasControl(H, C, Control),
    ismsa_activityEvidence(Control, Evidence, A, _),
    field(Evidence, "base/fieldTypes/identifier", E).

result(("FAIL evidence", H, C, E)) :-
    ismsa_expectEvidence(H, C, E, _),
    not ismsa_tasEvidencePass(H, C, E).

ismsa_tasNextActionPass(H, C, E) :-
    ismsa_expectNextAction(H, C, E, Text),
    ismsa_tasControl(H, C, Control),
    ismsa_activityEvidence(Control, Evidence, _, _),
    field(Evidence, "base/fieldTypes/identifier", E),
    ismsa_evidenceNextAction(Evidence, Text).

result(("FAIL nextAction", H, C, E)) :-
    ismsa_expectNextAction(H, C, E, _),
    not ismsa_tasNextActionPass(H, C, E).

ismsa_tasCreatePass(H, C, E) :-
    ismsa_expectCreate(H, C, E, Template),
    ismsa_tasControl(H, C, Control),
    ismsa_activityCreate(Control, E, Template, _, Target),
    field(Target, "base/fieldTypes/identifier", H).

result(("FAIL create", H, C, E)) :-
    ismsa_expectCreate(H, C, E, _),
    not ismsa_tasCreatePass(H, C, E).

% Every planned evidence has a template, so that each missing piece gets a button
result(("FAIL noTemplate", E)) :-
    ismsa_centralEvidence(_, E, _),
    not ismsa_evidenceTemplate(E, _, _).

% A control outside a governance programme is not an activity of these rules
result(("FAIL outsideHome", Control)) :-
    ismsa_activity(Control),
    field(Control, "base/fieldTypes/identifier", _),
    not ismsa_closestHome(Control, _).

% Every area of the dashboard has an area card identifier (ismsa_areaCardIdentifier/2 in
% ismsa/calculations/homeSteps), so that its tile can open its area card
result(("FAIL noAreaCard", Area)) :-
    ismsa_area(Area, _, _),
    not ismsa_areaCardIdentifier(_, Area).

% The tree. These test homes have no area pages, so their activities stay
% visible. The reviews are records, so the tree hides them. The current documents stay
% visible.
ismsa_expectHidden("ismsa_test_cc_home-a", "ismsa_review_regulation-changes").
ismsa_expectHidden("ismsa_test_cc_home-b", "ismsa_review_central-role-assignments").
ismsa_expectVisible("ismsa_test_cc_home-a", "ismsa_document_incident-management-process").
ismsa_expectVisible("ismsa_test_cc_home-a", "ismsa_document_cvd-policy").
ismsa_expectVisible("ismsa_test_cc_home-a", "ismsa_document_authority-contacts").
ismsa_expectVisible("ismsa_test_cc_home-b", "ismsa_document_incident-management-process").

result(("FAIL hidden", H, Id)) :-
    ismsa_expectHidden(H, Id),
    not hiddenInTreeView(Card) : ismsa_tasCard(H, Id, Card).
result(("FAIL hidden", H, Id)) :-
    ismsa_expectHidden(H, Id),
    not ismsa_tasCard(H, Id, _).
result(("FAIL visible", H, Id)) :-
    ismsa_expectVisible(H, Id),
    ismsa_tasCard(H, Id, Card),
    hiddenInTreeView(Card).
result(("FAIL visible activity", H, C)) :-
    ismsa_tasControl(H, C, Control),
    ismsa_closestHome(Control, Home),
    not ismsa_homeHasAreaCardsOrPages(Home),
    hiddenInTreeView(Control).

% In a home with area pages (Test home S5, see tests/home-structure.lp), the tree hides each
% activity of a step, also before the button moves it to its area page.
result(("FAIL hidden activity", Control)) :-
    ismsa_homeStepControl(Home, _, _, Control),
    ismsa_homeHasAreaCardsOrPages(Home),
    not hiddenInTreeView(Control).

% Evidence without an assessment explanation, and evidence without an assessment, get an empty
% text. The test links two lists of Test home S5 as evidence of the activity "Follow changes in
% regulation", and gives one of them an assessment.
link(ismsa_20ej9oce, ismsa_rqmg1z45, "ismsa/linkTypes/evidences").
link(ismsa_6g3tzew9, ismsa_rqmg1z45, "ismsa/linkTypes/evidences").
field(ismsa_20ej9oce, "base/fieldTypes/assessment", "ok").

result(("FAIL evidence without an explanation", ismsa_20ej9oce)) :-
    not ismsa_activityEvidence(ismsa_rqmg1z45, ismsa_20ej9oce, "ok", "").

result(("FAIL evidence without an assessment", ismsa_6g3tzew9)) :-
    not ismsa_activityEvidence(ismsa_rqmg1z45, ismsa_6g3tzew9, "", "").

% An archived document of S5 is earlier evidence of the activity "Protect records"
result(("FAIL earlier evidence", ismsa_wetcdils, ismsa_8r2tjcv8)) :-
    not ismsa_activityEarlierEvidence(ismsa_wetcdils, ismsa_8r2tjcv8).

% The next action of each kind of evidence that is not OK yet. The cards are in S5.
ismsa_expectCardNextAction(ismsa_9of4jhhg, "Do the review, and then mark it as passed or failed.").
ismsa_expectCardNextAction(ismsa_egq56tqz, "Fix what the review found, and then create a new review.").
ismsa_expectCardNextAction(ismsa_l0pvmy8z, "Open the review and fix its policy check failures.").
ismsa_expectCardNextAction(ismsa_ku5uom2r, "Write the document, and then approve it.").
ismsa_expectCardNextAction(ismsa_sa1frng0, "Open the document and fix its policy check failures.").

result(("FAIL next action", Card, Text)) :-
    ismsa_expectCardNextAction(Card, Text),
    not ismsa_evidenceNextAction(Card, Text).
