%* Assertion tests for the review rules of the statement of applicability
(ismsa/calculations/soaControl)

Run from the project root:

    cyberismo calc run tests/soa-review.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Statement of applicability review
tests". The statement of applicability has no identifier field, so the tests
find each fixture by its title.
*%

% Policy checks: ismsa_test_expectPolicy(Title, PolicyTitle).
% A fixture must have each expected policy check, and no other one.
% Without a review task, only "Review task missing" fails. "Failing policy
% checks in all review tasks" needs a review task.
ismsa_test_expectPolicy("SoA approved without review tasks", "Review task missing").
ismsa_test_expectPolicy("SoA approved with an open review", "The review subtasks of approved documents must be closed").

% Fixtures without policy checks: ismsa_test_expectNoPolicy(Title).
ismsa_test_expectNoPolicy("SoA draft without review tasks").
ismsa_test_expectNoPolicy("SoA draft with a closed review").
ismsa_test_expectNoPolicy("SoA approved with a current review").

% Denied transitions: ismsa_test_expectDenied(Title, Transition, Message),
% ismsa_test_expectNotDenied(Title, Transition, Message), and
% ismsa_test_expectAllowed(Title, Transition).
% A statement of applicability without review tasks cannot be approved, and
% the message says why.
ismsa_test_expectDenied("SoA draft without review tasks", "Approve", "Add a review task before approving").
ismsa_test_expectNotDenied("SoA draft without review tasks", "Approve", "Fix policy failures in at least one of the review subtask(s) before approving").
% The fixture has no approval date. Approval sets it, as in base.
ismsa_test_expectAllowed("SoA draft with a closed review", "Approve").

% Fields set on a transition: ismsa_test_expectSetField(Title, Transition, Field).
ismsa_test_expectSetField("SoA draft with a closed review", "Approve", "base/fieldTypes/approvalDate").

% Bind the expectations to the fixture cards

ismsa_test_soaPage(Page) :-
    projectCard(Page),
    field(Page, "title", "Statement of applicability review tests").

ismsa_test_soaFixture(Id, Card) :-
    ismsa_test_soaPage(Page),
    parent(Card, Page),
    projectCard(Card),
    field(Card, "title", Id).

ismsa_test_expected(Id) :- ismsa_test_expectPolicy(Id, _).
ismsa_test_expected(Id) :- ismsa_test_expectNoPolicy(Id).
ismsa_test_expected(Id) :- ismsa_test_expectDenied(Id, _, _).
ismsa_test_expected(Id) :- ismsa_test_expectNotDenied(Id, _, _).
ismsa_test_expected(Id) :- ismsa_test_expectAllowed(Id, _).
ismsa_test_expected(Id) :- ismsa_test_expectSetField(Id, _, _).

% Assertions

ismsa_test_failure(Id, "missing") :-
    ismsa_test_expected(Id),
    not ismsa_test_soaFixture(Id, _).

ismsa_test_failure(Id, "title is not unique") :-
    ismsa_test_expected(Id),
    #count { Card : ismsa_test_soaFixture(Id, Card) } > 1.

ismsa_test_failure(Id, @concatenate("policy check missing: ", Title)) :-
    ismsa_test_expectPolicy(Id, Title),
    ismsa_test_soaFixture(Id, Card),
    not base_policyCheckFailure(Card, _, Title, _).

ismsa_test_failure(Id, @concatenate("unexpected policy check: ", Title)) :-
    ismsa_test_soaFixture(Id, Card),
    base_policyCheckFailure(Card, _, Title, _),
    not ismsa_test_expectPolicy(Id, Title).

ismsa_test_failure(Id, @concatenate("not denied: ", Message)) :-
    ismsa_test_expectDenied(Id, Transition, Message),
    ismsa_test_soaFixture(Id, Card),
    not transitionDenied(Card, Transition, Message).

ismsa_test_failure(Id, @concatenate("denied: ", Message)) :-
    ismsa_test_expectNotDenied(Id, Transition, Message),
    ismsa_test_soaFixture(Id, Card),
    transitionDenied(Card, Transition, Message).

ismsa_test_failure(Id, @concatenate("denied: ", Message)) :-
    ismsa_test_expectAllowed(Id, Transition),
    ismsa_test_soaFixture(Id, Card),
    transitionDenied(Card, Transition, Message).

ismsa_test_failure(Id, @concatenate("not set on transition: ", Field)) :-
    ismsa_test_expectSetField(Id, Transition, Field),
    ismsa_test_soaFixture(Id, Card),
    not onTransitionSetField(Card, Transition, Card, Field, _).

% Assessment (E20-D30): a statement is assessed as a document, so that it can be planned evidence.
ismsa_test_expectAssessment("SoA draft without review tasks", "open").
ismsa_test_expectAssessment("SoA approved with a current review", "ok").
ismsa_test_expectAssessment("SoA approved without review tasks", "notOk").

ismsa_test_failure(Id, @concatenate("assessment is not ", Assessment)) :-
    ismsa_test_expectAssessment(Id, Assessment),
    ismsa_test_soaFixture(Id, Card),
    not field(Card, "base/fieldTypes/assessment", Assessment).

% Identifier (E20-D30): only the template gives a statement the identifier of the planned
% evidence. The card type is also used for other documents, for example a privacy notice, which
% are not evidence. "Privacy notice for customers" is a card of the type without the identifier,
% as a card made from the template before version 1.17.0.
ismsa_test_expectIdentifier("SoA made from the template", "yes").
ismsa_test_expectIdentifier("Privacy notice for customers", "no").

ismsa_test_expected(Id) :- ismsa_test_expectIdentifier(Id, _).

ismsa_test_failure(Id, "no identifier of the planned evidence") :-
    ismsa_test_expectIdentifier(Id, "yes"),
    ismsa_test_soaFixture(Id, Card),
    not field(Card, "base/fieldTypes/identifier", "ismsa_document_statement-of-applicability").

ismsa_test_failure(Id, "has an identifier") :-
    ismsa_test_expectIdentifier(Id, "no"),
    ismsa_test_soaFixture(Id, Card),
    field(Card, "base/fieldTypes/identifier", _).

% The rules of ismsa that read documents include the statement (ismsa_assessedDocument): it is
% evidence that moves, and a reviewer who also owns it is a conflict of duties. The test gives
% "SoA made from the template" and its review task the same owner.

field(Card, "base/fieldTypes/owner", "soa-owner@example.com") :-
    ismsa_test_soaFixture("SoA made from the template", Card).
field(Task, "base/fieldTypes/owner", "soa-owner@example.com") :-
    ismsa_test_soaFixture("SoA made from the template", Card),
    parent(Task, Card),
    base_projectCardType(Task, "base/cardTypes/reviewTask").

% The same person as owner and reviewer also fails a policy check of the document.
ismsa_test_expectPolicy("SoA made from the template", "Reviewer cannot be the same as document owner").

ismsa_test_failure("SoA made from the template", "not evidence that moves") :-
    ismsa_test_soaFixture("SoA made from the template", Card),
    not ismsa_movableEvidence(Card).

ismsa_test_failure("SoA made from the template", "no conflict of duties") :-
    ismsa_test_soaFixture("SoA made from the template", Card),
    not ismsa_dutyConflict(Card, "soa-owner@example.com", _).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).

