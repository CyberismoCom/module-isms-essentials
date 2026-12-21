%* Assertion tests for the stage and the assessment of assessed security
requirements (ismsa/calculations/assessedSecurityRequirement)

Run from the project root:

    cyberismo calc run tests/security-requirements.lp

The tests pass when "results" is empty. Each result is one failed assertion.
The fixtures are under "Test content" > "Security requirement assessment
tests". Each fixture has an identifier of the form ismsa_test_sr_<case>.
*%

% External items, as a connector would emit them. The fixtures store the links
% to the items with "implements" or "evidences". No connector runs in the test.
%
% Implementation work: an issue closed as done, an issue closed as not
% applicable, two issues in progress, an issue that the connector could not map
% to a workflow state category, and an item with the assessment "notApplicable".
externalItem(("ismsa-test", "SR-DONE-1")).
field(("ismsa-test", "SR-DONE-1"), "title", "External item closed as done").
field(("ismsa-test", "SR-DONE-1"), "workflowStateCategory", "closed").
externalItem(("ismsa-test", "SR-NA-1")).
field(("ismsa-test", "SR-NA-1"), "title", "External item closed as not applicable").
field(("ismsa-test", "SR-NA-1"), "workflowStateCategory", "closed").
closedNotApplicable(("ismsa-test", "SR-NA-1")).
externalItem(("ismsa-test", "SR-WORK-1")).
field(("ismsa-test", "SR-WORK-1"), "title", "External item in progress").
field(("ismsa-test", "SR-WORK-1"), "workflowStateCategory", "active").
externalItem(("ismsa-test", "SR-WORK-2")).
field(("ismsa-test", "SR-WORK-2"), "title", "External item in progress").
field(("ismsa-test", "SR-WORK-2"), "workflowStateCategory", "active").
externalItem(("ismsa-test", "SR-WORK-3")).
field(("ismsa-test", "SR-WORK-3"), "title", "External item without a state").
externalItem(("ismsa-test", "SR-WORK-NA-1")).
field(("ismsa-test", "SR-WORK-NA-1"), "title", "External item not applicable").
field(("ismsa-test", "SR-WORK-NA-1"), "base/fieldTypes/assessment", "notApplicable").

% Verifications: tests with the assessment of their latest run, a test that has
% not run yet, and a verification closed as not applicable.
externalItem(("ismsa-test", "SR-TEST-PASS-1")).
field(("ismsa-test", "SR-TEST-PASS-1"), "title", "Test that passed").
field(("ismsa-test", "SR-TEST-PASS-1"), "base/fieldTypes/assessment", "ok").
externalItem(("ismsa-test", "SR-TEST-PASS-2")).
field(("ismsa-test", "SR-TEST-PASS-2"), "title", "Test that passed").
field(("ismsa-test", "SR-TEST-PASS-2"), "base/fieldTypes/assessment", "ok").
externalItem(("ismsa-test", "SR-TEST-PASS-3")).
field(("ismsa-test", "SR-TEST-PASS-3"), "title", "Test that passed").
field(("ismsa-test", "SR-TEST-PASS-3"), "base/fieldTypes/assessment", "ok").
externalItem(("ismsa-test", "SR-TEST-PASS-4")).
field(("ismsa-test", "SR-TEST-PASS-4"), "title", "Test that passed").
field(("ismsa-test", "SR-TEST-PASS-4"), "base/fieldTypes/assessment", "ok").
externalItem(("ismsa-test", "SR-TEST-FAIL-1")).
field(("ismsa-test", "SR-TEST-FAIL-1"), "title", "Test that failed").
field(("ismsa-test", "SR-TEST-FAIL-1"), "base/fieldTypes/assessment", "notOk").
externalItem(("ismsa-test", "SR-TEST-FAIL-2")).
field(("ismsa-test", "SR-TEST-FAIL-2"), "title", "Test that failed").
field(("ismsa-test", "SR-TEST-FAIL-2"), "base/fieldTypes/assessment", "notOk").
externalItem(("ismsa-test", "SR-TEST-NEW-1")).
field(("ismsa-test", "SR-TEST-NEW-1"), "title", "Test that has not run yet").
externalItem(("ismsa-test", "SR-NA-2")).
field(("ismsa-test", "SR-NA-2"), "title", "External verification closed as not applicable").
field(("ismsa-test", "SR-NA-2"), "workflowStateCategory", "closed").
closedNotApplicable(("ismsa-test", "SR-NA-2")).

