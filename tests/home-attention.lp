% Run with: cyberismo calc run tests/home-attention.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa/calculations/homeAttention. The fixtures are the test homes in
% cardRoot, under "Test content" (see tests/home-libraries.lp). The card keys of the fixtures
% do not change.

% Risks over the acceptable level "low": two open risks with the level "moderate", and one with
% the level "high" in home C1 (tests/area-cards-content.lp)
ismsa_expectRisk(ismsa_l866q2o1, ismsa_w7znzrm5, "moderate", "low").
ismsa_expectRisk(ismsa_g04dsanv, ismsa_jse9dl12, "moderate", "low").
ismsa_expectRisk(ismsa_yt892ym6, ismsa_9cox1qby, "high", "low").
ismsa_expectRiskCount(3).
% An open risk without a risk level is not over the acceptable level, but it is counted as not
% assessed (2026-12-21). "L4 risk, open" has no initial and no residual risk. A risk with a level
% is not counted.
ismsa_expectUnassessedRisk(ismsa_l866q2o1, ismsa_1ddaiuov).
ismsa_expectUnassessedRiskCount(1).

% Open incidents: Test home S5 has one incident in the state Open. The open incident of Test
% home L6 is not counted: the tree hides the lists of L6 until its set-up is done, and the
% counts leave out the cards that the tree hides (ismsa_countedCard), as the failure count does.
ismsa_expectIncident(ismsa_cqt2nqt9, ismsa_sadxg2fg).
% Test home I1 (tests/improvements.lp) has an open incident too.
ismsa_expectIncident(ismsa_9tkdylid, ismsa_58k57ll6).
% Incident T1 of tests/incident-times.lp is open in the same home.
ismsa_expectIncident(ismsa_9tkdylid, ismsa_g2wg4xwu).
ismsa_expectIncidentCount(3).

% A risk that is closed, or that the tree hides, is not counted. Home L1 has a closed risk with
% the level "moderate", and the test hides another one.
hiddenInTreeView(ismsa_bslw2ae1).
ismsa_expectNoRisk(ismsa_84bjwait).
ismsa_expectNoRisk(ismsa_bslw2ae1).

% A closed incident is not counted. Test home S5 has one.
ismsa_expectNoIncident(ismsa_nxldwnsz).

% A policy check that fails on a risk is counted for its home
ismsa_expectFailure(ismsa_g04dsanv, ismsa_jse9dl12, "Controls must be identified unless risk level is acceptable").

% A policy check that fails on an activity that the tree hides for the area pages is counted
ismsa_expectFailure(ismsa_cqt2nqt9, ismsa_m72tyk05, "Owner is a required field").

% Activities that need attention: their assessment is "notOk"
ismsa_expectAttention(ismsa_cqt2nqt9, ismsa_m72tyk05).
ismsa_expectAttention(ismsa_l866q2o1, ismsa_u7wh9pho).
% In N1 (tests/home-area-cards.lp), "Manage the assets of the organisation" has a failed review
% that no later review replaces, so it is not OK.
ismsa_expectAttention(ismsa_nq41qqwn, ismsa_lfrehnrd).
% In I1 (tests/improvements.lp), "Handle nonconformities and improvements" has a nonconformity
% that is open after its due date.
ismsa_expectAttention(ismsa_9tkdylid, ismsa_aecgj8l7).

% An activity whose own policy check fails needs attention, also while its evidence is missing
% (E20-D30). In L1, "Manage information security risks" (ismsa_t9byp5bg) misses evidence, and
% its checks "Some risks have not been analysed" and "Some risks have no treatment plan" fail. The
% other activities of this kind in the fixtures fail other checks of their lists or "Owner is a
% required field".
ismsa_expectAttention(ismsa_l866q2o1, ismsa_t9byp5bg).
ismsa_expectAttentionCount(17).

result(("FAIL own failure without its explanation", ismsa_t9byp5bg)) :-
    not field(ismsa_t9byp5bg, "base/fieldTypes/assessmentExplanation", "The activity has failed policy checks").

result(("FAIL fixture: activity L1 does not miss evidence", ismsa_t9byp5bg)) :-
    not ismsa_activityMissingEvidence(ismsa_t9byp5bg, _, _).

% A check of an empty list is not a failure of the activity itself (ismsa_emptyListCheck). In N1,
% "Manage information security risks" (ismsa_8xhe1nv1) has no evidence, and its only failed check
% is "No risks have been identified". So it is "Not started", and it does not need attention.

result(("FAIL activity with only an empty list needs attention", ismsa_8xhe1nv1)) :-
    ismsa_homeActivityAttention(_, ismsa_8xhe1nv1).

result(("FAIL activity with only an empty list is not Not started", ismsa_8xhe1nv1)) :-
    not field(ismsa_8xhe1nv1, "base/fieldTypes/assessment", "notStarted").

result(("FAIL fixture: activity N1 does not fail the check of an empty list", ismsa_8xhe1nv1)) :-
    not base_policyCheckFailure(ismsa_8xhe1nv1, _, "No risks have been identified", _).

result(("FAIL fixture: activity N1 has another failed check", ismsa_8xhe1nv1, Title)) :-
    base_policyCheckFailure(ismsa_8xhe1nv1, _, Title, _),
    Title != "No risks have been identified".

% The status block and the area card show the check of an empty list with the chip "Not started",
% and another check of the activity with the chip "Needs attention" (E20-D34, N4).

result(("FAIL the check of an empty list has no chip Not started", ismsa_8xhe1nv1)) :-
    not ismsa_activityFailureAssessment(ismsa_8xhe1nv1, "No risks have been identified", _, "notStarted").

