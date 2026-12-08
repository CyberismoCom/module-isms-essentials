%* Assertion tests for the assessment of internal controls and compliance
requirements (ismsa/calculations/internalControl and
ismsa/calculations/assessedComplianceRequirement)

Run from the project root:

    cyberismo calc run tests/internal-control.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Internal control tests" and
"Compliance requirement tests". The fixtures have no identifier field, so the
tests find each fixture by its title. The test gives the connector facts of the
external items that requirements 14 and 15 link to.
*%

% ismsa_test_expectAssessment(Title, Assessment)

ismsa_test_expectAssessment("Internal control 1: Draft document evidence", "inProgress").
ismsa_test_expectAssessment("Internal control 2: No evidence", "notStarted").
ismsa_test_expectAssessment("Internal control 3: Valid document evidence", "ok").
ismsa_test_expectAssessment("Internal control 4: Evidence has policy failures", "notOk").
ismsa_test_expectAssessment("Internal control 5: Both valid and draft evidence", "inProgress").
ismsa_test_expectAssessment("Internal control 6: Two valid pieces of evidence", "ok").
ismsa_test_expectAssessment("Internal control 7: One valid piece of evidence and another with failed checks", "notOk").
ismsa_test_expectAssessment("Internal control 8: Out of scope", "notApplicable").
ismsa_test_expectAssessment("Internal control 9: Control has a policy check failure", "notOk").
ismsa_test_expectAssessment("Internal control 10: Expired document", "notOk").
ismsa_test_expectAssessment("Internal control 11: Two reviews, old and new", "ok").
ismsa_test_expectAssessment("Internal control 12: Expired review", "notOk").
ismsa_test_expectAssessment("Internal control 13: Scoping has not been done", "open").
ismsa_test_expectAssessment("Internal control 14: No evidence and policy check failure", "notStarted").
ismsa_test_expectAssessment("Internal control 15: Assessment overridden with an explanation", "ok").
ismsa_test_expectAssessment("Internal control 16: Assessment overridden without an explanation", "ok").
ismsa_test_expectAssessment("Internal control 17: Out of scope without an owner", "notApplicable").
ismsa_test_expectAssessment("Internal control 18: Old failed review and new passed review", "ok").
ismsa_test_expectAssessment("Internal control 19: Old passed review and new failed review", "notOk").
ismsa_test_expectAssessment("Internal control 20: Failed review and passed review on the same day", "ok").
ismsa_test_expectAssessment("Internal control 21: Failed review and a new draft review", "notOk").
ismsa_test_expectAssessment("Internal control 22: Failed review and a later passed review of another kind", "notOk").
ismsa_test_expectAssessment("Internal control 23: Old failed review and new passed review with the same identifier", "ok").
ismsa_test_expectAssessment("Internal control 24: Latest review has expired and a superseded review is still valid", "notOk").
ismsa_test_expectAssessment("Internal control 25: Old review with a policy check failure and new valid review", "ok").
ismsa_test_expectAssessment("Internal control 26: Failed review and a later review that was reopened", "notOk").
ismsa_test_expectAssessment("Internal control 27: Valid evidence and an archived document", "ok").
ismsa_test_expectAssessment("Internal control 28: Only an archived document", "notStarted").
ismsa_test_expectAssessment("Internal control 29: An archived document and a draft document", "inProgress").
ismsa_test_expectAssessment("Internal control 30: Planned evidence is archived", "inProgress").
ismsa_test_expectAssessment("Internal control 31: Valid evidence and an archived document with a policy check failure", "ok").

ismsa_test_expectAssessment("Requirement 1: Nothing has been linked", "notStarted").
ismsa_test_expectAssessment("Requirement 2: Implemented by a control with valid evidence", "ok").
ismsa_test_expectAssessment("Requirement 3: Implemented by a control that has no evidence", "notStarted").
ismsa_test_expectAssessment("Requirement 4: Implemented by a control that has a policy check failure", "notOk").
ismsa_test_expectAssessment("Requirement 5: Implemented by a control that is out of scope", "notStarted").
ismsa_test_expectAssessment("Requirement 6: Implemented by a control that has not been scoped", "inProgress").
ismsa_test_expectAssessment("Requirement 7: Evidenced directly by a review", "ok").
ismsa_test_expectAssessment("Requirement 8: Out of scope with a justification", "notApplicable").
ismsa_test_expectAssessment("Requirement 9: Manually attested with an explanation", "ok").
ismsa_test_expectAssessment("Requirement 10: Assessment overridden without an explanation", "ok").
ismsa_test_expectAssessment("Requirement 11: Out of scope without a justification", "notApplicable").
ismsa_test_expectAssessment("Requirement 12: Implemented only by a task closed as not applicable", "notStarted").
ismsa_test_expectAssessment("Requirement 13: Implemented by a task closed as done", "ok").
ismsa_test_expectAssessment("Requirement 14: Implemented by an external item closed as done", "ok").
ismsa_test_expectAssessment("Requirement 15: Implemented only by an external item closed as not applicable", "notStarted").
ismsa_test_expectAssessment("Requirement 16: Implemented by a control with valid evidence and a control that has no evidence", "inProgress").
ismsa_test_expectAssessment("Requirement 17: Implemented only by an open task", "notStarted").
ismsa_test_expectAssessment("Requirement 18: Implemented by a control with valid evidence, and a planned implementation is missing", "notStarted").
ismsa_test_expectAssessment("Requirement 19: Implemented only by a control that is out of scope and has no owner", "notStarted").
ismsa_test_expectAssessment("Requirement 20: Evidenced by an old failed review and a new passed review", "ok").

