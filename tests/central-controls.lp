% Run with: cyberismo calc run tests/central-controls.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The fixtures are in cardRoot, under "Test content" > "Central control assessment tests".
% Keep the expectations and the checks the same as in ismsa/reports/testingCentralControls/query.lp.hbs.

%
% ismsa_expectCentral(Scope, ControlIdentifier, Assessment, Explanation, EvidenceLinks)
% Scope is the identifier of the test home, or of the register for controls outside a home.

ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_receive-security-issue-notifications", "ok", "The activity is needed, and there is valid evidence", 1).
ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_notify-about-vulnerabilities-and-incidents", "ok", "The activity is needed, and there is valid evidence", 2).
ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_contact-with-authorities", "inProgress", "The activity is needed, but the linked evidence is not ready yet", 1).
ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_follow-changes-in-regulation", "notOk", "The activity has failed policy checks", 1).
ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_protect-records", "notApplicable", "The activity has been marked as not needed", 0).
ismsa_expectCentral("ismsa_test_cc_home-a", "ismsa_control_assign-central-security-roles", "open", "It is not decided yet whether the activity is needed", 0).
ismsa_expectCentral("ismsa_test_cc_home-b", "ismsa_control_receive-security-issue-notifications", "notStarted", "The activity is needed, but no evidence has been linked yet", 0).
ismsa_expectCentral("ismsa_test_cc_home-b", "ismsa_control_notify-about-vulnerabilities-and-incidents", "inProgress", "The activity is needed, but some of its planned evidence is missing", 1).
ismsa_expectCentral("ismsa_test_cc_home-b", "ismsa_control_assign-central-security-roles", "ok", "The activity is needed, and there is valid evidence", 1).
ismsa_expectCentral("ismsa_test_cc_no-home", "ismsa_control_receive-security-issue-notifications", "notStarted", "The activity is needed, but no evidence has been linked yet", 0).

% ismsa_expectProgress(HomeIdentifier, Progress) for the control register of the home
ismsa_expectProgress("ismsa_test_cc_home-a", 50).
ismsa_expectProgress("ismsa_test_cc_home-b", 33).

% ismsa_expectOwner(HomeIdentifier, ControlIdentifier, Owner): the owner is inherited from the home
ismsa_expectOwner("ismsa_test_cc_home-a", "ismsa_control_receive-security-issue-notifications", "home-a@example.com").
ismsa_expectOwner("ismsa_test_cc_home-b", "ismsa_control_assign-central-security-roles", "home-b@example.com").


ismsa_testScope(ScopeId, Scope) :-
    ismsa_expectCentral(ScopeId, _, _, _, _),
    field(Scope, "base/fieldTypes/identifier", ScopeId).

% A control in a test home
ismsa_testControl(ScopeId, ControlId, Control) :-
    ismsa_expectCentral(ScopeId, ControlId, _, _, _),
    ismsa_testScope(ScopeId, Scope),
    base_projectCardType(Scope, "ismsa/cardTypes/moduleHome"),
    ismsa_closestHome(Control, Scope),
    field(Control, "base/fieldTypes/identifier", ControlId),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl").

% A control under a test register that is not in a home
ismsa_testControl(ScopeId, ControlId, Control) :-
    ismsa_expectCentral(ScopeId, ControlId, _, _, _),
    ismsa_testScope(ScopeId, Scope),
    not base_projectCardType(Scope, "ismsa/cardTypes/moduleHome"),
    ancestor(Control, Scope),
    field(Control, "base/fieldTypes/identifier", ControlId),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl").

ismsa_testControlCount(ScopeId, ControlId, N) :-
    ismsa_expectCentral(ScopeId, ControlId, _, _, _),
    N = #count { Control : ismsa_testControl(ScopeId, ControlId, Control) }.

ismsa_testLinkCount(Control, N) :-
    ismsa_testControl(_, _, Control),
    N = #count { Evidence : link(Evidence, Control, "ismsa/linkTypes/evidences") }.

