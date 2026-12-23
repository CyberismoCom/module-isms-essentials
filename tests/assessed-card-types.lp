% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/assessed-card-types.lp homeContent:ismsa_yt892ym6 openRequirements:ismsa_yt892ym6 plannedImplementation:ismsa_tstactowned securityRoles:ismsa_tstactowned)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% A card type of another module that uses the rules of the assessed compliance requirement
% (ismsa_assessedRequirementCardType), and the row of a long list on the start page
% (ismsa_homeRequirementsSummary). The rules are in
% ismsa/calculations/assessedComplianceRequirement.
%
% The test adds a list with six cards of the card type "ismsb/cardTypes/annexAControl" to test home
% C1 (ismsa_yt892ym6) as facts. They are not in the project. C1 has the open requirement Article
% 21(2)(i) (ismsa_q7w3nx5e) in another list.

ismsa_assessedRequirementCardType("ismsb/cardTypes/annexAControl", "control", "Annex A control").
ismsa_homeRequirementsSummary("ismsa_test_act_list", "controls").

ismsa_actCase("none"; "done"; "failed"; "out"; "unjustified").

ismsa_actCard(ismsa_tstactlist, "ismsa/cardTypes/register", "ismsa_test_act_list", ismsa_yt892ym6).
ismsa_actCard(ismsa_tstacttheme, "ismsa/cardTypes/register", "ismsa_test_act_theme", ismsa_tstactlist).
ismsa_actCard((ismsa_tstactctl, Case), "ismsb/cardTypes/annexAControl", ("ismsa_test_act", Case), ismsa_tstacttheme) :- ismsa_actCase(Case).
% A control with an owner, for the reports plannedImplementation and securityRoles
ismsa_actCard(ismsa_tstactowned, "ismsb/cardTypes/annexAControl", "ismsa_test_act_owned", ismsa_tstacttheme).
ismsa_actCard(ismsa_tstacttask, "base/cardTypes/task", "ismsa_test_act_task", ismsa_yt892ym6).

