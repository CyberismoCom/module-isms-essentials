% Run with: cyberismo calc run tests/home-attention.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa/calculations/homeAttention. The fixtures are the test homes in
% cardRoot, under "Test content" (see tests/home-libraries.lp). The card keys of the fixtures
% do not change.

% Risks over the acceptable level "low": two open risks with the level "moderate"
ismsa_expectRisk(ismsa_l866q2o1, ismsa_w7znzrm5, "moderate", "low").
ismsa_expectRisk(ismsa_g04dsanv, ismsa_jse9dl12, "moderate", "low").
ismsa_expectRiskCount(2).

% Open incidents: Test home L6 has one incident in the state Open
ismsa_expectIncident(ismsa_ny30dov7, ismsa_2yufm5bp).
ismsa_expectIncidentCount(1).

% A policy check that fails on a risk is counted for its home
ismsa_expectFailure(ismsa_g04dsanv, ismsa_jse9dl12, "Controls must be identified unless risk level is acceptable").

result(("FAIL risk", H, R)) :-
    ismsa_expectRisk(H, R, L, A),
    not ismsa_homeRiskOverAcceptable(H, R, L, A).
result(("FAIL riskCount", N)) :-
    ismsa_expectRiskCount(E),
    N = #count { H, R : ismsa_homeRiskOverAcceptable(H, R, _, _) },
    N != E.

result(("FAIL incident", H, I)) :-
    ismsa_expectIncident(H, I),
    not ismsa_homeOpenIncident(H, I).
result(("FAIL incidentCount", N)) :-
    ismsa_expectIncidentCount(E),
    N = #count { H, I : ismsa_homeOpenIncident(H, I) },
    N != E.

result(("FAIL failure", H, C, T)) :-
    ismsa_expectFailure(H, C, T),
    not ismsa_homePolicyFailure(H, C, _, T, _).

% A review is due only for an activity in the state "Needed". The business continuity activity
% of the fixture is not needed and has a recovery test from 2020, so this check does not depend
% on the date.
result(("FAIL review due for an activity that is not needed", Review, Control)) :-
    ismsa_homeReviewDue(_, Review, Control, _, _),
    not field(Control, "workflowState", "Needed").

% A review is due only when the policy check "All linked reviews have expired" fails for its
% activity. In home L1, "Review access rights" has a valid review and an older review, linked by
% hand, that has expired. So the activity has no due review. The check compares two rules, so
% it does not depend on the date.
result(("FAIL review due, but the policy check passes", Review, Control)) :-
    ismsa_homeReviewDue(_, Review, Control, _, _),
    not base_policyCheckFailure(Control, _, "All linked reviews have expired", _).

% A review is due only when more days than its review period have passed. The fixtures do
% not test a due review, because the result depends on the date of the test run.
result(("FAIL reviewDue", R)) :-
    ismsa_homeReviewDue(_, R, _, Days, Period),
    Days <= Period.

% An activity needs attention only when its assessment is "notOk"
result(("FAIL activity", C)) :-
    ismsa_homeActivityAttention(_, C),
    not field(C, "base/fieldTypes/assessment", "notOk").

% A closed risk is never over the acceptable level
result(("FAIL closedRisk", R)) :-
    ismsa_homeRiskOverAcceptable(_, R, _, _),
    field(R, "workflowStateCategory", "closed").