ismsa_testAssessmentCount(Control, N) :-
    ismsa_testControl(_, _, Control),
    N = #count { Assessment : field(Control, "base/fieldTypes/assessment", Assessment) }.

ismsa_testPass(Control) :-
    ismsa_testControl(ScopeId, ControlId, Control),
    ismsa_expectCentral(ScopeId, ControlId, Assessment, Explanation, Links),
    ismsa_testControlCount(ScopeId, ControlId, 1),
    ismsa_testAssessmentCount(Control, 1),
    field(Control, "base/fieldTypes/assessment", Assessment),
    field(Control, "base/fieldTypes/assessmentExplanation", Explanation),
    ismsa_testLinkCount(Control, Links).

ismsa_testProgressPass(HomeId) :-
    ismsa_expectProgress(HomeId, Progress),
    field(Home, "base/fieldTypes/identifier", HomeId),
    field(Register, "base/fieldTypes/identifier", "ismsa_register_central-controls"),
    ismsa_closestHome(Register, Home),
    field(Register, "progress", Progress).

ismsa_testOwnerPass(HomeId, ControlId) :-
    ismsa_expectOwner(HomeId, ControlId, Owner),
    ismsa_testControl(HomeId, ControlId, Control),
    field(Control, "base/fieldTypes/owner", Owner).

result(("FAIL", ScopeId, ControlId)) :-
    ismsa_testControl(ScopeId, ControlId, Control),
    not ismsa_testPass(Control).

result(("MISSING", ScopeId, ControlId)) :-
    ismsa_expectCentral(ScopeId, ControlId, _, _, _),
    not ismsa_testControl(ScopeId, ControlId, _).

result(("DUPLICATE", ScopeId, ControlId)) :-
    ismsa_testControlCount(ScopeId, ControlId, N),
    N > 1.

result(("FAIL progress", HomeId)) :-
    ismsa_expectProgress(HomeId, _),
    not ismsa_testProgressPass(HomeId).

result(("FAIL owner", HomeId, ControlId)) :-
    ismsa_expectOwner(HomeId, ControlId, _),
    not ismsa_testOwnerPass(HomeId, ControlId).

% No eucra templates are installed in this project, so the CRA guidance must be off.
result(("FAIL CRA guidance is on without eucra")) :-
    ismsa_craGuidance.

% The owner of a task is the owner of its parent, until someone sets another owner. "Test incident O1: owners of the
% tasks" (ismsa_zh511g1v) is in the Incidents list of Test home L6, whose owner is
% home-l6@example.com. Nine of its tasks have no stored owner, and get the owner of the incident.
% Seven of them are under the task "Incident communication". The task "Incident response" has the stored owner
% responder@example.com, and it keeps it. "Test task O1: under a task with a stored owner"
% (ismsa_o1nest01) is under "Incident response", and gets its owner. "Test task O3: a task that is
% not under a record" (ismsa_o1free01) is in the Incidents list, and gets the owner of the list,
% home-l6@example.com. Test tasks O4, O5, and O6 (ismsa_o1free02, ismsa_o1free03, and
% ismsa_o1free04) are a monthly, a quarterly, and an annual task in the same list, and get the same
% owner.

ismsa_expectTaskOwner(ismsa_h7hyd0kn, "responder@example.com").
ismsa_expectTaskOwner(ismsa_o1nest01, "responder@example.com").

ismsa_expectTaskOwner(Task, "home-l6@example.com") :-
    ancestor(Task, ismsa_zh511g1v),
    base_projectCardType(Task, "base/cardTypes/task"),
    Task != ismsa_h7hyd0kn,
    Task != ismsa_o1nest01.

result(("FAIL task owner", Task, Owner)) :-
    ismsa_expectTaskOwner(Task, Owner),
    not field(Task, "base/fieldTypes/owner", Owner).

result(("FAIL task with more than one owner", Task)) :-
    ismsa_expectTaskOwner(Task, _),
    #count { Owner : field(Task, "base/fieldTypes/owner", Owner) } > 1.

