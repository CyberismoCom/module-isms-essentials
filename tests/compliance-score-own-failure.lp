%* Assertion test: a requirement that fails a policy check of its own is not
external as a whole (ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/compliance-score-own-failure.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixture is "Requirement 1: Nothing has been linked" under "Test content" >
"Compliance requirement assessment tests". The test gives it an external
implementation, so that the other workspace would assess all of it, and a
policy check failure of its own. The requirement stays in the score with the
assessment "Not OK", so that the failure gets attention. The other tests of
requirement 1 expect no failure, so this test is in its own file.
*%

ismsa_test_requirement(Card) :-
    field(Card, "title", "Requirement 1: Nothing has been linked"),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_test_register(Card) :-
    field(Card, "title", "Compliance requirement assessment tests"),
    base_projectCardType(Card, "ismsa/cardTypes/register").

ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(Card).

policyCheckFailure(Card, "Compliance requirement test", "Test failure", "The test gives this failure.") :-
    ismsa_test_requirement(Card).

ismsa_test_failure("Requirement 1", "missing") :-
    not ismsa_test_requirement(_).

ismsa_test_failure("Requirement 1", "no external part") :-
    ismsa_test_requirement(Card),
    not ismsa_assessedRequirementExternalImplementation(Card).

ismsa_test_failure("Requirement 1", "external as a whole") :-
    ismsa_test_requirement(Card),
    ismsa_assessedRequirementWhollyExternal(Card).

ismsa_test_failure("Requirement 1", "not in the score") :-
    ismsa_test_requirement(Card),
    ismsa_test_register(Register),
    not ismsa_scoredRequirement(Register, Card).

ismsa_test_failure("Requirement 1", "assessment is not notOk") :-
    ismsa_test_requirement(Card),
    not field(Card, "base/fieldTypes/assessment", "notOk").

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
