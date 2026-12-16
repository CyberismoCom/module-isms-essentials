%* Assertion tests for the compliance score, for requirements that a
governance programme in another workspace assesses, and for the "governed by"
links (ismsa/calculations/complianceProgress, ismsa/calculations/programme, and
ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/compliance-score.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are the requirements under "Test content" > "Compliance
requirement assessment tests". The register has the label
"compliance-score". Requirements 8 and 11 are out of scope, and the other 18
requirements are in scope. Seven of them are OK.

The test gives facts that change the fixtures:
- Requirement 1 has nothing linked. Its only implementation is external, as
  secdeva says for a shared activity when the governance programme is in
  another workspace. The other workspace assesses all of it.
- Requirement 2 is OK, and it also has an external implementation. The other
  workspace assesses a part of it.
- Requirement 8 is not needed. It gets an external implementation and a link
  from an open task. Nothing is left to assess, so it has no external part.
- Requirement 12 is linked only to a task closed as not applicable, and it gets
  an external implementation. The excluded task does not count, so the other
  workspace assesses all of it.
- Requirement 5 is linked to a control that is out of scope. It gets an
  external implementation and a link from "Archived doc 31 without a
  classification", a document that does not apply and fails a policy check. A
  failing implementation counts even when it does not apply, so the requirement
  is "Not OK", and not external as a whole.
- Requirements 9 and 10 have nothing linked, and somebody has overridden their
  assessment to OK. They get an external implementation. An overridden
  assessment keeps a requirement in the score, so neither is external as a
  whole. Requirement 10 also fails a policy check of its own.
- Requirement 13 is OK, and it is hidden in the tree. The score leaves it out.
- "governed by" links between cards outside the homes and "Test home A" and
  "Test home B": the register of the requirements has links to both homes, and
  so has a conflict. Requirement 3 inside it has a link of its own to "Test home
  A". "Central controls outside a home" has a link to "Test home A", and the card
  "C1: Receive notifications, not in a home" inside it has a link to "Test home
  B". Requirement 3 also gets the identifier of NIS2 article 21 (2) (e), so
  that it has planned controls. "Test home A" has one of them, "Receive
  security issue notifications". The card "C1 coordinated vulnerability disclosure policy" inside C1 has
  no link of its own.

These facts change the scores of the register, so the tests are in their own
file and not in tests/internal-control.lp.
*%

ismsa_test_title(1, "Requirement 1: Nothing has been linked").
ismsa_test_title(2, "Requirement 2: Implemented by a control with valid evidence").
ismsa_test_title(3, "Requirement 3: Implemented by a control that has no evidence").
ismsa_test_title(5, "Requirement 5: Implemented by a control that is out of scope").
ismsa_test_title(9, "Requirement 9: Manually attested with an explanation").
ismsa_test_title(10, "Requirement 10: Assessment overridden without an explanation").
ismsa_test_title(8, "Requirement 8: Out of scope with a justification").
ismsa_test_title(12, "Requirement 12: Implemented only by a task closed as not applicable").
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
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(8, Card).
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(12, Card).
link(Task, Card, "ismsa/linkTypes/implements") :-
    ismsa_test_requirement(8, Card),
    field(Task, "title", "Compliance requirement test: open task").
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(5, Card).
link(Document, Card, "ismsa/linkTypes/implements") :-
    ismsa_test_requirement(5, Card),
    field(Document, "title", "Archived doc 31 without a classification").
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(9, Card).
ismsa_externalImplementation(Card, "ismsa_test_shared-activity") :- ismsa_test_requirement(10, Card).
hiddenInTreeView(Card) :- ismsa_test_requirement(13, Card).

ismsa_test_card(Name, Card) :-
    Name = ("Test home A"; "Test home B"; "Central controls outside a home"; "C1: Receive notifications, not in a home"; "C1 coordinated vulnerability disclosure policy"),
    field(Card, "title", Name).

link(Register, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_register(Register),
    ismsa_test_card(Name, Home),
    Name = ("Test home A"; "Test home B").
field(Card, "base/fieldTypes/identifier", "ismsa_nis2_art-21-2-e") :- ismsa_test_requirement(3, Card).
link(Card, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_requirement(3, Card),
    ismsa_test_card("Test home A", Home).
link(Card, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_card("Central controls outside a home", Card),
    ismsa_test_card("Test home A", Home).
link(Card, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_card("C1: Receive notifications, not in a home", Card),
    ismsa_test_card("Test home B", Home).

% Fixtures

ismsa_test_failure(Title, "missing") :-
    ismsa_test_title(N, Title),
    not ismsa_test_requirement(N, _).

ismsa_test_failure("Compliance requirement assessment tests", "missing") :-
    not ismsa_test_register(_).

ismsa_test_failure(Name, "missing") :-
    Name = ("Test home A"; "Test home B"; "Central controls outside a home"; "C1: Receive notifications, not in a home"; "C1 coordinated vulnerability disclosure policy"),
    not ismsa_test_card(Name, _).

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
    not ismsa_assessedRequirementWhollyExternal(Card).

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
    ismsa_assessedRequirementWhollyExternal(Card).

ismsa_test_failure("Requirement 2", "not external in part") :-
    ismsa_test_requirement(2, Card),
    not ismsa_assessedRequirementExternalImplementation(Card).

% A requirement that is not needed has no external part, and it keeps its
% explanation.

ismsa_test_failure("Requirement 8", "has an external part") :-
    ismsa_test_requirement(8, Card),
    ismsa_assessedRequirementExternalImplementation(Card).

ismsa_test_failure("Requirement 8", "explanation is not the one of a requirement that is not needed") :-
    ismsa_test_requirement(8, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement has been marked as not needed").

% A linked task closed as not applicable does not count. The other workspace
% assesses all of requirement 12.

ismsa_test_failure("Requirement 12", "assessment is not open") :-
    ismsa_test_requirement(12, Card),
    not field(Card, "base/fieldTypes/assessment", "open").

ismsa_test_failure("Requirement 12", "assessment count") :-
    ismsa_test_requirement(12, Card),
    #count { A : field(Card, "base/fieldTypes/assessment", A) } != 1.

ismsa_test_failure("Requirement 12", "not external") :-
    ismsa_test_requirement(12, Card),
    not ismsa_assessedRequirementWhollyExternal(Card).

% A failing implementation counts even when it does not apply. Requirement 5 is
% "Not OK", with one assessment, and it is not external as a whole.

ismsa_test_failure("Archived doc 31 without a classification", "fixture is not failing and excluded") :-
    not 1 { field(Document, "base/fieldTypes/assessment", "notApplicable") : base_policyCheckFailure(Document, _, _, _), field(Document, "title", "Archived doc 31 without a classification") }.

ismsa_test_failure("Requirement 5", "assessment is not notOk") :-
    ismsa_test_requirement(5, Card),
    not field(Card, "base/fieldTypes/assessment", "notOk").

ismsa_test_failure("Requirement 5", "assessment count") :-
    ismsa_test_requirement(5, Card),
    #count { A : field(Card, "base/fieldTypes/assessment", A) } != 1.

ismsa_test_failure("Requirement 5", "external as a whole") :-
    ismsa_test_requirement(5, Card),
    ismsa_assessedRequirementWhollyExternal(Card).

% An overridden assessment keeps a requirement in the score, with its
% assessment. Requirements 9 and 10 have an external part, but neither is
% external as a whole.

ismsa_test_failure(Title, "fixture has no overridden assessment") :-
    ismsa_test_requirement(N, Card),
    N = (9; 10),
    not fieldOverride(Card, "base/fieldTypes/assessment", _),
    ismsa_test_title(N, Title).

ismsa_test_failure(Title, "no external part") :-
    ismsa_test_requirement(N, Card),
    N = (9; 10),
    not ismsa_assessedRequirementExternalImplementation(Card),
    ismsa_test_title(N, Title).

ismsa_test_failure(Title, "external as a whole") :-
    ismsa_test_requirement(N, Card),
    N = (9; 10),
    ismsa_assessedRequirementWhollyExternal(Card),
    ismsa_test_title(N, Title).

ismsa_test_failure(Title, "not in the score") :-
    ismsa_test_requirement(N, Card),
    N = (9; 10),
    ismsa_test_register(Register),
    not ismsa_scoredRequirement(Register, Card),
    ismsa_test_title(N, Title).

% The central evidence of ismsa (ismsa_centralEvidence) is a programme
% implementation. Another identifier is not.

ismsa_test_failure("Central evidence", "no shared activity in the test content") :-
    not ismsa_centralEvidence(_, _, _).

ismsa_test_failure(Control, "central evidence is not a programme implementation") :-
    ismsa_centralEvidence(Control, _, _),
    not ismsa_programmeImplementation(Control).

ismsa_test_failure("ismsa_test_shared-activity", "a programme implementation") :-
    ismsa_programmeImplementation("ismsa_test_shared-activity").

% The score leaves out a requirement that is hidden in the tree.

ismsa_test_failure("Requirement 13", "hidden requirement counts in the score") :-
    ismsa_test_requirement(13, Card),
    ismsa_scoredRequirement(_, Card).

% The scores of the register. Six requirements have an external part (1, 2, 5,
% 9, 10, and 12), so the register has no total score. Requirements 1 and 12 are
% external as a whole. The score of the project work counts the 15 requirements
% that are in scope, not hidden, and not external as a whole. Six of them are OK
% (requirements 2, 7, 9, 10, 14, and 20): 100 * 6 / 15 = 40. The progress of the
% register is the score of the project work.

ismsa_test_failure("Register", "external count is not 6") :-
    ismsa_test_register(Register),
    not ismsa_scoreExternalPartCount(Register, 6).

ismsa_test_failure("Register", "has a total score") :-
    ismsa_test_register(Register),
    ismsa_scoreTotal(Register, _).

ismsa_test_failure("Register", "score of the project work is not 40") :-
    ismsa_test_register(Register),
    not ismsa_scoreProjectWork(Register, 40).

ismsa_test_failure("Register", "progress is not 40") :-
    ismsa_test_register(Register),
    not field(Register, "base/fieldTypes/progress", 40).

% Every other card with the label "compliance-score" has no external
% requirements. Its total score is the score of the project work.

ismsa_test_failure(Title, "total score is not the score of the project work") :-
    ismsa_scoreProjectWork(Card, Score),
    not ismsa_test_register(Card),
    not ismsa_scoreTotal(Card, Score),
    field(Card, "title", Title).

ismsa_test_failure("Score", "no other card with a score") :-
    not ismsa_scoreProjectWork(Card, _) : ismsa_scoredCard(Card), not ismsa_test_register(Card).

% "governed by" links. The register links to two programmes: a conflict. It gets
% a policy check failure and no programme, and the requirements inside it get
% none through its links. Requirement 3 has its own link, and the nearest link
% wins.

ismsa_test_failure("Register", "no policy check failure for several programmes") :-
    ismsa_test_register(Register),
    not base_policyCheckFailure(Register, "Governance programme", "Several governance programmes linked", _).

ismsa_test_failure("Register", "has a programme") :-
    ismsa_test_register(Register),
    ismsa_programmeOf(Register, _).

ismsa_test_failure("Requirement 1", "has a programme through the links of the register") :-
    ismsa_test_requirement(1, Card),
    ismsa_programmeOf(Card, _).

ismsa_test_failure("Requirement 3", "programme is not only Test home A") :-
    ismsa_test_requirement(3, Card),
    not 1 = #count { H : ismsa_programmeOf(Card, H) }.

ismsa_test_failure("Requirement 3", "programme is not Test home A") :-
    ismsa_test_requirement(3, Card),
    ismsa_test_card("Test home A", Home),
    not ismsa_programmeOf(Card, Home).

ismsa_test_failure("Requirement 3", "policy check failure for several programmes") :-
    ismsa_test_requirement(3, Card),
    base_policyCheckFailure(Card, "Governance programme", _, _).

% Requirement 3 finds its planned controls in its programme, through the link.
% The control in Test home A is linked to it, and it is not missing.

ismsa_test_failure("Requirement 3", "planned control of the programme not found") :-
    ismsa_test_requirement(3, Card),
    ismsa_test_card("Test home A", Home),
    not 1 { ismsa_plannedControlInHome(Card, "ismsa_control_receive-security-issue-notifications", Control) : ismsa_closestHome(Control, Home) }.

ismsa_test_failure("Requirement 3", "planned control of the programme not linked") :-
    ismsa_test_requirement(3, Card),
    ismsa_plannedControlInHome(Card, _, Control),
    not link(Control, Card, "ismsa/linkTypes/implements").

ismsa_test_failure("Requirement 3", "planned control of the programme is missing") :-
    ismsa_test_requirement(3, Card),
    ismsa_missingPlannedControl(Card, "ismsa_control_receive-security-issue-notifications").

% A link of a card inside a linked card wins over the link above it.

ismsa_test_failure("Central controls outside a home", "programme is not Test home A") :-
    ismsa_test_card("Central controls outside a home", Card),
    ismsa_test_card("Test home A", Home),
    not ismsa_programmeOf(Card, Home).

ismsa_test_failure("Central controls outside a home", "programme is not only Test home A") :-
    ismsa_test_card("Central controls outside a home", Card),
    not 1 = #count { H : ismsa_programmeOf(Card, H) }.

ismsa_test_failure("C1: Receive notifications, not in a home", "programme is not Test home B") :-
    ismsa_test_card("C1: Receive notifications, not in a home", Card),
    ismsa_test_card("Test home B", Home),
    not ismsa_programmeOf(Card, Home).

ismsa_test_failure("C1: Receive notifications, not in a home", "programme is not only Test home B") :-
    ismsa_test_card("C1: Receive notifications, not in a home", Card),
    not 1 = #count { H : ismsa_programmeOf(Card, H) }.

% A card with no link of its own has the programme of the nearest linked card
% above it.

ismsa_test_failure("C1 coordinated vulnerability disclosure policy", "programme is not Test home B") :-
    ismsa_test_card("C1 coordinated vulnerability disclosure policy", Card),
    ismsa_test_card("Test home B", Home),
    not ismsa_programmeOf(Card, Home).

ismsa_test_failure("C1 coordinated vulnerability disclosure policy", "programme is not only Test home B") :-
    ismsa_test_card("C1 coordinated vulnerability disclosure policy", Card),
    not 1 = #count { H : ismsa_programmeOf(Card, H) }.

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