% Items of the fixtures with parts: a test that passed, an issue closed as
% done, a verification closed as not applicable, and an issue in progress.
externalItem(("ismsa-test", "SR-TEST-PASS-5")).
field(("ismsa-test", "SR-TEST-PASS-5"), "title", "Test that passed").
field(("ismsa-test", "SR-TEST-PASS-5"), "base/fieldTypes/assessment", "ok").
externalItem(("ismsa-test", "SR-DONE-2")).
field(("ismsa-test", "SR-DONE-2"), "title", "External item closed as done").
field(("ismsa-test", "SR-DONE-2"), "workflowStateCategory", "closed").
externalItem(("ismsa-test", "SR-NA-3")).
field(("ismsa-test", "SR-NA-3"), "title", "External verification closed as not applicable").
field(("ismsa-test", "SR-NA-3"), "workflowStateCategory", "closed").
closedNotApplicable(("ismsa-test", "SR-NA-3")).
externalItem(("ismsa-test", "SR-WORK-4")).
field(("ismsa-test", "SR-WORK-4"), "title", "External item in progress").
field(("ismsa-test", "SR-WORK-4"), "workflowStateCategory", "active").

% A task in the state "Closed as not applicable" verifies
% "verification-task-not-applicable" through a calculated link, as a module can
% emit it. The task has no identifier, so the rule names its card key.
link(ismsa_avbvovtc, Requirement, "ismsa/linkTypes/evidences") :-
    ismsa_test_srFixture("ismsa_test_sr_verification-task-not-applicable", Requirement).