% Requirement 18 is implemented like requirement 2, which is OK. Another module
% says that a planned implementation of it is missing, as secdeva does for a
% mapped card that is not in the project. The requirement is then not started,
% and the explanation names the missing card. No template card has the
% identifier, so the explanation gives the identifier.
ismsa_missingImplementation(Card, "ismsa_test_mapped-card") :-
    field(Card, "title", "Requirement 18: Implemented by a control with valid evidence, and a planned implementation is missing").

ismsa_test_failure("Requirement 18", "explanation does not give the missing implementation") :-
    field(Card, "title", "Requirement 18: Implemented by a control with valid evidence, and a planned implementation is missing"),
    not field(Card, "base/fieldTypes/assessmentExplanation", "The requirement is in scope, but the planned implementation \"ismsa_test_mapped-card\" is missing").

% External items for requirements 14 and 15. The requirements store the links to
% the items, and a connector would give these facts. No connector runs in the test.
externalItem(("ismsa-test", "DONE-1")).
field(("ismsa-test", "DONE-1"), "title", "External item closed as done").
field(("ismsa-test", "DONE-1"), "workflowStateCategory", "closed").
externalItem(("ismsa-test", "NA-1")).
field(("ismsa-test", "NA-1"), "title", "External item closed as not applicable").
field(("ismsa-test", "NA-1"), "workflowStateCategory", "closed").
closedNotApplicable(("ismsa-test", "NA-1")).

% The latest closed review decides. In internal controls 18, 20, and 23 a later review
% supersedes the failed review. The failed review keeps its own assessment.
ismsa_test_failure(Title, "the failed review is not superseded") :-
    Title = ("Internal control 18: Old failed review and new passed review"; "Internal control 20: Failed review and passed review on the same day"; "Internal control 23: Old failed review and new passed review with the same identifier"),
    field(Control, "title", Title),
    not ismsa_supersededReview(Control, Review) :
        link(Review, Control, "ismsa/linkTypes/evidences"),
        field(Review, "workflowState", "Failed").

ismsa_test_failure(Title, "a superseded review does not keep its own assessment") :-
    ismsa_supersededReview(_, Review),
    field(Review, "workflowState", "Failed"),
    field(Review, "title", Title),
    not field(Review, "base/fieldTypes/assessment", "notOk").

% A draft review, the latest review, and a review of another kind are never superseded.
% A reopened review is a draft that still has a review date. It does not supersede the
% failed review of internal control 26.
ismsa_test_failure(Title, "review is superseded") :-
    Title = ("New passed review 18"; "New failed review 19"; "Afternoon passed review 20"; "Failed review 21"; "Draft review 21"; "Failed review 22 of kind A"; "Passed review 22 of kind B"; "New passed review 23"; "New passed review 24 that has expired"; "New valid review 25"; "Failed review 26"; "Reopened review 26"; "New review 11"),
    field(Review, "title", Title),
    ismsa_supersededReview(_, Review).

% A superseded review does not count for the expiry of the evidence. In internal
% control 24 the latest review has expired, and the earlier review is still valid.
ismsa_test_failure(Title, "no policy check failure for expired reviews") :-
    Title = "Internal control 24: Latest review has expired and a superseded review is still valid",
    field(Control, "title", Title),
    not base_policyCheckFailure(Control, "Internal control", "All linked reviews have expired", _).

ismsa_test_failure(Title, "the valid review is not superseded") :-
    Title = "Old passed review 24 with a long review period",
    field(Review, "title", Title),
    not ismsa_supersededReview(_, Review).

% A policy check failure of a superseded review does not count. In internal control
% 25 the earlier review has no owner. It is superseded and keeps its failure.
ismsa_test_failure(Title, "the review is not superseded") :-
    Title = "Old review 25 without an owner",
    field(Review, "title", Title),
    not ismsa_supersededReview(_, Review).

ismsa_test_failure(Title, "the superseded review does not keep its policy check failure") :-
    Title = "Old review 25 without an owner",
    field(Review, "title", Title),
    not base_policyCheckFailure(Review, _, "Owner is a required field", _).

% Evidence with the assessment "notApplicable", such as an archived document, does not
% count. In internal controls 27 to 30 the archived document is "notApplicable".
% Internal controls 27, 28, and 30 fail if this evidence counts again. Internal control 29
% checks the other direction: a draft still keeps the control "inProgress" when the other
% evidence does not apply.
ismsa_test_failure(Title, "the archived document is not notApplicable") :-
    Title = ("Archived doc 27"; "Archived doc 28"; "Archived doc 29"; "Archived doc 30"),
    field(Document, "title", Title),
    not field(Document, "base/fieldTypes/assessment", "notApplicable").

