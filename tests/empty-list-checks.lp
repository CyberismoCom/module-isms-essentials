% Run with: cyberismo calc run tests/empty-list-checks.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% A check of an empty list (ismsa_emptyListCheck in ismsa/calculations/libraryControlChecks) is
% not a failure of the activity itself (ismsa_activityOwnFailure). tests/home-attention.lp covers
% the empty Risks list. This test covers the empty AI tools list.
%
% "Manage the AI tools in use" of Test home L10 (ismsa_77psvt0s) is needed and has no evidence.
% The test hides the two AI assets of L10 (ismsa_7a31edij and ismsa_evenhfs3), so that the AI
% tools list is empty for the rules.

hiddenInTreeView(ismsa_7a31edij).
hiddenInTreeView(ismsa_evenhfs3).

result("FAIL fixture: the check of the empty AI tools list does not fail") :-
    not base_policyCheckFailure(ismsa_77psvt0s, _, "No AI tools have been recorded", _).

result(("FAIL fixture: another check fails", Title)) :-
    base_policyCheckFailure(ismsa_77psvt0s, _, Title, _),
    Title != "No AI tools have been recorded".

result("FAIL the check of an empty list is a failure of the activity itself") :-
    ismsa_activityOwnFailure(ismsa_77psvt0s).

result("FAIL the activity with an empty list needs attention") :-
    ismsa_homeActivityAttention(_, ismsa_77psvt0s).

% When all planned evidence of the activity is there and its list is still empty, the activity
% needs attention, and the chip of the check agrees. "Manage the assets of the organisation" of
% Test home N1 (ismsa_lfrehnrd) has its planned evidence, and the Assets list of N1 is empty.

result("FAIL fixture: N1 asset activity misses planned evidence") :-
    ismsa_internalControlMissingEvidence(ismsa_lfrehnrd).

result("FAIL fixture: the check of the empty Assets list of N1 does not fail") :-
    not base_policyCheckFailure(ismsa_lfrehnrd, _, "No assets have been identified", _).

result(("FAIL empty list chip differs from the assessment", Chip)) :-
    ismsa_activityFailureAssessment(ismsa_lfrehnrd, "No assets have been identified", _, Chip),
    not field(ismsa_lfrehnrd, "base/fieldTypes/assessment", Chip).

result("FAIL empty list check of N1 has no Needs attention chip") :-
    not ismsa_activityFailureAssessment(ismsa_lfrehnrd, "No assets have been identified", _, "notOk").
