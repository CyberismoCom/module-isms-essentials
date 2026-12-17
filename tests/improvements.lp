% Run with: cyberismo calc run tests/improvements.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa/calculations/improvement. The list "Improvements" and the activity
% "Handle nonconformities and improvements" also use the facts of ismsa/calculations/homeStructure,
% ismsa/calculations/homeSteps, and ismsa/calculations/homeLibraries (E20-D20). The card keys of
% the fixtures do not change.
%
% The fixtures are under "Test content":
%
% - "Test home I1: improvements" (ismsa_9tkdylid) is a programme from the template with area
%   cards. Its list "Improvements" is on the home card, as after the button of a library, and the
%   activity is in the list "Activities" of Foundation. The list has a nonconformity that is open
%   after its due date (I1-A), and a nonconformity with a due date in the future (I1-B).
% - "Improvement tests" has two lists outside a programme. The first has a closed nonconformity
%   after its due date, an observation after its due date, and a nonconformity without a due
%   date. The second is empty.

% The library button and the button "Move the cards" put the list under Evaluation and
% improvement, and the activity in the list "Activities" of that area.

result(("FAIL list not moved to its area card", ismsa_anydtrd3)) :-
    not ismsa_listToMove(ismsa_9tkdylid, ismsa_anydtrd3, ismsa_cy7zzbjt).

result(("FAIL activity not moved to its area", ismsa_aecgj8l7)) :-
    not ismsa_activityToMove(ismsa_9tkdylid, ismsa_aecgj8l7, ismsa_ox2jx3b3).

% A programme that has the earlier parts of the library gets the new activity from the button of
% the library. Test home L4 has the information security management activities of 2026-11.

ismsa_expectPartToAdd(ismsa_l866q2o1, "ismsa/templates/improvementActivity").

result(("FAIL part not offered", Home, Template)) :-
    ismsa_expectPartToAdd(Home, Template),
    not ismsa_libraryPartToAdd(Home, "the information security management basics library", Template, _).

result(("FAIL part offered again", Template)) :-
    ismsa_libraryPartToAdd(ismsa_9tkdylid, _, Template, _),
    ismsa_expectPartToAdd(_, Template).

% Only a nonconformity that is not closed and has a due date in the past is overdue

ismsa_expectOverdue(ismsa_yv0b2ykc).
ismsa_expectNotOverdue(ismsa_dx06rqdb).
ismsa_expectNotOverdue(ismsa_szq2x0th).
ismsa_expectNotOverdue(ismsa_dopb9aqe).
ismsa_expectNotOverdue(ismsa_t9xg5rlh).

result(("FAIL not overdue", Card)) :-
    ismsa_expectOverdue(Card),
    not ismsa_overdueNonconformity(Card).

result(("FAIL no policy check failure", Card)) :-
    ismsa_expectOverdue(Card),
    not policyCheckFailure(Card, "Improvement", "Nonconformity open after its due date", _, "base/fieldTypes/dueDate").

result(("FAIL overdue", Card)) :-
    ismsa_expectNotOverdue(Card),
    ismsa_overdueNonconformity(Card).

% A nonconformity is closed only after its effectiveness review. An observation closes at any time.

result(("FAIL close allowed without an effectiveness review", ismsa_t9xg5rlh)) :-
    not transitionDenied(ismsa_t9xg5rlh, "Close", _).

ismsa_expectCloseAllowed(ismsa_szq2x0th).
ismsa_expectCloseAllowed(ismsa_dopb9aqe).

result(("FAIL close denied", Card)) :-
    ismsa_expectCloseAllowed(Card),
    transitionDenied(Card, "Close", _).

% The assessment of each list, and the next action that the activity shows

ismsa_expectListAssessment(ismsa_anydtrd3, "notOk").
ismsa_expectListAssessment(ismsa_x63t0ukk, "ok").
ismsa_expectListAssessment(ismsa_c4q26606, "open").

result(("FAIL list assessment", List, Expected)) :-
    ismsa_expectListAssessment(List, Expected),
    not field(List, "base/fieldTypes/assessment", Expected).

result(("FAIL list has more than one assessment", List)) :-
    ismsa_expectListAssessment(List, _),
    #count { A : field(List, "base/fieldTypes/assessment", A) } != 1.

result(("FAIL list has no explanation", List)) :-
    ismsa_expectListAssessment(List, _),
    not field(List, "base/fieldTypes/assessmentExplanation", _).

result(("FAIL no next action", List)) :-
    ismsa_expectListAssessment(List, Assessment),
    Assessment != "ok",
    not ismsa_evidenceNextAction(List, _).

result(("FAIL next action for a list that is OK")) :-
    ismsa_evidenceNextAction(ismsa_x63t0ukk, _).

% The list is the planned evidence of the activity. The overdue nonconformity makes the activity
% "Not OK".

result(("FAIL list is not evidence of the activity")) :-
    not link(ismsa_anydtrd3, ismsa_aecgj8l7, "ismsa/linkTypes/evidences").

result(("FAIL activity assessment", Assessment)) :-
    field(ismsa_aecgj8l7, "base/fieldTypes/assessment", Assessment),
    Assessment != "notOk".

% A check that reads "not" holds when its fixture is missing. These fixtures must exist.

ismsa_expectFixture(Card) :- ismsa_expectNotOverdue(Card).
ismsa_expectFixture(ismsa_9tkdylid).

result(("FAIL fixture missing", Card)) :-
    ismsa_expectFixture(Card),
    not base_projectCardType(Card, _).