ismsa_test_failure(Title, "explanation does not say that no linked evidence applies") :-
    Title = "Internal control 28: Only an archived document",
    field(Control, "title", Title),
    not field(Control, "base/fieldTypes/assessmentExplanation", "The control is in scope, but none of its linked evidence applies").

% An archived document is "notApplicable" also when it fails a policy check. The
% failure still shows on the document. Internal control 31 is "ok".
ismsa_test_failure(Title, "the archived document with a failure is not notApplicable") :-
    Title = "Archived doc 31 without a classification",
    field(Document, "title", Title),
    not field(Document, "base/fieldTypes/assessment", "notApplicable").

ismsa_test_failure(Title, "the archived document does not keep its policy check failure") :-
    Title = "Archived doc 31 without a classification",
    field(Document, "title", Title),
    not base_policyCheckFailure(Document, _, "Classification is a required field", _).

ismsa_test_failure(Title, "missing") :-
    Title = "Archived doc 31 without a classification",
    not field(_, "title", Title).

% Internal control 30 plans a review and a document as its evidence, in the same way as
% ismsa/calculations/centralControls. The planned document is archived, so it does not
% count, and planned evidence is missing.
ismsa_centralEvidence("ismsa_test_planned-evidence-control", "ismsa_test_planned-review", "Planned review").
ismsa_centralEvidence("ismsa_test_planned-evidence-control", "ismsa_test_planned-document", "Planned document").

ismsa_test_failure(Title, "explanation does not say that planned evidence is missing") :-
    Title = "Internal control 30: Planned evidence is archived",
    field(Control, "title", Title),
    not field(Control, "base/fieldTypes/assessmentExplanation", "The control is in scope, but some of its planned evidence is missing").

% ismsa_test_expectStatus(Title, Status indicator)

ismsa_test_expectStatus("Internal control 1: Draft document evidence", "active").
ismsa_test_expectStatus("Internal control 2: No evidence", "initial").
ismsa_test_expectStatus("Internal control 13: Scoping has not been done", "initial").
ismsa_test_expectStatus("Internal control 14: No evidence and policy check failure", "error").

% A card that is out of scope, or closed as not applicable, needs no owner and
% no classification. Internal control 17 has no owner, and requirement 19 must
% not become "Not OK" because of it. The assertion covers every card of the
% project, for example the home library fixtures that are out of scope.
ismsa_test_failure(Title, @concatenate("required field check on a card that is out of scope or not applicable: ", Check)) :-
    card(Card),
    field(Card, "title", Title),
    ismsa_test_outOfScopeOrNotApplicable(Card),
    base_policyCheckFailure(Card, "ISMS", Check, _),
    Check = ("Owner is a required field"; "Classification is a required field").

ismsa_test_outOfScopeOrNotApplicable(Card) :- field(Card, "workflowState", "Out of scope").
ismsa_test_outOfScopeOrNotApplicable(Card) :- field(Card, "workflowState", "Closed as not applicable").

% Fixtures

ismsa_test_expected(Title) :- ismsa_test_expectAssessment(Title, _).
ismsa_test_expected(Title) :- ismsa_test_expectStatus(Title, _).

ismsa_test_fixture(Title, Card) :-
    ismsa_test_expected(Title),
    field(Card, "title", Title).

% Assertions

ismsa_test_failure(Title, "missing") :-
    ismsa_test_expected(Title),
    not ismsa_test_fixture(Title, _).

ismsa_test_failure(Title, @concatenate("assessment is not ", Expected)) :-
    ismsa_test_expectAssessment(Title, Expected),
    ismsa_test_fixture(Title, Card),
    not field(Card, "base/fieldTypes/assessment", Expected).

ismsa_test_failure(Title, "assessment count") :-
    ismsa_test_expectAssessment(Title, _),
    ismsa_test_fixture(Title, Card),
    #count { A : field(Card, "base/fieldTypes/assessment", A) } != 1.

ismsa_test_failure(Title, @concatenate("status indicator is not ", Expected)) :-
    ismsa_test_expectStatus(Title, Expected),
    ismsa_test_fixture(Title, Card),
    not field(Card, "statusIndicator", Expected).

% No assessed compliance requirement is Open: requirements start in scope, so they
% have no state that is not scoped yet.

ismsa_test_failure(Title, "requirement is open") :-
    base_projectCardType(Card, "ismsa/cardTypes/assessedComplianceRequirement"),
    field(Card, "base/fieldTypes/assessment", "open"),
    field(Card, "title", Title).

% Every internal control fixture has an expected assessment.

ismsa_test_failure(Title, "internal control fixture without an expected assessment") :-
    base_projectCardType(Card, "ismsa/cardTypes/internalControl"),
    parent(Card, ismsa_9r7airhi),
    field(Card, "title", Title),
    not ismsa_test_expectAssessment(Title, _).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
