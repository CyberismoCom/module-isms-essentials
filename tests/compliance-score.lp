%* Assertion tests for the compliance score and for requirements that a
governance programme in another workspace assesses
(ismsa/calculations/complianceProgress, ismsa/calculations/programme, and
ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/compliance-score.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the requirements under "Test content" > "Compliance
requirement assessment tests". The register has the label
"compliance-score". Requirements 8 and 11 are out of scope, and the other 18
requirements are in scope. Seven of them are OK.

The test gives three facts that change the fixtures:
- Requirement 1 has nothing linked. Its only implementation is external, as
  secdeva says for a shared activity when the governance programme is in
  another workspace. The other workspace assesses all of it.
- Requirement 2 is OK, and it also has an external implementation. The other
  workspace assesses a part of it.
- Requirement 13 is OK, and it is hidden in the tree. The score leaves it out.

These facts change the scores of the register, so the tests are in their own
file and not in tests/internal-control.lp.
*%

ismsa_test_title(1, "Requirement 1: Nothing has been linked").
ismsa_test_title(2, "Requirement 2: Implemented by a control with valid evidence").
ismsa_test_title(13, "Requirement 13: Implemented by a task closed as done").

ismsa_test_requirement(N, Card) :-
    ismsa_test_title(N, Title),
    field(Card, "title", Title),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_test_register(Card) :-
    field(Card, "title", "Compliance requirement assessment tests"),
    base_projectCardType(Card, "ismsa/cardTypes/register").

% The facts of the scenario

ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(1, Card).
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(2, Card).
hiddenInTreeView(Card) :- ismsa_test_requirement(13, Card).

% Fixtures

ismsa_test_failure(Title, "missing") :-
    ismsa_test_title(N, Title),
    not ismsa_test_requirement(N, _).

ismsa_test_failure("Compliance requirement assessment tests", "missing") :-
    not ismsa_test_register(_).

% A requirement that the other workspace assesses completely is Open, with an
% explanation. It is external, and it is not missing.

ismsa_test_failure("Requirement 1", "assessment is not open") :-
    ismsa_test_requirement(1, Card),
    not field(Card, "base/fieldTypes/assessment", "open").

ismsa_test_failure("Requirement 1", "explanation does not say that the governance programme assesses it") :-
    ismsa_test_requirement(1, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement is needed. The governance programme in another workspace assesses it").

ismsa_test_failure("Requirement 1", "not external") :-
    ismsa_test_requirement(1, Card),
    not ismsa_assessedRequirementExternal(Card).

% A requirement that the other workspace assesses in part keeps the assessment of
% the project part. The explanation says that the programme assesses the rest.

ismsa_test_failure("Requirement 2", "assessment is not ok") :-
    ismsa_test_requirement(2, Card),
    not field(Card, "base/fieldTypes/assessment", "ok").

ismsa_test_failure("Requirement 2", "explanation does not say that the governance programme assesses the rest") :-
    ismsa_test_requirement(2, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement is needed, and the linked implementation is acceptable. The governance programme in another workspace assesses the rest").

ismsa_test_failure("Requirement 2", "external as a whole") :-
    ismsa_test_requirement(2, Card),
    ismsa_assessedRequirementExternal(Card).

ismsa_test_failure("Requirement 2", "not external in part") :-
    ismsa_test_requirement(2, Card),
    not ismsa_assessedRequirementExternalPart(Card).

% The score leaves out a requirement that is hidden in the tree.

ismsa_test_failure("Requirement 13", "hidden requirement counts in the score") :-
    ismsa_test_requirement(13, Card),
    ismsa_scoreRequirement(_, Card).

% The scores of the register. Two requirements are external, so the register
% has no total score. The score of the project work counts the 16 requirements
% that are in scope, not hidden, and not external as a whole. Six of them are
% OK (requirements 2, 7, 9, 10, 14, and 20): 100 * 6 / 16 = 37. The progress
% of the register is the score of the project work.

ismsa_test_failure("Register", "external count is not 2") :-
    ismsa_test_register(Register),
    not ismsa_scoreExternalCount(Register, 2).

ismsa_test_failure("Register", "has a total score") :-
    ismsa_test_register(Register),
    ismsa_scoreTotal(Register, _).

ismsa_test_failure("Register", "score of the project work is not 37") :-
    ismsa_test_register(Register),
    not ismsa_scoreProject(Register, 37).

ismsa_test_failure("Register", "progress is not 37") :-
    ismsa_test_register(Register),
    not field(Register, "base/fieldTypes/progress", 37).

% Every other card with the label "compliance-score" has no external
% requirements. Its total score is the score of the project work.

ismsa_test_failure(Title, "total score is not the score of the project work") :-
    ismsa_scoreProject(Card, Score),
    not ismsa_test_register(Card),
    not ismsa_scoreTotal(Card, Score),
    field(Card, "title", Title).

ismsa_test_failure("Score", "no other card with a score") :-
    not ismsa_scoreProject(Card, _) : ismsa_scoreScope(Card), not ismsa_test_register(Card).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