projectCard(Card) :- ismsa_actCard(Card, _, _, _).
card(Card) :- ismsa_actCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_actCard(Card, CardType, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_actCard(Card, _, Identifier, _).
field(Card, "title", "Test card") :- ismsa_actCard(Card, _, _, _).
field(Card, "rank", "0|zz") :- ismsa_actCard(Card, _, _, _).
parent(Card, Parent) :- ismsa_actCard(Card, _, _, Parent).

field((ismsa_tstactctl, ("none"; "done"; "failed")), "workflowState", "Needed").
policyCheckFailure((ismsa_tstactctl, "failed"), "Test", "Test failure", "Test failure").
field((ismsa_tstactctl, ("out"; "unjustified")), "workflowState", "Not needed").
field((ismsa_tstactctl, "out"), "base/fieldTypes/justification", "Test justification").
field(ismsa_tstactowned, "workflowState", "Not needed").
field(ismsa_tstactowned, "base/fieldTypes/justification", "Test justification").
field(ismsa_tstactowned, "base/fieldTypes/owner", "control.owner@example.com").
field(ismsa_tstacttask, "workflowState", "Closed as done").
field(ismsa_tstacttask, "base/fieldTypes/informationClassification", "internal").
field(ismsa_tstacttask, "workflowStateCategory", "closed").
link(ismsa_tstacttask, (ismsa_tstactctl, "done"), "ismsa/linkTypes/implements").

% The card type is not in this project, so the test declares its calculated fields

calculatedField("ismsb/cardTypes/annexAControl", ("base/fieldTypes/assessment"; "base/fieldTypes/assessmentExplanation")).

% The assessment, with the noun of the card type

ismsa_actExpected("none", "notStarted", "The control is needed, but nothing has been linked to implement it yet").
ismsa_actExpected("done", "ok", "The control is needed, and the linked implementation is acceptable").
ismsa_actExpected("failed", "notOk", "The control has failed policy checks").
ismsa_actExpected("out", "notApplicable", "The control has been marked as not needed").

result(("FAIL assessment", Case)) :-
    ismsa_actExpected(Case, Assessment, Explanation),
    not ismsa_assessedRequirementAssessment((ismsa_tstactctl, Case), Assessment, Explanation).

result(("FAIL fields", Case)) :-
    ismsa_actExpected(Case, Assessment, Explanation),
    not field((ismsa_tstactctl, Case), "base/fieldTypes/assessment", Assessment).

result(("FAIL not exactly one assessment", Case)) :-
    ismsa_actCase(Case),
    #count { A, E : ismsa_assessedRequirementAssessment((ismsa_tstactctl, Case), A, E) } != 1.

% The policy checks and the denied transition name the control

result("FAIL no policy check failure for a control without a justification") :-
    not policyCheckFailure((ismsa_tstactctl, "unjustified"), "Annex A control", "Justification missing", "A justification of the need is mandatory when the control has been marked as not needed. Set this field", "base/fieldTypes/justification").

result("FAIL no successful policy check") :-
    not policyCheckSuccess((ismsa_tstactctl, "done"), "Annex A control assessment", "Annex A control is acceptable: The control is needed, and the linked implementation is acceptable").

result("FAIL no successful policy check for a control that is not needed") :-
    not policyCheckSuccess((ismsa_tstactctl, "out"), "Annex A control assessment", "Annex A control is acceptable: The control has been marked as not needed").

result("FAIL the transition is not denied") :-
    not transitionDenied((ismsa_tstactctl, "none"), "Mark as not needed", "To mark this control as not needed, you must first provide a justification. Fill in the field 'Justification of the need'.").

% The texts of a requirement do not change

result("FAIL the requirement does not say requirement") :-
    not ismsa_assessedRequirementNoun(ismsa_q7w3nx5e, "requirement").

result(("FAIL more than one noun", Card)) :-
    ismsa_assessedRequirement(Card),
    #count { Noun : ismsa_assessedRequirementNoun(Card, Noun) } != 1.

% The start page: one row for the list, and a row for each open requirement of the other lists

ismsa_actReport("homeContent"; "openRequirements").
ismsa_actRow("homeContent", Card) :- ismsa_testQueryChildResult("homeContent", _, ("openRequirement", Card), "requirements").
ismsa_actRow("openRequirements", Card) :- ismsa_testQueryChildResult("openRequirements", _, Card, "requirements").

result(("FAIL no row for the list", Report)) :-
    ismsa_actReport(Report),
    not ismsa_testQueryChildResult(Report, _, ("summary", ismsa_tstactlist), "summaries").

result(("FAIL a control has its own row", Report, Case)) :-
    ismsa_actRow(Report, (ismsa_tstactctl, Case)).

result(("FAIL the open requirement of another list has no row", Report)) :-
    ismsa_actReport(Report),
    not ismsa_actRow(Report, ismsa_q7w3nx5e).

ismsa_actNumber("needed", 3).
ismsa_actNumber("ok", 1).
ismsa_actNumber("notStarted", 1).
ismsa_actNumber("notOk", 1).
ismsa_actNumber(("inProgress"; "open"), 0).

result(("FAIL number", Report, Name, Number)) :-
    ismsa_actReport(Report),
    ismsa_actNumber(Name, Number),
    not ismsa_testQueryResultField(Report, ("summary", ismsa_tstactlist), Name, Number, "integer").

result(("FAIL missing activities of a control in the table", Report, Case)) :-
    ismsa_testQueryChildResult(Report, ("openRequirement", (ismsa_tstactctl, Case)), _, "missing"),
    ismsa_actReport(Report).

result(("FAIL no plural noun in the row of the list", Report)) :-
    ismsa_actReport(Report),
    not ismsa_testQueryResultField(Report, ("summary", ismsa_tstactlist), "pluralNoun", "controls", "shortText").

% The tile of the dashboard counts the controls: one of the three needed controls is OK

ismsa_homeRequirementsTile("ismsa_test_act_theme", 99, "Test tile").

result("FAIL the tile does not show the share of the controls that are OK") :-
    not ismsa_homeRequirementsProgress(ismsa_yt892ym6, "ismsa_test_act_theme", 33).

% The other reports

result("FAIL plannedImplementation does not name the control") :-
    not ismsa_testQueryResultField("plannedImplementation", _, "noun", "control", "shortText").

result("FAIL securityRoles does not list the owner of the control") :-
    not ismsa_testQueryChildResult("securityRoles", ("group", "controlCards"), ("person", "controlCards", "control.owner@example.com"), "people").
