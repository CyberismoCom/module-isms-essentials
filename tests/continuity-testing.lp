% Run with: cyberismo calc run tests/continuity-testing.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The continuity tests of the assets (ismsa/calculations/continuityTesting, E20-D48). The test
% adds the cards below as facts. They are not in the project. Each case fails when its condition
% is removed from the rules. The recent test has the date of today, so the test does not expire.

ismsa_ctCard(ismsa_tstcthome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_ctCard(ismsa_tstctact, "ismsa/cardTypes/internalControl", "ismsa_control_continuity-and-recovery").
ismsa_ctCard(ismsa_tstctother, "ismsa/cardTypes/internalControl", "ismsa_control_operate-security-monitoring").
ismsa_ctCard(ismsa_tstcthome2, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_ctCard(ismsa_tstctact2, "ismsa/cardTypes/internalControl", "ismsa_control_continuity-and-recovery").
ismsa_ctCard(ismsa_tstcttested, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctold, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctfailed, "ismsa/cardTypes/asset", "").
ismsa_ctCard(ismsa_tstctsupplier, "ismsa/cardTypes/assetSupplier", "").
ismsa_ctCard(ismsa_tstcthigh, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctlow, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctinactive, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctinactivehigh, "ismsa/cardTypes/assetInformationSystem", "").
ismsa_ctCard(ismsa_tstctrecent, "base/cardTypes/review", "ismsb_review_business-continuity-test").
ismsa_ctCard(ismsa_tstctstale, "base/cardTypes/review", "ismsa_review_recovery-test").
ismsa_ctCard(ismsa_tstctfail, "base/cardTypes/review", "ismsa_review_recovery-test").
ismsa_ctCard(ismsa_tstctwrong, "base/cardTypes/review", "ismsa_review_supplier-security").

projectCard(Card) :- ismsa_ctCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_ctCard(Card, CardType, _).
field(Card, "title", Card) :- ismsa_ctCard(Card, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_ctCard(Card, _, Identifier), Identifier != "".
parent(Card, ismsa_tstcthome) :-
    ismsa_ctCard(Card, _, _),
    Card != ismsa_tstcthome, Card != ismsa_tstcthome2, Card != ismsa_tstctact2.
parent(ismsa_tstctact2, ismsa_tstcthome2).

field(ismsa_tstcttested, "ismsa/fieldTypes/assetContinuityTesting", "weTest").
field(ismsa_tstctold, "ismsa/fieldTypes/assetContinuityTesting", "weTest").
field(ismsa_tstctfailed, "ismsa/fieldTypes/assetContinuityTesting", "weTest").
field(ismsa_tstctsupplier, "ismsa/fieldTypes/assetContinuityTesting", "supplierTests").
field(ismsa_tstctsupplier, "ismsa/fieldTypes/assetCriticalityForOperations", "high").
field(ismsa_tstcthigh, "ismsa/fieldTypes/assetCriticalityForOperations", "high").
field(ismsa_tstctlow, "ismsa/fieldTypes/assetCriticalityForOperations", "low").

% An asset that is not in use needs no test and no decision

field(ismsa_tstctinactive, "workflowState", "Inactive").
field(ismsa_tstctinactive, "ismsa/fieldTypes/assetContinuityTesting", "weTest").
field(ismsa_tstctinactivehigh, "workflowState", "Inactive").
field(ismsa_tstctinactivehigh, "ismsa/fieldTypes/assetCriticalityForOperations", "high").

field(ismsa_tstctrecent, "workflowState", "Passed").
field(ismsa_tstctrecent, "base/fieldTypes/lastReviewed", @today).
field(ismsa_tstctstale, "workflowState", "Passed").
field(ismsa_tstctstale, "base/fieldTypes/lastReviewed", "2020-01-01").
field(ismsa_tstctfail, "workflowState", "Failed").
field(ismsa_tstctfail, "base/fieldTypes/lastReviewed", @today).
field(ismsa_tstctwrong, "workflowState", "Passed").
field(ismsa_tstctwrong, "base/fieldTypes/lastReviewed", @today).

% A recent passed business continuity test covers the tested asset. The old asset has only a
% passed test from 2020. The failed asset has a failed test of today and a passed review that is
% not a continuity test.

link(ismsa_tstctrecent, ismsa_tstcttested, "ismsa/linkTypes/tests").
link(ismsa_tstctstale, ismsa_tstctold, "ismsa/linkTypes/tests").
link(ismsa_tstctfail, ismsa_tstctfailed, "ismsa/linkTypes/tests").
link(ismsa_tstctwrong, ismsa_tstctfailed, "ismsa/linkTypes/tests").

ismsa_ctExpectUntested(ismsa_tstctold).
ismsa_ctExpectUntested(ismsa_tstctfailed).

result(("FAIL the asset has no failed check", Asset)) :-
    ismsa_ctExpectUntested(Asset),
    not policyCheckFailure(Asset, "ISMS", "No continuity test", _).

result(("FAIL unexpected check", Asset)) :-
    policyCheckFailure(Asset, "ISMS", "No continuity test", _),
    not ismsa_ctExpectUntested(Asset).

% The continuity activity of the programme fails a check for each untested asset. Another
% activity, and the continuity activity of another programme, do not.

result(("FAIL the activity does not name the asset", Asset)) :-
    ismsa_ctExpectUntested(Asset),
    not policyCheckFailure(ismsa_tstctact, "ISMS", "Assets without a continuity test",
        @concatenate("No passed continuity test in the last 365 days: ", Asset)).

result("FAIL the activity names the tested asset") :-
    policyCheckFailure(ismsa_tstctact, "ISMS", "Assets without a continuity test",
        @concatenate("No passed continuity test in the last 365 days: ", ismsa_tstcttested)).

result("FAIL the activity names the inactive asset") :-
    policyCheckFailure(ismsa_tstctact, "ISMS", "Assets without a continuity test",
        @concatenate("No passed continuity test in the last 365 days: ", ismsa_tstctinactive)).

result("FAIL another activity fails") :-
    policyCheckFailure(ismsa_tstctother, "ISMS", "Assets without a continuity test", _).

result("FAIL the continuity activity of another programme fails") :-
    policyCheckFailure(ismsa_tstctact2, "ISMS", "Assets without a continuity test", _).

result("FAIL the continuity activity does not need attention") :-
    not ismsa_activityOwnFailure(ismsa_tstctact).

% A high-criticality asset without the field gets a notification. An asset with the field, or
% with a low criticality, does not.

result("FAIL no notification on the high asset without the field") :-
    not notification(ismsa_tstcthigh, "ISMS", "Decide the continuity testing", _).

result(("FAIL unexpected notification", Asset)) :-
    notification(Asset, "ISMS", "Decide the continuity testing", _),
    ismsa_ctCard(Asset, _, _),
    Asset != ismsa_tstcthigh.