result(("FAIL tasks of incident O1 with the owner of the incident", N)) :-
    N = #count { Task : ismsa_expectTaskOwner(Task, "home-l6@example.com") },
    N != 9.

ismsa_testTaskOutsideRecord(ismsa_o1free01; ismsa_o1free02; ismsa_o1free03; ismsa_o1free04).

result(("FAIL a task in a list does not have the owner of the list", Task)) :-
    ismsa_testTaskOutsideRecord(Task),
    not field(Task, "base/fieldTypes/owner", "home-l6@example.com").

result(("FAIL fixture: task O3 is not in a list with an owner")) :-
    not card(ismsa_o1free01);
    not 1 = #count { Owner : parent(ismsa_o1free01, List), field(List, "base/fieldTypes/owner", Owner) }.

result(("FAIL fixture missing", Card)) :-
    Card = (ismsa_h7hyd0kn; ismsa_o1nest01; ismsa_o1free01; ismsa_o1free02; ismsa_o1free03; ismsa_o1free04),
    not card(Card).

% The tasks get an owner only in a programme made from the template "Governance programme". "Test
% incident O2: no task owners in an old home" (ismsa_nucu41r0) is in Test home L3, which is made
% from the old template. The incident has the owner incident-o2@example.com, and its ten tasks have
% no owner.

result(("FAIL owner of a task in an old home", Task)) :-
    ancestor(Task, ismsa_nucu41r0),
    field(Task, "base/fieldTypes/owner", _).

result(("FAIL fixture: incident O2 without its owner")) :-
    not field(ismsa_nucu41r0, "base/fieldTypes/owner", "incident-o2@example.com").

result(("FAIL fixture: incident O2 without its tasks")) :-
    not 10 = #count { Task : ancestor(Task, ismsa_nucu41r0), base_projectCardType(Task, "base/cardTypes/task") }.

% Planned evidence of a library (ismsa_libraryEvidence) is planned only in a programme that requires
% the library. The test declares the asset management process as evidence of the asset and risk
% management library. "Manage the assets of the organisation" plans it, and links it, in Test home
% N1 (ismsa_lfrehnrd, the library is required). It does not plan it in Test home L1
% (ismsa_u7wh9pho, "no" to the ISMS question and to the asset and risk question), where the
% process ismsa_dcn4s9wz is in the programme, or in Test home S5 (ismsa_ww5w6msv, no answer).

ismsa_libraryEvidence("ismsa_document_asset-management-process", "the asset and risk management library").

result(("FAIL evidence of a required library not planned or not linked", ismsa_lfrehnrd)) :-
    not ismsa_activityHasEvidence(ismsa_lfrehnrd, "ismsa_document_asset-management-process").

ismsa_testNotRequired(ismsa_u7wh9pho).
ismsa_testNotRequired(ismsa_ww5w6msv).

result(("FAIL evidence planned in a programme that does not require its library", Control)) :-
    ismsa_testNotRequired(Control),
    ismsa_plannedEvidenceInHome(Control, "ismsa_document_asset-management-process", _).

result(("FAIL evidence missing in a programme that does not require its library", Control)) :-
    ismsa_testNotRequired(Control),
    ismsa_activityMissingEvidence(Control, "ismsa_document_asset-management-process", _).

result(("FAIL button for evidence in a programme that does not require its library", Control)) :-
    ismsa_testNotRequired(Control),
    ismsa_activityCreate(Control, "ismsa_document_asset-management-process", _, _, _).

result(("FAIL evidence of a library linked in a programme that does not require it")) :-
    link(ismsa_dcn4s9wz, ismsa_u7wh9pho, "ismsa/linkTypes/evidences").

result(("FAIL fixture: the library is required", Control)) :-
    ismsa_testNotRequired(Control),
    ismsa_closestHome(Control, Home),
    ismsa_libraryRequired(Home, "the asset and risk management library").

result(("FAIL fixture: no answer in S5")) :-
    ismsa_homeAnswer(ismsa_cqt2nqt9, _, _).
