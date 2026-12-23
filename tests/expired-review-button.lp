% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/expired-review-button.lp activityStatus:ismsa_tebactivity)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The buttons of the status block of an activity (ismsa/reports/activityStatus). A planned review
% that has expired has its button in the main group "create". A review that is still valid has its
% button in the group "replace". The test adds the activity and its reviews as facts. They are not in
% the project. tests/security-roles.lp covers the rules for an expired review.

ismsa_tebReview("expired", "2020-01-01").
ismsa_tebReview("valid", "2999-01-01").

ismsa_activity(ismsa_tebactivity).
projectCard(ismsa_tebactivity).
field(ismsa_tebactivity, "workflowState", "Needed").
ismsa_internalControlCountedEvidence(ismsa_tebactivity, (ismsa_tebreview, Name)) :- ismsa_tebReview(Name, _).
projectCard((ismsa_tebreview, Name)) :- ismsa_tebReview(Name, _).
field((ismsa_tebreview, Name), "cardType", "base/cardTypes/review") :- ismsa_tebReview(Name, _).
field((ismsa_tebreview, Name), "base/fieldTypes/identifier", Name) :- ismsa_tebReview(Name, _).
field((ismsa_tebreview, Name), "base/fieldTypes/reviewPeriod", 365) :- ismsa_tebReview(Name, _).
field((ismsa_tebreview, Name), "base/fieldTypes/lastReviewed", Date) :- ismsa_tebReview(Name, Date).
field((ismsa_tebreview, Name), "workflowState", "Passed") :- ismsa_tebReview(Name, _).
ismsa_activityCreate(ismsa_tebactivity, Name, "base/templates/review", "Create a review", ismsa_tebactivity) :- ismsa_tebReview(Name, _).

ismsa_tebExpected("create", "expired").
ismsa_tebExpected("replace", "valid").

result(("FAIL button is missing", Group, Name)) :-
    ismsa_tebExpected(Group, Name),
    not ismsa_testQueryChildResult("activityStatus", ismsa_tebactivity, (Group, Name), Group).

result(("FAIL button is in the wrong group", Group, Name)) :-
    ismsa_testQueryChildResult("activityStatus", ismsa_tebactivity, (Group, Name), Group),
    ismsa_tebReview(Name, _),
    not ismsa_tebExpected(Group, Name).