% ismsa_test_expectSr(Identifier, Stage, Explanation)
ismsa_test_expectSr("ismsa_test_sr_out-of-scope", "notApplicable", "The requirement has been marked as not needed").
ismsa_test_expectSr("ismsa_test_sr_out-of-scope-no-justification", "notApplicable", "The requirement has been marked as not needed").
ismsa_test_expectSr("ismsa_test_sr_not-reviewed", "notStarted", "The requirement is needed, but no review role has answered yet").
ismsa_test_expectSr("ismsa_test_sr_partly-reviewed", "reviewInProgress", "The requirement is under review, but the review roles have not all answered yet").
ismsa_test_expectSr("ismsa_test_sr_changes-needed", "notOk", "A review of the requirement asks for changes").
ismsa_test_expectSr("ismsa_test_sr_not-verified", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_archived-document", "contentReady", "The requirement has been reviewed, but everything that verifies it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_implementation-open", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_test_expectSr("ismsa_test_sr_implementation-external-open", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_test_expectSr("ismsa_test_sr_test-passed", "ok", "The requirement has been reviewed and verified").
ismsa_test_expectSr("ismsa_test_sr_test-failed", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks: Test that failed").
ismsa_test_expectSr("ismsa_test_sr_test-not-run", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_review-pending", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_review-passed", "ok", "The requirement has been reviewed and verified").
ismsa_test_expectSr("ismsa_test_sr_part-failing", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks: Security requirement test: Security review asks for changes").
ismsa_test_expectSr("ismsa_test_sr_implementation-task-done", "toBeVerified", "The implementation work is done, but nothing verifies the requirement yet").
ismsa_test_expectSr("ismsa_test_sr_implementation-not-applicable", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_implementation-task-not-applicable", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_verification-task-not-applicable", "contentReady", "The requirement has been reviewed, but everything that verifies it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_implementation-external-done", "toBeVerified", "The implementation work is done, but nothing verifies the requirement yet").
ismsa_test_expectSr("ismsa_test_sr_implementation-external-not-applicable", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_verification-external-not-applicable", "contentReady", "The requirement has been reviewed, but everything that verifies it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_verified-implementation-open", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_test_expectSr("ismsa_test_sr_test-mixed", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks: Test that failed").
ismsa_test_expectSr("ismsa_test_sr_implementation-external-no-state", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").
ismsa_test_expectSr("ismsa_test_sr_review-record-missing", "notOk", "The requirement has failed policy checks").
ismsa_test_expectSr("ismsa_test_sr_review-comment-missing", "notOk", "The requirement has failed policy checks").
ismsa_test_expectSr("ismsa_test_sr_verification-complete-and-pending", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_two-failing-verifications", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks: Security requirement test: test review passed without an owner and 1 more").

% Parts: detailed requirements that are linked to the fixture with "is part of
% requirement". A part is a condition and not a verification. A part that is
% open or that fails holds the requirement back ("part-failing" is above). A
% part that is OK does not verify the requirement: without a verification of
% the requirement itself, the stage is "to be verified", also when the
% implementation work is done or the only verification is not applicable. A
% part that is not needed is ignored.
ismsa_test_expectSr("ismsa_test_sr_part-open", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_part-done", "toBeVerified", "The parts of the requirement are done, but nothing verifies the requirement itself yet").
ismsa_test_expectSr("ismsa_test_sr_part-done-verified", "ok", "The requirement has been reviewed and verified").
ismsa_test_expectSr("ismsa_test_sr_part-not-needed", "contentReady", "The requirement has been reviewed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_part-done-work-done", "toBeVerified", "The parts of the requirement are done, but nothing verifies the requirement itself yet").
ismsa_test_expectSr("ismsa_test_sr_part-done-verification-not-applicable", "toBeVerified", "The parts of the requirement are done, but nothing verifies the requirement itself yet").

% A part that is OK does not hide the other parts or the implementation work:
% a failing part, an open part, and open work each decide before it.
ismsa_test_expectSr("ismsa_test_sr_part-done-part-failing", "notOk", "The requirement has been reviewed, but a verification or a part is failing or has failed policy checks: Security requirement test: Security review asks for changes").
ismsa_test_expectSr("ismsa_test_sr_part-done-part-open", "verificationInProgress", "The requirement has been reviewed, but a verification or a part is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_part-done-work-open", "implementationInProgress", "The requirement has been reviewed, and the implementation work is under way").

% A requirement must not be a part of itself. The three fixtures "part-cycle"
% are parts of each other in a cycle: A is a part of B, B of C, and C of A.
% Each of them fails the policy check. No other fixture has the check, because
% the check "unexpected policy check" below covers every fixture with parts.
ismsa_test_expectSr("ismsa_test_sr_part-cycle-a", "notOk", "The requirement has failed policy checks").
ismsa_test_expectSr("ismsa_test_sr_part-cycle-b", "notOk", "The requirement has failed policy checks").
ismsa_test_expectSr("ismsa_test_sr_part-cycle-c", "notOk", "The requirement has failed policy checks").

% The requirement review is optional. The fixtures above have the field
% "Requirement review" overridden with "Four roles". The fixtures below cover
% the field: no value, the override "Not in use", a value from the card above,
% and a nearer value that wins.
ismsa_test_expectSr("ismsa_test_sr_reviews-off", "notStarted", "The requirement is needed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-verified", "ok", "The requirement has been verified").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-record-ignored", "notStarted", "The requirement is needed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_reviews-on-parent", "notStarted", "The requirement is needed, but no review role has answered yet").
ismsa_test_expectSr("ismsa_test_sr_reviews-on-inherited", "notStarted", "The requirement is needed, but no review role has answered yet").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-own-value", "notStarted", "The requirement is needed, but nothing implements or verifies it yet, or the only work on it is not applicable").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-nearest", "notStarted", "The requirement is needed, but nothing implements or verifies it yet, or the only work on it is not applicable").

% Each stage that does not come from the reviews has its own explanation when
% the reviews are not in use.
ismsa_test_expectSr("ismsa_test_sr_reviews-off-verification-failing", "notOk", "A verification or a part of the requirement is failing or has failed policy checks: Test that failed").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-implementation-open", "implementationInProgress", "The implementation work is under way").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-verification-pending", "verificationInProgress", "A verification or a part of the requirement is not ready yet").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-implementation-done", "toBeVerified", "The implementation work is done, but nothing verifies the requirement yet").
ismsa_test_expectSr("ismsa_test_sr_reviews-off-verification-not-applicable", "notStarted", "The requirement is needed, but everything that verifies it is not applicable").

% The latest closed review decides: a later passed review supersedes a failed review.
ismsa_test_expectSr("ismsa_test_sr_review-superseded", "ok", "The requirement has been verified").

% ismsa_test_expectSrReviews(Identifier, "on" or "off"): whether the reviews by
% role are in use for the fixture, as the field "Requirement review" shows it. A fixture that is not listed here has them on.
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-verified", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-record-ignored", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-own-value", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-nearest", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-verification-failing", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_review-superseded", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-implementation-open", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-verification-pending", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-implementation-done", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_reviews-off-verification-not-applicable", "off").
ismsa_test_expectSrReviews("ismsa_test_sr_part-done-work-done", "off").

% An overridden stage keeps its value and has no calculated explanation.
% ismsa_test_expectSrOverride(Identifier, Stage)
ismsa_test_expectSrOverride("ismsa_test_sr_override-without-explanation", "ok").
ismsa_test_expectSrOverride("ismsa_test_sr_override-agrees", "contentReady").
ismsa_test_expectSrOverride("ismsa_test_sr_override-disagrees", "ok").

% ismsa_test_expectSrPolicy(Identifier, PolicyTitle): the fixture has this failing
% policy check. Fixtures in ismsa_test_expectSr have no failing policy checks,
% unless they are listed here.
ismsa_test_expectSrPolicy("ismsa_test_sr_out-of-scope-no-justification", "Justification missing").
ismsa_test_expectSrPolicy("ismsa_test_sr_override-without-explanation", "Stage explanation not given for overridden stage").
ismsa_test_expectSrPolicy("ismsa_test_sr_review-record-missing", "Reviewer missing").
ismsa_test_expectSrPolicy("ismsa_test_sr_review-record-missing", "Review date missing").
ismsa_test_expectSrPolicy("ismsa_test_sr_review-comment-missing", "Review comment missing").
ismsa_test_expectSrPolicy("ismsa_test_sr_part-cycle-a", "Requirement is a part of itself").
ismsa_test_expectSrPolicy("ismsa_test_sr_part-cycle-b", "Requirement is a part of itself").
ismsa_test_expectSrPolicy("ismsa_test_sr_part-cycle-c", "Requirement is a part of itself").

% The policy check of a cycle names the part of the requirement that is in the
% cycle, and no other requirement.
% ismsa_test_expectSrCyclePart(Identifier, Identifier of the named part)
ismsa_test_expectSrCyclePart("ismsa_test_sr_part-cycle-a", "ismsa_test_sr_part-cycle-c").
ismsa_test_expectSrCyclePart("ismsa_test_sr_part-cycle-b", "ismsa_test_sr_part-cycle-a").
ismsa_test_expectSrCyclePart("ismsa_test_sr_part-cycle-c", "ismsa_test_sr_part-cycle-b").

ismsa_test_srCycleMessage(Id, Message) :-
    ismsa_test_srFixture(Id, Card),
    base_policyCheckFailure(Card, _, "Requirement is a part of itself", Message).

ismsa_test_failure(Id, @concatenate("the cycle check does not name the part ", PartId)) :-
    ismsa_test_expectSrCyclePart(Id, PartId),
    ismsa_test_srFixture(PartId, Part),
    field(Part, "title", Title),
    not ismsa_test_srCycleMessage(Id, @concatenate("The requirement is a part of itself through its part \"", Title, "\". Remove one of the links \"is part of requirement\" between these requirements.")).

ismsa_test_failure(Id, "the cycle check names more than one part") :-
    ismsa_test_expectSrCyclePart(Id, _),
    #count { Message : ismsa_test_srCycleMessage(Id, Message) } != 1.

% ismsa_test_expectSrNotification(Identifier, Title): the fixture has this
% notification. A fixture that is not listed here has none.
ismsa_test_expectSrNotification("ismsa_test_sr_override-disagrees", "The stage has been overridden").


% The stage drives the assessment. This pins the mapping itself, and the check
% below pins that the field follows it, overridden or not.
% ismsa_test_expectStageAssessment(Stage, Assessment)
ismsa_test_expectStageAssessment("notStarted", "notStarted").
ismsa_test_expectStageAssessment("reviewInProgress", "inProgress").
ismsa_test_expectStageAssessment("contentReady", "inProgress").
ismsa_test_expectStageAssessment("implementationInProgress", "inProgress").
ismsa_test_expectStageAssessment("toBeVerified", "inProgress").
ismsa_test_expectStageAssessment("verificationInProgress", "inProgress").
ismsa_test_expectStageAssessment("ok", "ok").
ismsa_test_expectStageAssessment("notOk", "notOk").
ismsa_test_expectStageAssessment("notApplicable", "notApplicable").

ismsa_test_failure(Stage, @concatenate("the stage does not give the assessment ", Assessment)) :-
    ismsa_test_expectStageAssessment(Stage, Assessment),
    not ismsa_securityRequirementStageAssessment(Stage, Assessment).

ismsa_test_failure(Stage, @concatenate("unexpected stage assessment: ", Assessment)) :-
    ismsa_securityRequirementStageAssessment(Stage, Assessment),
    not ismsa_test_expectStageAssessment(Stage, Assessment).


ismsa_test_srFixture(Id, Card) :-
    ismsa_securityRequirement(Card),
    field(Card, "base/fieldTypes/identifier", Id).

ismsa_test_srExpected(Id) :- ismsa_test_expectSr(Id, _, _).
ismsa_test_srExpected(Id) :- ismsa_test_expectSrOverride(Id, _).

ismsa_test_failure(Id, "missing") :-
    ismsa_test_srExpected(Id),
    not ismsa_test_srFixture(Id, _).

ismsa_test_failure(Id, "identifier is not unique") :-
    ismsa_test_srExpected(Id),
    #count { Card : ismsa_test_srFixture(Id, Card) } > 1.

ismsa_test_failure(Id, @concatenate("stage is not ", Expected)) :-
    ismsa_test_expectSr(Id, Expected, _),
    ismsa_test_srFixture(Id, Card),
    not field(Card, "ismsa/fieldTypes/securityRequirementStage", Expected).

ismsa_test_failure(Id, @concatenate("explanation is not: ", Expected)) :-
    ismsa_test_expectSr(Id, _, Expected),
    ismsa_test_srFixture(Id, Card),
    not field(Card, "base/fieldTypes/assessmentExplanation", Expected).

ismsa_test_failure(Id, "more than one calculated stage") :-
    ismsa_test_srFixture(Id, Card),
    #count { Stage : ismsa_securityRequirementStage(Card, Stage, _) } > 1.

% The steps of the stage are mutually exclusive and cover every requirement:
% each requirement gets exactly one stage case and exactly one stage with one
% explanation. This holds for every requirement of the project, not only for
% the fixtures of this file.
ismsa_test_failure(Card, @concatenate("the number of stage cases is not 1: ", Count)) :-
    ismsa_securityRequirement(Card),
    Count = #count { Case : ismsa_securityRequirementStageCase(Card, Case) },
    Count != 1.

ismsa_test_failure(Card, @concatenate("the number of calculated stages is not 1: ", Count)) :-
    ismsa_securityRequirement(Card),
    Count = #count { Stage, Explanation : ismsa_securityRequirementStage(Card, Stage, Explanation) },
    Count != 1.

% Each stage case has a text with and without the reviews, except the three
% cases of the reviews, which occur only with them.
ismsa_test_failure(Case, @concatenate("the stage case has no text for the reviews ", Reviews)) :-
    ismsa_securityRequirementStageCase(_, Case),
    Reviews = ("on"; "off"),
    not ismsa_securityRequirementStageText(Case, Reviews, _, _),
    not ismsa_test_reviewOnlyCase(Case, Reviews).

ismsa_test_reviewOnlyCase(("changesNeeded"; "notReviewed"; "partlyReviewed"), "off").

% The assessment follows the stage for every fixture, overridden or not.
ismsa_test_failure(Id, "the assessment does not follow the stage") :-
    ismsa_test_srFixture(Id, Card),
    field(Card, "ismsa/fieldTypes/securityRequirementStage", Stage),
    ismsa_securityRequirementStageAssessment(Stage, Assessment),
    not field(Card, "base/fieldTypes/assessment", Assessment).

ismsa_test_failure(Id, @concatenate("overridden stage is not ", Expected)) :-
    ismsa_test_expectSrOverride(Id, Expected),
    ismsa_test_srFixture(Id, Card),
    not field(Card, "ismsa/fieldTypes/securityRequirementStage", Expected).

ismsa_test_failure(Id, "overridden stage has a calculated explanation") :-
    ismsa_test_expectSrOverride(Id, _),
    ismsa_test_srFixture(Id, Card),
    fieldCalculated(Card, "base/fieldTypes/assessmentExplanation", _).

ismsa_test_failure(Id, @concatenate("policy check missing: ", Title)) :-
    ismsa_test_expectSrPolicy(Id, Title),
    ismsa_test_srFixture(Id, Card),
    not base_policyCheckFailure(Card, _, Title, _).

ismsa_test_failure(Id, @concatenate("unexpected policy check: ", Title)) :-
    ismsa_test_srExpected(Id),
    ismsa_test_srFixture(Id, Card),
    base_policyCheckFailure(Card, _, Title, _),
    not ismsa_test_expectSrPolicy(Id, Title).

ismsa_test_failure(Id, @concatenate("notification missing: ", Title)) :-
    ismsa_test_expectSrNotification(Id, Title),
    ismsa_test_srFixture(Id, Card),
    not notification(Card, _, Title, _).

ismsa_test_failure(Id, @concatenate("unexpected notification: ", Title)) :-
    ismsa_test_srExpected(Id),
    ismsa_test_srFixture(Id, Card),
    notification(Card, _, Title, _),
    not ismsa_test_expectSrNotification(Id, Title).

%
% The field "Requirement review"
%

ismsa_test_failure(Id, "the requirement review is in use, but the fixture expects it off") :-
    ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    ismsa_securityRequirementReviewsOn(Card).

ismsa_test_failure(Id, "the requirement review is not in use, but the fixture expects it on") :-
    ismsa_test_srExpected(Id),
    not ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    not ismsa_securityRequirementReviewsOn(Card).

% The field always has a value on a requirement, calculated or overridden.
ismsa_test_failure(Id, "the field Requirement review is not notInUse") :-
    ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    not field(Card, "ismsa/fieldTypes/requirementReview", "notInUse").

ismsa_test_failure(Id, "the field Requirement review is not fourRoles") :-
    ismsa_test_srExpected(Id),
    not ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    not field(Card, "ismsa/fieldTypes/requirementReview", "fourRoles").

% ismsa_test_expectSrReviewCalculated(Identifier, Value): the fixture has no
% override, and the rules calculate this value from the cards above it.
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-verified", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-on-inherited", "fourRoles").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-nearest", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-verification-failing", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-implementation-open", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-verification-pending", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-implementation-done", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_reviews-off-verification-not-applicable", "notInUse").
ismsa_test_expectSrReviewCalculated("ismsa_test_sr_part-done-work-done", "notInUse").

