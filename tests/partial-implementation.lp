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
