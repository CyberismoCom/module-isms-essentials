%* Assertion tests for a governance programme in another workspace: the cards
inside a declared card, and the planned controls of their requirements
(ismsa/calculations/programme and
ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/programme-external.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are under "Test content" > "Compliance requirement assessment
tests". The test gives facts that change them:
- The register declares that its programme is in another workspace, as
  secdeva says for a security project with the answer "In another workspace".
- Requirement 1 has nothing linked. It gets the identifier of NIS2 article 23,
  so that it has two planned controls. The programme in another workspace has
  them, so they are external, not missing, and the other workspace assesses all
  of the requirement.
- Requirement 3 gets the identifier of NIS2 article 21 (2) (e) and a "governed
  by" link to "Test home A". A programme in this workspace wins, so its planned
  control that "Test home A" does not have is still missing.

These facts change the scores of the register, so the tests are in their own
file.
*%

ismsa_test_requirement(N, Card) :-
    N = 1,
    field(Card, "title", "Requirement 1: Nothing has been linked"),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_test_requirement(N, Card) :-
    N = 3,
    field(Card, "title", "Requirement 3: Implemented by a control that has no evidence"),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_test_register(Card) :-
    field(Card, "title", "Compliance requirement assessment tests"),
    base_projectCardType(Card, "ismsa/cardTypes/register").

ismsa_test_homeA(Home) :-
    field(Home, "title", "Test home A"),
    base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

% The facts of the scenario

ismsa_programmeExternalDeclared(Register) :- ismsa_test_register(Register).

field(Card, "base/fieldTypes/identifier", "ismsa_nis2_art-23") :- ismsa_test_requirement(1, Card).

field(Card, "base/fieldTypes/identifier", "ismsa_nis2_art-21-2-e") :- ismsa_test_requirement(3, Card).
link(Card, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_requirement(3, Card),
    ismsa_test_homeA(Home).

% Fixtures

ismsa_test_failure("Requirement 1", "missing") :-
    not ismsa_test_requirement(1, _).

ismsa_test_failure("Requirement 3", "missing") :-
    not ismsa_test_requirement(3, _).

ismsa_test_failure("Register", "missing") :-
    not ismsa_test_register(_).

ismsa_test_failure("Test home A", "missing") :-
    not ismsa_test_homeA(_).

% The declared card and the cards inside it have the programme in another
% workspace

ismsa_test_failure("Register", "programme is not in another workspace") :-
    ismsa_test_register(Register),
    not ismsa_programmeExternal(Register).

ismsa_test_failure("Requirement 1", "programme is not in another workspace") :-
    ismsa_test_requirement(1, Card),
    not ismsa_programmeExternal(Card).

% The planned controls of requirement 1 are external, not missing

ismsa_test_failure("Requirement 1", @concatenate("planned control is not external: ", Control)) :-
    ismsa_test_requirement(1, Card),
    Control = ("ismsa_control_contact-with-authorities"; "ismsa_control_notify-about-vulnerabilities-and-incidents"),
    not ismsa_externalImplementation(Card, Control).

ismsa_test_failure("Requirement 1", @concatenate("planned control is missing: ", Control)) :-
    ismsa_test_requirement(1, Card),
    ismsa_missingImplementation(Card, Control).

ismsa_test_failure("Requirement 1", "not external as a whole") :-
    ismsa_test_requirement(1, Card),
    not ismsa_assessedRequirementWhollyExternal(Card).

ismsa_test_failure("Requirement 1", "assessment is not open") :-
    ismsa_test_requirement(1, Card),
    not field(Card, "base/fieldTypes/assessment", "open").

% A programme in this workspace wins: requirement 3 keeps its programme, and
% its planned control that "Test home A" does not have is missing

ismsa_test_failure("Requirement 3", "programme is in another workspace") :-
    ismsa_test_requirement(3, Card),
    ismsa_programmeExternal(Card).

ismsa_test_failure("Requirement 3", "programme is not Test home A") :-
    ismsa_test_requirement(3, Card),
    ismsa_test_homeA(Home),
    not ismsa_programmeOf(Card, Home).

ismsa_test_failure("Requirement 3", "planned control is not missing") :-
    ismsa_test_requirement(3, Card),
    not ismsa_missingImplementation(Card, "ismsa_control_manage-vulnerabilities-and-updates").

ismsa_test_failure("Requirement 3", "planned control is external") :-
    ismsa_test_requirement(3, Card),
    ismsa_externalImplementation(Card, _).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