ismsa_test_failure(Id, @concatenate("the calculated Requirement review is not ", Expected)) :-
    ismsa_test_expectSrReviewCalculated(Id, Expected),
    ismsa_test_srFixture(Id, Card),
    not fieldCalculated(Card, "ismsa/fieldTypes/requirementReview", Expected).

ismsa_test_failure(Id, "the fixture has an override of Requirement review") :-
    ismsa_test_expectSrReviewCalculated(Id, _),
    ismsa_test_srFixture(Id, Card),
    fieldOverride(Card, "ismsa/fieldTypes/requirementReview", _).

ismsa_test_failure(Id, "more than one calculated Requirement review") :-
    ismsa_test_srFixture(Id, Card),
    #count { Value : fieldCalculated(Card, "ismsa/fieldTypes/requirementReview", Value) } != 1.

% "Reopen reviews" is denied exactly when the reviews are not in use.
ismsa_test_failure(Id, "Reopen reviews is not denied, but the reviews are not in use") :-
    ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    not transitionDenied(Card, "Reopen reviews", _).

ismsa_test_failure(Id, "Reopen reviews is denied, but the reviews are in use") :-
    ismsa_test_srExpected(Id),
    not ismsa_test_expectSrReviews(Id, "off"),
    ismsa_test_srFixture(Id, Card),
    transitionDenied(Card, "Reopen reviews", _).

