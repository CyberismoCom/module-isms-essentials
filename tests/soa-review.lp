%* Assertion tests for the review rules of the statement of applicability.
ismsa/calculations/soaControl registers the card type with base, and the
document control rules of base apply to it. These tests check that the
registration works. The rules themselves are tested in base.

Run from the project root:

    cyberismo calc run tests/soa-review.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Statement of applicability review
tests". The statement of applicability has no identifier field, so the tests
find each fixture by its title.
*%

% Policy checks: ismsa_test_expectPolicy(Title, PolicyTitle).
% A fixture must have each expected policy check, and no other one.
% Without a review task, only "Review task missing" fails.
ismsa_test_expectPolicy("SoA approved without review tasks", "Review task missing").
ismsa_test_expectPolicy("SoA approved with an open review", "Review task not completed").
ismsa_test_expectPolicy("SoA draft without a scope statement or a version", "Scope statement is a required field").
ismsa_test_expectPolicy("SoA draft without a scope statement or a version", "Version is a required field").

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
ismsa_test_expectNotDenied("SoA draft without review tasks", "Approve", "Fix the policy failures of the review tasks before approving").
% The fixture has no approval date. Approval sets it, as in base.
ismsa_test_expectAllowed("SoA draft with a closed review", "Approve").
% A reopened statement needs a new review, and a review task closed as not
% applicable does not count.
ismsa_test_expectNoPolicy("SoA reopened draft without a new review").
ismsa_test_expectDenied("SoA reopened draft without a new review", "Approve", "Complete a new review after reopening the document").
ismsa_test_expectNoPolicy("SoA draft with only a review closed as not applicable").
ismsa_test_expectDenied("SoA draft with only a review closed as not applicable", "Approve", "Add a review task before approving").
% The rules do not check archived documents, so "Archive" needs the scope
% statement and the version.
ismsa_test_expectDenied("SoA draft without a scope statement or a version", "Archive", "Fill in the scope statement field before archiving").
ismsa_test_expectDenied("SoA draft without a scope statement or a version", "Archive", "Fill in the version field before archiving").
ismsa_test_expectAllowed("SoA draft with a closed review", "Archive").

% Editing: ismsa_test_expectEditDenied(Title, Message) and
% ismsa_test_expectFieldEditDenied(Title, Field, Message). An approved
% statement is locked, its approval date too.
ismsa_test_expectEditDenied("SoA approved with a current review", "You cannot edit approved documents").
ismsa_test_expectFieldEditDenied("SoA approved with a current review", "ismsa/fieldTypes/soaScopeStatement", "You cannot edit approved documents").
ismsa_test_expectFieldEditDenied("SoA approved with a current review", "base/fieldTypes/approvalDate", "You cannot edit the approval date").
ismsa_test_expectFieldEditAllowed("SoA draft with a closed review", "ismsa/fieldTypes/soaScopeStatement").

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
ismsa_test_expected(Id) :- ismsa_test_expectEditDenied(Id, _).
ismsa_test_expected(Id) :- ismsa_test_expectFieldEditDenied(Id, _, _).
ismsa_test_expected(Id) :- ismsa_test_expectFieldEditAllowed(Id, _).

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

ismsa_test_failure(Id, "editing not denied") :-
    ismsa_test_expectEditDenied(Id, Message),
    ismsa_test_soaFixture(Id, Card),
    not editingContentDenied(Card, Message).

ismsa_test_failure(Id, @concatenate("field editing not denied: ", Field)) :-
    ismsa_test_expectFieldEditDenied(Id, Field, Message),
    ismsa_test_soaFixture(Id, Card),
    not editingFieldDenied(Card, Field, Message).

ismsa_test_failure(Id, @concatenate("field editing denied: ", Field)) :-
    ismsa_test_expectFieldEditAllowed(Id, Field),
    ismsa_test_soaFixture(Id, Card),
    editingFieldDenied(Card, Field, _).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