result(("FAIL the check of an empty list has the chip Needs attention", ismsa_8xhe1nv1)) :-
    ismsa_activityFailureAssessment(ismsa_8xhe1nv1, _, _, "notOk").

result(("FAIL another check has no chip Needs attention", ismsa_t9byp5bg)) :-
    not ismsa_activityFailureAssessment(ismsa_t9byp5bg, "Some risks have not been analysed", _, "notOk").

result(("FAIL a failed check of an activity has no chip, or more than one", C, Title)) :-
    ismsa_activity(C),
    base_policyCheckFailure(C, _, Title, Message),
    #count { A : ismsa_activityFailureAssessment(C, Title, Message, A) } != 1.

% Each activity of a programme with a failed check of its own needs attention, and has exactly one
% assessment.
result(("FAIL activity with a failed check of its own does not need attention", C)) :-
    ismsa_activityOwnFailure(C),
    field(C, "workflowState", "Needed"),
    not ismsa_internalControlAssessment(C, "notOk", _).

result(("FAIL activity with more than one assessment", C)) :-
    ismsa_activityOwnFailure(C),
    #count { A : ismsa_internalControlAssessment(C, A, _) } > 1.

% A due review: the activity "Assign the security roles" of S5 is needed, and its only review is
% from 2020 with a review period of 365 days. The review is due on any date of a test run.
ismsa_expectReviewDue(ismsa_cqt2nqt9, ismsa_l0pvmy8z, ismsa_nm6ax9jg).
ismsa_expectReviewDueCount(2).

result(("FAIL risk", H, R)) :-
    ismsa_expectRisk(H, R, L, A),
    not ismsa_homeRiskOverAcceptable(H, R, L, A).
result(("FAIL riskCount", N)) :-
    ismsa_expectRiskCount(E),
    N = #count { H, R : ismsa_homeRiskOverAcceptable(H, R, _, _) },
    N != E.

result(("FAIL unassessed risk", H, R)) :-
    ismsa_expectUnassessedRisk(H, R),
    not ismsa_homeRiskUnassessed(H, R).
result(("FAIL unassessedRiskCount", N)) :-
    ismsa_expectUnassessedRiskCount(E),
    N = #count { H, R : ismsa_homeRiskUnassessed(H, R) },
    N != E.
result(("FAIL an unassessed risk is over the acceptable level", R)) :-
    ismsa_homeRiskUnassessed(_, R),
    ismsa_homeRiskOverAcceptable(_, R, _, _).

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
% it does not depend on the date. The policy check also reads the reviews in the test content, so
% the check skips an activity that has such a review (see the end of this file).
ismsa_hatTestReview(Control) :-
    link(Review, Control, "ismsa/linkTypes/evidences"),
    ismsa_hiddenTestContent(Review).

result(("FAIL review due, but the policy check passes", Review, Control)) :-
    ismsa_homeReviewDue(_, Review, Control, _, _),
    not ismsa_hatTestReview(Control),
    not base_policyCheckFailure(Control, _, "All linked reviews have expired", _).

% A review is due only when more days than its review period have passed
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

result(("FAIL risk that is closed or hidden", R)) :-
    ismsa_expectNoRisk(R),
    ismsa_homeRiskOverAcceptable(_, R, _, _).

result(("FAIL risk fixture missing", R)) :-
    ismsa_expectNoRisk(R),
    not card(R).

result(("FAIL closed incident", I)) :-
    ismsa_expectNoIncident(I),
    ismsa_homeOpenIncident(_, I).

result(("FAIL incident fixture missing", I)) :-
    ismsa_expectNoIncident(I),
    not card(I).

result(("FAIL attention", H, C)) :-
    ismsa_expectAttention(H, C),
    not ismsa_homeActivityAttention(H, C).

result(("FAIL attentionCount", N)) :-
    ismsa_expectAttentionCount(E),
    N = #count { H, C : ismsa_homeActivityAttention(H, C) },
    N != E.

result(("FAIL review due", H, R, C)) :-
    ismsa_expectReviewDue(H, R, C),
    not ismsa_homeReviewDue(H, R, C, _, _).

result(("FAIL reviewDueCount", N)) :-
    ismsa_expectReviewDueCount(E),
    N = #count { R, C : ismsa_homeReviewDue(_, R, C, _, _) },
    N != E.

% The reviews of "Reviews that are due" count only when they are not in the test content of an
% export. Every fixture is test content in an export, so the test marks two reviews of home L1 as
% hidden test content (ismsa_hiddenTestContent in ismsa/calculations/activityStatus), and links
% them to needed activities of L1:
% - the expired review ismsa_cqkryq33 is the only review of "ismsa_klij0r88", so it is not due
% - the valid review ismsa_l48mr87l and the expired review ismsa_ng7qzwze are the reviews of
%   "ismsa_8ppvaopx". The valid review does not count, so the expired review is due.
ismsa_hiddenTestContent(ismsa_cqkryq33).
ismsa_hiddenTestContent(ismsa_l48mr87l).
link(ismsa_cqkryq33, ismsa_klij0r88, "ismsa/linkTypes/evidences").
link(ismsa_l48mr87l, ismsa_8ppvaopx, "ismsa/linkTypes/evidences").
link(ismsa_ng7qzwze, ismsa_8ppvaopx, "ismsa/linkTypes/evidences").
ismsa_expectReviewDue(ismsa_g04dsanv, ismsa_ng7qzwze, ismsa_8ppvaopx).

result(("FAIL review due in the test content", ismsa_cqkryq33)) :-
    ismsa_homeReviewDue(_, ismsa_cqkryq33, _, _, _).

result(("FAIL review fixture missing", C)) :-
    C = (ismsa_cqkryq33; ismsa_l48mr87l; ismsa_klij0r88),
    not card(C).