% Without the reviews, the stages of the reviews and "content ready" do not occur.
ismsa_test_failure(Stage, "the stage occurs without the requirement review") :-
    ismsa_securityRequirementStageText(_, "off", Stage, _),
    Stage = ("reviewInProgress"; "contentReady").

%
% The review buttons
%

% The button "Approve" shows for the roles that wait for an answer, and its
% program records nothing for any other role.
% ismsa_test_expectSrWaiting(Identifier, Number of waiting roles)
ismsa_test_expectSrWaiting("ismsa_test_sr_not-reviewed", 4).
ismsa_test_expectSrWaiting("ismsa_test_sr_partly-reviewed", 3).
ismsa_test_expectSrWaiting("ismsa_test_sr_changes-needed", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_not-verified", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_out-of-scope", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-on-parent", 4).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-on-inherited", 4).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-off", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-off-record-ignored", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-off-own-value", 0).
ismsa_test_expectSrWaiting("ismsa_test_sr_reviews-off-nearest", 0).

ismsa_test_failure(Id, @concatenate("the number of waiting review roles is not ", Expected)) :-
    ismsa_test_expectSrWaiting(Id, Expected),
    ismsa_test_srFixture(Id, Card),
    #count { Field : ismsa_securityRequirementReviewWaiting(Card, Field) } != Expected.

