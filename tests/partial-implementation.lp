%* Assertion tests for requirements whose planned activities cover only a part of them
(ismsa_plannedImplementationPartial, ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/partial-implementation.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the requirements under "Test content" > "Compliance requirement
assessment tests". The test gives four of them an identifier and a "governed by" link to a
test home, where the planned activity "Receive security issue notifications" is OK:

- Requirement 1 has only the planned activity.
- Requirement 12 also has a task closed as not applicable, which does not count.
- Requirement 13 also has a task closed as done, which covers the rest.
- Requirement 5 also has an activity that is not needed. Its planned activities cover all of it.
*%

ismsa_test_case("Requirement 1: Nothing has been linked", "ismsa_test_partial", "inProgress").
ismsa_test_case("Requirement 12: Implemented only by a task closed as not applicable", "ismsa_test_partial", "inProgress").
ismsa_test_case("Requirement 13: Implemented by a task closed as done", "ismsa_test_partial", "ok").
ismsa_test_case("Requirement 5: Implemented by a control that is out of scope", "ismsa_test_full", "ok").

ismsa_plannedImplementationPartial("ismsa_test_partial").
ismsa_plannedImplementation(("ismsa_test_partial"; "ismsa_test_full"), "ismsa_control_receive-security-issue-notifications").

field(Card, "base/fieldTypes/identifier", Identifier) :-
    ismsa_test_case(Title, Identifier, _),
    field(Card, "title", Title).

ismsa_test_home(ismsa_w3dawss4).

link(Card, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_case(Title, _, _),
    field(Card, "title", Title),
    ismsa_test_home(Home).

result(("FAIL the planned activity is not OK in the test home")) :-
    not field(Card, "base/fieldTypes/assessment", "ok") :
        field(Card, "base/fieldTypes/identifier", "ismsa_control_receive-security-issue-notifications"),
        ismsa_test_home(Home),
        ismsa_closestHome(Card, Home).

ismsa_test_found(Title) :-
    ismsa_test_case(Title, _, _),
    field(Card, "title", Title),
    ismsa_plannedControlInHome(Card, _, _).

result(("FAIL fixture missing or not linked to the planned activity", Title)) :-
    ismsa_test_case(Title, _, _),
    not ismsa_test_found(Title).

result(("FAIL assessment", Title, Assessment)) :-
    ismsa_test_case(Title, _, Expected),
    field(Card, "title", Title),
    field(Card, "base/fieldTypes/assessment", Assessment),
    Assessment != Expected.

result(("FAIL not exactly one assessment", Title)) :-
    ismsa_test_case(Title, _, _),
    field(Card, "title", Title),
    #count { A : ismsa_assessedRequirementAssessment(Card, A, _) } != 1.

result(("FAIL explanation", Title)) :-
    ismsa_test_case(Title, _, "inProgress"),
    field(Card, "title", Title),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement is needed, but the planned activities cover only a part of it. Link the activity or the process that covers the rest").

result(("FAIL NIS2 Article 21(2)(e) is not partial")) :-
    not ismsa_plannedImplementationPartial("ismsa_nis2_art-21-2-e").

%
% A partly covered requirement with other work that is not ready gets the assessment of that work,
% and only that one. The test adds these requirements as facts. Each one is partly covered, and its
% planned activity "Receive security issue notifications" is OK in the test home.
%
% - "failing": a second planned activity fails a policy check.
% - "pending": a second planned activity is not ready.
% - "missing": a second planned activity is not in the test home.
% - "policy": the requirement itself fails a policy check.
% - "out": the requirement is not needed.
% - "plain": nothing else, so the assessment is that of a partly covered requirement.
%

ismsa_tpiCase("failing"; "pending"; "missing"; "policy"; "out"; "plain").

ismsa_tpiCard((ismsa_tpirequirement, Name), "ismsa/cardTypes/assessedComplianceRequirement", ("ismsa_test_partial", Name)) :- ismsa_tpiCase(Name).
ismsa_tpiCard((ismsa_tpiactivity, Name), "ismsa/cardTypes/internalControl", ("ismsa_test_activity", Name)) :- Name = ("failing"; "pending").

projectCard(Card) :- ismsa_tpiCard(Card, _, _).
card(Card) :- ismsa_tpiCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_tpiCard(Card, CardType, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_tpiCard(Card, _, Identifier).
field(Card, "workflowState", "Needed") :- ismsa_tpiCard(Card, _, _), Card != (ismsa_tpirequirement, "out").
field((ismsa_tpirequirement, "out"), "workflowState", "Not needed").

% Without these fields, the cards fail policy checks that these cases do not test

field((ismsa_tpirequirement, "out"), "base/fieldTypes/justification", "Test justification").
field((ismsa_tpiactivity, Name), "base/fieldTypes/owner", "owner@example.com") :- ismsa_tpiCard((ismsa_tpiactivity, Name), _, _).
field((ismsa_tpiactivity, Name), "base/fieldTypes/informationClassification", "internal") :- ismsa_tpiCard((ismsa_tpiactivity, Name), _, _).

parent((ismsa_tpiactivity, Name), Home) :- ismsa_tpiCard((ismsa_tpiactivity, Name), _, _), ismsa_test_home(Home).
link((ismsa_tpirequirement, Name), Home, "ismsa/linkTypes/governedBy") :- ismsa_tpiCase(Name), ismsa_test_home(Home).

ismsa_plannedImplementationPartial(("ismsa_test_partial", Name)) :- ismsa_tpiCase(Name).
ismsa_plannedImplementation(("ismsa_test_partial", Name), "ismsa_control_receive-security-issue-notifications") :- ismsa_tpiCase(Name).
ismsa_plannedImplementation(("ismsa_test_partial", Name), ("ismsa_test_activity", Name)) :- Name = ("failing"; "pending").
ismsa_plannedImplementation(("ismsa_test_partial", "missing"), "ismsa_control_test-missing").

policyCheckFailure(((ismsa_tpirequirement, "policy"); (ismsa_tpiactivity, "failing")), "Test", "Test check", "The test check fails").

result(("FAIL fixture: the planned activity is not linked", Name)) :-
    ismsa_tpiCase(Name),
    not ismsa_plannedControlInHome((ismsa_tpirequirement, Name), _, _).

ismsa_tpiExpected(("failing"; "policy"), "notOk").
ismsa_tpiExpected("pending", "inProgress").
ismsa_tpiExpected("missing", "notStarted").
ismsa_tpiExpected("out", "notApplicable").
ismsa_tpiExpected("plain", "inProgress").

result(("FAIL assessment", Name, Assessment)) :-
    ismsa_tpiExpected(Name, Assessment),
    not ismsa_assessedRequirementAssessment((ismsa_tpirequirement, Name), Assessment, _).

result(("FAIL number of assessments", Name, N)) :-
    ismsa_tpiCase(Name),
    N = #count { A, X : ismsa_assessedRequirementAssessment((ismsa_tpirequirement, Name), A, X) },
    N != 1.

ismsa_tpiPartial(Name) :-
    ismsa_tpiCase(Name),
    ismsa_assessedRequirementAssessment((ismsa_tpirequirement, Name), "inProgress", "The requirement is needed, but the planned activities cover only a part of it. Link the activity or the process that covers the rest").

result(("FAIL the other work is not in the assessment", Name)) :-
    ismsa_tpiPartial(Name),
    Name != "plain".

result("FAIL a partly covered requirement") :-
    not ismsa_tpiPartial("plain").
