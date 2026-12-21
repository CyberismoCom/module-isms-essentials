%* Assertion tests for the score of the project work when the governance
programme is in the same workspace (ismsa/calculations/complianceProgress)

Run from the project root:

    cyberismo calc run tests/compliance-score-programme.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are the requirements under "Test content" > "Compliance
requirement assessment tests". The test links the register to "Test home A"
with "governed by", as secdeva does for a security project at the root of the
workspace. The register is then the project of its requirements, and the cards
of "Test home A" are the work of the programme. The test gives facts that
change the fixtures:

- Requirement 1 has nothing linked. It gets the control "A1: Receive
  notifications, valid evidence" (OK) of the programme. It has only programme
  work.
- Requirement 2 is OK on a control of the project. It also gets the control
  "A4: Follow regulation, review expired" (Not OK) of the programme. Its
  assessment is "Not OK", and its project part is OK.
- Requirement 16 is in progress on two controls of the project, and gets A1. Its
  project part is not OK.
- Requirement 7 is OK on a review. A programme implementation of ismsa
  (ismsa_control_manage-assets) is missing, as secdeva says for a shared
  activity that the programme does not have. Its assessment is "Not started",
  and its project part is OK.
- Requirement 20 is OK on a review, and gets A1. A card of the project
  (ismsa_test_project-activity) is missing. Its project part is not OK, and it
  is not programme work as a whole.
- Requirement 13 is OK on a task of the project. The test gives the task the
  identifier of a control of the programme. The task is not in the programme, so
  it stays project work.
- Requirement 9 is attested manually (OK, overridden), and gets A4. An
  overridden assessment counts in the score of the project work.
- Requirement 3 gets the identifier of NIS2 article 21 (2) (e). Its planned
  control in "Test home A" is programme work, and its own control is project
  work.

- Every requirement inside a home gets a "governed by" link to "Test home A",
  as a project inside its programme (the original structure) could have. The
  tree wins, so such a requirement has no project and no programme part.

No requirement has an external part, so the register has both scores.
*%

ismsa_test_title(1, "Requirement 1: Nothing has been linked").
ismsa_test_title(2, "Requirement 2: Implemented by a control with valid evidence").
ismsa_test_title(3, "Requirement 3: Implemented by a control that has no evidence").
ismsa_test_title(7, "Requirement 7: Evidenced directly by a review").
ismsa_test_title(9, "Requirement 9: Manually attested with an explanation").
ismsa_test_title(13, "Requirement 13: Implemented by a task closed as done").
ismsa_test_title(16, "Requirement 16: Implemented by a control with valid evidence and a control that has no evidence").
ismsa_test_title(20, "Requirement 20: Evidenced by an old failed review and a new passed review").

ismsa_test_requirement(N, Card) :-
    ismsa_test_title(N, Title),
    field(Card, "title", Title),
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement").

ismsa_test_register(Card) :-
    field(Card, "title", "Compliance requirement assessment tests"),
    base_projectCardType(Card, "ismsa/cardTypes/register").

ismsa_test_card(Name, Card) :-
    Name = ("Test home A"; "A1: Receive notifications, valid evidence"; "A4: Follow regulation, review expired"; "Compliance requirement test: task closed as done"),
    field(Card, "title", Name).

% The facts of the scenario