ismsa_test_failure("ismsa_test_sr_partly-reviewed", "the architecture review waits, but it has an answer") :-
    ismsa_test_srFixture("ismsa_test_sr_partly-reviewed", Card),
    ismsa_securityRequirementReviewWaiting(Card, "ismsa/fieldTypes/architectureReview").

% A card in a template cannot be changed, so no role of it waits.
ismsa_test_failure(Card, "a review role of a template card waits") :-
    ismsa_securityRequirementReviewWaiting(Card, _),
    not projectCard(Card).

%
% The transition "Reopen reviews"
%

% "Reopen reviews" sets the four results to "Not reviewed", and it clears the
% four reviewers and the four dates. It does not change the comments.
ismsa_test_reopenFixture(Card) :-
    ismsa_test_srFixture("ismsa_test_sr_changes-needed", Card).

ismsa_test_failure("Reopen reviews", @concatenate("the result is not set to open: ", Field)) :-
    ismsa_test_reopenFixture(Card),
    ismsa_securityRequirementReview(_, _, Field, _, _, _),
    not onTransitionSetField(Card, "Reopen reviews", Card, Field, "open").

ismsa_test_failure("Reopen reviews", @concatenate("the reviewer is not cleared: ", Field)) :-
    ismsa_test_reopenFixture(Card),
    ismsa_securityRequirementReview(_, _, _, Field, _, _),
    not onTransitionSetField(Card, "Reopen reviews", Card, Field, null).

ismsa_test_failure("Reopen reviews", @concatenate("the date is not cleared: ", Field)) :-
    ismsa_test_reopenFixture(Card),
    ismsa_securityRequirementReview(_, _, _, _, Field, _),
    not onTransitionSetField(Card, "Reopen reviews", Card, Field, null).

ismsa_test_failure("Reopen reviews", @concatenate("the comment is changed: ", Field)) :-
    ismsa_test_reopenFixture(Card),
    ismsa_securityRequirementReview(_, _, _, _, _, Field),
    onTransitionSetField(Card, "Reopen reviews", Card, Field, _).

ismsa_test_failure("Reopen reviews", "the transition sets more or fewer than 12 fields") :-
    ismsa_test_reopenFixture(Card),
    #count { Field, Value : onTransitionSetField(Card, "Reopen reviews", _, Field, Value) } != 12.

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