link(Register, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_test_register(Register),
    ismsa_test_card("Test home A", Home).

link(Control, Card, "ismsa/linkTypes/implements") :-
    ismsa_test_requirement(N, Card),
    N = (1; 16; 20),
    ismsa_test_card("A1: Receive notifications, valid evidence", Control).

link(Control, Card, "ismsa/linkTypes/implements") :-
    ismsa_test_requirement(N, Card),
    N = (2; 9),
    ismsa_test_card("A4: Follow regulation, review expired", Control).

ismsa_missingImplementation(Card, "ismsa_control_manage-assets") :- ismsa_test_requirement(7, Card).
ismsa_missingImplementation(Card, "ismsa_test_project-activity") :- ismsa_test_requirement(20, Card).

field(Task, "base/fieldTypes/identifier", "ismsa_control_follow-changes-in-regulation") :-
    ismsa_test_card("Compliance requirement test: task closed as done", Task).

field(Card, "base/fieldTypes/identifier", "ismsa_nis2_art-21-2-e") :- ismsa_test_requirement(3, Card).

link(Requirement, Home, "ismsa/linkTypes/governedBy") :-
    ismsa_assessedRequirement(Requirement),
    ismsa_closestHome(Requirement, _),
    ismsa_test_card("Test home A", Home).

% Fixtures

ismsa_test_failure(Title, "missing") :-
    ismsa_test_title(N, Title),
    not ismsa_test_requirement(N, _).

ismsa_test_failure("Compliance requirement assessment tests", "missing") :-
    not ismsa_test_register(_).

ismsa_test_failure(Name, "missing") :-
    Name = ("Test home A"; "A1: Receive notifications, valid evidence"; "A4: Follow regulation, review expired"; "Compliance requirement test: task closed as done"),
    not ismsa_test_card(Name, _).

ismsa_test_failure("A1", "fixture is not OK") :-
    ismsa_test_card("A1: Receive notifications, valid evidence", Control),
    not field(Control, "base/fieldTypes/assessment", "ok").

ismsa_test_failure("A4", "fixture is not Not OK") :-
    ismsa_test_card("A4: Follow regulation, review expired", Control),
    not field(Control, "base/fieldTypes/assessment", "notOk").

% Every requirement of the register has the register as its project

ismsa_test_failure(Title, "project is not the register") :-
    ismsa_test_requirement(N, Card),
    ismsa_test_register(Register),
    not ismsa_requirementProject(Card, Register),
    ismsa_test_title(N, Title).

% Requirement 1: only programme work. It is OK in the total, and the score of
% the project work leaves it out.

ismsa_test_failure("Requirement 1", "assessment is not ok") :-
    ismsa_test_requirement(1, Card),
    not field(Card, "base/fieldTypes/assessment", "ok").

ismsa_test_failure("Requirement 1", "control of the programme is not a programme implementation") :-
    ismsa_test_requirement(1, Card),
    ismsa_test_card("A1: Receive notifications, valid evidence", Control),
    not ismsa_requirementProgrammeImplementation(Card, Control).

ismsa_test_failure("Requirement 1", "not programme work as a whole") :-
    ismsa_test_requirement(1, Card),
    not ismsa_assessedRequirementWhollyProgramme(Card).

ismsa_test_failure("Requirement 1", "external") :-
    ismsa_test_requirement(1, Card),
    ismsa_assessedRequirementExternalImplementation(Card).

% Requirement 2: the programme part fails, and the project part is OK.

ismsa_test_failure("Requirement 2", "assessment is not notOk") :-
    ismsa_test_requirement(2, Card),
    not field(Card, "base/fieldTypes/assessment", "notOk").

ismsa_test_failure("Requirement 2", "no programme part") :-
    ismsa_test_requirement(2, Card),
    not ismsa_assessedRequirementProgrammePart(Card).

ismsa_test_failure("Requirement 2", "programme work as a whole") :-
    ismsa_test_requirement(2, Card),
    ismsa_assessedRequirementWhollyProgramme(Card).

ismsa_test_failure("Requirement 2", "project part is not OK") :-
    ismsa_test_requirement(2, Card),
    not ismsa_assessedRequirementProjectPartOk(Card).

% Requirement 16: the programme part is OK, and the project part is pending.

ismsa_test_failure("Requirement 16", "project part is OK") :-
    ismsa_test_requirement(16, Card),
    ismsa_assessedRequirementProjectPartOk(Card).

ismsa_test_failure("Requirement 16", "no programme part") :-
    ismsa_test_requirement(16, Card),
    not ismsa_assessedRequirementProgrammePart(Card).

% Requirement 7: a missing programme implementation is a programme part. It
% makes the assessment "Not started", and the project part stays OK.

ismsa_test_failure("Requirement 7", "assessment is not notStarted") :-
    ismsa_test_requirement(7, Card),
    not field(Card, "base/fieldTypes/assessment", "notStarted").

ismsa_test_failure("Requirement 7", "missing implementation is not of the programme") :-
    ismsa_test_requirement(7, Card),
    not ismsa_missingProgrammeImplementation(Card, "ismsa_control_manage-assets").

ismsa_test_failure("Requirement 7", "project part is not OK") :-
    ismsa_test_requirement(7, Card),
    not ismsa_assessedRequirementProjectPartOk(Card).

% Requirement 20: a missing card of the project is project work. It keeps the
% project part from being OK, and the requirement in the score.

ismsa_test_failure("Requirement 20", "missing card of the project is of the programme") :-
    ismsa_test_requirement(20, Card),
    ismsa_missingProgrammeImplementation(Card, "ismsa_test_project-activity").

ismsa_test_failure("Requirement 20", "project part is OK") :-
    ismsa_test_requirement(20, Card),
    ismsa_assessedRequirementProjectPartOk(Card).

ismsa_test_failure("Requirement 20", "programme work as a whole") :-
    ismsa_test_requirement(20, Card),
    ismsa_assessedRequirementWhollyProgramme(Card).

% Requirement 13: a card of the project with the identifier of a programme
% implementation stays project work.

ismsa_test_failure("Requirement 13", "card of the project is a programme implementation") :-
    ismsa_test_requirement(13, Card),
    ismsa_requirementProgrammeImplementation(Card, _).

ismsa_test_failure("Requirement 13", "has a programme part") :-
    ismsa_test_requirement(13, Card),
    ismsa_assessedRequirementProgrammePart(Card).

ismsa_test_failure("Requirement 13", "project part is not OK") :-
    ismsa_test_requirement(13, Card),
    not ismsa_assessedRequirementProjectPartOk(Card).

% Requirement 9: an overridden assessment counts in the score of the project
% work, also with a failing programme part.

ismsa_test_failure("Requirement 9", "no programme part") :-
    ismsa_test_requirement(9, Card),
    not ismsa_assessedRequirementProgrammePart(Card).

ismsa_test_failure("Requirement 9", "programme work as a whole") :-
    ismsa_test_requirement(9, Card),
    ismsa_assessedRequirementWhollyProgramme(Card).

ismsa_test_failure("Requirement 9", "project part is not OK") :-
    ismsa_test_requirement(9, Card),
    not ismsa_assessedRequirementProjectPartOk(Card).

% Requirement 3: the planned control in the programme is programme work, and the
% control of the project is project work.

ismsa_test_failure("Requirement 3", "planned control is not a programme implementation") :-
    ismsa_test_requirement(3, Card),
    not 1 { ismsa_requirementProgrammeImplementation(Card, Control) : ismsa_plannedControlInHome(Card, _, Control) }.

ismsa_test_failure("Requirement 3", "control of the project is a programme implementation") :-
    ismsa_test_requirement(3, Card),
    ismsa_requirementProgrammeImplementation(Card, Control),
    not ismsa_plannedControlInHome(Card, _, Control).

ismsa_test_failure("Requirement 3", "project part is OK") :-
    ismsa_test_requirement(3, Card),
    ismsa_assessedRequirementProjectPartOk(Card).

% The scores of the register. 18 requirements are in scope and not hidden.
% Seven have a programme part (1, 2, 3, 7, 9, 16, and 20).
%
% Total: five are OK (1, 9, 10, 13, and 18): 100 * 5 / 18 = 27. The progress of
% the register is the total.
%
% Score of the project work: requirement 1 is left out, so 17 count. Six have a
% project part that is OK (2, 7, 9, 10, 13, and 18): 100 * 6 / 17 = 35.

ismsa_test_failure("Register", "external part count is not 0") :-
    ismsa_test_register(Register),
    not ismsa_scoreExternalPartCount(Register, 0).

ismsa_test_failure("Register", "programme part count is not 7") :-
    ismsa_test_register(Register),
    not ismsa_scoreProgrammePartCount(Register, 7).

ismsa_test_failure("Register", "total score is not 27") :-
    ismsa_test_register(Register),
    not ismsa_scoreTotal(Register, 27).

ismsa_test_failure("Register", "score of the project work is not 35") :-
    ismsa_test_register(Register),
    not ismsa_scoreProjectWork(Register, 35).

ismsa_test_failure("Register", "progress is not the total score") :-
    ismsa_test_register(Register),
    not field(Register, "base/fieldTypes/progress", 27).

% A card without a project keeps one number: the registers of the homes in the
% test content have no programme part, even when their planned controls are in
% the home.

ismsa_test_failure(Title, "has a programme part") :-
    ismsa_scoreProgrammePartCount(Card, Count),
    Count > 0,
    not ismsa_test_register(Card),
    field(Card, "title", Title).

ismsa_test_failure(Title, "total score is not the score of the project work") :-
    ismsa_scoreProjectWork(Card, Score),
    not ismsa_test_register(Card),
    not ismsa_scoreTotal(Card, Score),
    field(Card, "title", Title).

ismsa_test_failure(Title, "requirement inside a home has a project") :-
    ismsa_requirementProject(Requirement, _),
    ismsa_closestHome(Requirement, _),
    field(Requirement, "title", Title).

ismsa_test_failure("Score", "no card of a home with a planned control in the home") :-
    not 1 { ismsa_plannedControlInHome(Requirement, _, _) : ismsa_closestHome(Requirement, _) }.

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
