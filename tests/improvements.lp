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

% Until it moves, the activity is in the list of Foundation. Its area card is still Evaluation and
% improvement (ismsa_cy7zzbjt), the card of its step, so its evidence goes there.

result(("FAIL activity of a step has the area card of the list that holds it", Card)) :-
    ismsa_activityAreaCard(ismsa_aecgj8l7, Card),
    Card != ismsa_cy7zzbjt.

result("FAIL activity has no area card") :-
    not ismsa_activityAreaCard(ismsa_aecgj8l7, ismsa_cy7zzbjt).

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

% An Improvements list without an improvement with a kind is not evidence yet (E20 I3). Test home
% L1 (ismsa_g04dsanv) has an empty list (ismsa_q5cd8im0), and its activity (ismsa_xrig5uxw) has no
% other evidence. The activity is "Not started", as without the list. The status block shows the
% list with its next action, and the list is not missing, so the activity offers no button for a
% second list.

result("FAIL an empty list is evidence of the activity") :-
    link(ismsa_q5cd8im0, ismsa_xrig5uxw, "ismsa/linkTypes/evidences").

result(("FAIL activity with an empty list", Assessment)) :-
    field(ismsa_xrig5uxw, "base/fieldTypes/assessment", Assessment),
    Assessment != "notStarted".

result("FAIL status block does not show the empty list") :-
    not ismsa_activityEvidence(ismsa_xrig5uxw, ismsa_q5cd8im0, "open", _).

result("FAIL empty list is missing evidence") :-
    ismsa_activityMissingEvidence(ismsa_xrig5uxw, "ismsa_register_improvements", _).

result("FAIL empty list is earlier evidence") :-
    ismsa_activityEarlierEvidence(ismsa_xrig5uxw, ismsa_q5cd8im0).

% The pending evidence of an activity is a list of its own programme. Other programmes of the test
% content have the activity and no improvement with a kind, so without the home scope their
% activities would show the empty list of L1 too.

result(("FAIL empty list of another programme", Control)) :-
    ismsa_activityPendingEvidence(Control, ismsa_q5cd8im0),
    Control != ismsa_xrig5uxw.

result("FAIL a list with an improvement without a kind has a record") :-
    not ismsa_improvementListWithoutRecord(ismsa_tstblanklist).

result("FAIL a list with recorded improvements is without a record") :-
    ismsa_improvementListWithoutRecord(ismsa_anydtrd3).

result("FAIL a list with recorded improvements is pending evidence") :-
    ismsa_activityPendingEvidence(_, ismsa_anydtrd3).

% A check that reads "not" holds when its fixture is missing. These fixtures must exist.

ismsa_expectFixture(Card) :- ismsa_expectNotOverdue(Card).
ismsa_expectFixture(ismsa_9tkdylid).
ismsa_expectFixture(ismsa_q5cd8im0).
ismsa_expectFixture(ismsa_xrig5uxw).

result(("FAIL fixture missing", Card)) :-
    ismsa_expectFixture(Card),
    not base_projectCardType(Card, _).

%
% The card types of the rules
%
% The cards below are not in the project. The test adds them, so that each card type condition
% of ismsa/calculations/improvement has a case that fails when the condition is removed.
%
% - ismsa_tstnotlist has the identifier of the list, but it is not a list.
% - ismsa_tsttask is a card under the empty list (ismsa_c4q26606), but it is not an improvement. The
%   list stays "open".
% - ismsa_tstnotimprovement has the fields of a nonconformity after its due date, without an
%   effectiveness review, but it is not an improvement.
% - ismsa_tstblanklist is a list "Improvements" with one improvement without a kind
%   (ismsa_tstblank), as after one click on "Record an improvement". The list stays "open".
%

projectCard(ismsa_tstnotlist; ismsa_tsttask; ismsa_tstnotimprovement; ismsa_tstblanklist; ismsa_tstblank).
field(ismsa_tstnotlist, "cardType", "base/cardTypes/page").
field(ismsa_tstnotlist, "base/fieldTypes/identifier", "ismsa_register_improvements").
field(ismsa_tsttask, "cardType", "base/cardTypes/task").
parent(ismsa_tsttask, ismsa_c4q26606).
field(ismsa_tstnotimprovement, "cardType", "base/cardTypes/page").
field(ismsa_tstnotimprovement, "ismsa/fieldTypes/improvementKind", "nonconformity").
field(ismsa_tstnotimprovement, "base/fieldTypes/dueDate", "2020-01-31").

result("FAIL a card that is not a list is a list Improvements") :-
    ismsa_improvementList(ismsa_tstnotlist).

result("FAIL a task is an item of the list Improvements") :-
    ismsa_improvementListItem(ismsa_c4q26606, ismsa_tsttask).

result("FAIL a card that is not an improvement is an overdue nonconformity") :-
    ismsa_overdueNonconformity(ismsa_tstnotimprovement).

result("FAIL a card that is not an improvement cannot close") :-
    transitionDenied(ismsa_tstnotimprovement, "Close", _).

field(ismsa_tstblanklist, "cardType", "ismsa/cardTypes/register").
field(ismsa_tstblanklist, "base/fieldTypes/identifier", "ismsa_register_improvements").
field(ismsa_tstblank, "cardType", "ismsa/cardTypes/improvement").
parent(ismsa_tstblank, ismsa_tstblanklist).

result("FAIL an improvement without a kind makes the list OK") :-
    not field(ismsa_tstblanklist, "base/fieldTypes/assessment", "open").

result("FAIL an improvement without a kind has no policy check failure") :-
    not policyCheckFailure(ismsa_tstblank, "Improvement", _, _, "ismsa/fieldTypes/improvementKind").

result(("FAIL an improvement with a kind has the policy check failure of the kind", Card)) :-
    policyCheckFailure(Card, "Improvement", _, _, "ismsa/fieldTypes/improvementKind"),
    ismsa_expectFixture(Card).

% An improvement counts only with a kind and its own title (E20-D34). ismsa_tstkindlist is a list
% "Improvements" with one improvement that has a kind and the title of the template
% (ismsa_tstkindonly), as after one click and one field. The list stays "open", and the improvement
% shows the notification that tells why. The improvements of the fixtures have their own titles.

projectCard(ismsa_tstkindlist; ismsa_tstkindonly).
field(ismsa_tstkindlist, "cardType", "ismsa/cardTypes/register").
field(ismsa_tstkindlist, "base/fieldTypes/identifier", "ismsa_register_improvements").
field(ismsa_tstkindonly, "cardType", "ismsa/cardTypes/improvement").
field(ismsa_tstkindonly, "title", "Untitled improvement").
field(ismsa_tstkindonly, "ismsa/fieldTypes/improvementKind", "improvementIdea").
parent(ismsa_tstkindonly, ismsa_tstkindlist).

result("FAIL an improvement with the default title is recorded") :-
    ismsa_recordedImprovement(ismsa_tstkindlist, ismsa_tstkindonly).

result("FAIL an improvement with the default title makes the list OK") :-
    not field(ismsa_tstkindlist, "base/fieldTypes/assessment", "open").

result("FAIL an improvement with the default title has no notification") :-
    not notification(ismsa_tstkindonly, "Improvement", "The improvement has no title", _).

result(("FAIL an improvement with its own title has the notification of the title", Card)) :-
    notification(Card, "Improvement", "The improvement has no title", _),
    ismsa_expectFixture(Card).

result(("FAIL an improvement with a kind and its own title is not recorded", Card)) :-
    Card = (ismsa_yv0b2ykc; ismsa_dx06rqdb),
    not ismsa_recordedImprovement(ismsa_anydtrd3, Card).

% A list has only one assessment. The list "Improvements with an untitled overdue nonconformity"
% (ismsa_4hrlbmwz, under "Improvement tests") has only a nonconformity after its due date that
% still has the default title. The overdue nonconformity wins: the list is "notOk", not "open".

result(("FAIL list has more than one assessment", List)) :-
    ismsa_improvementList(List),
    #count { A : field(List, "base/fieldTypes/assessment", A) } > 1.

result(("FAIL untitled overdue nonconformity does not make the list notOk", ismsa_4hrlbmwz)) :-
    not field(ismsa_4hrlbmwz, "base/fieldTypes/assessment", "notOk").

% An improvement needs a kind and its own title to count. The list "Improvements with a titled
% improvement without a kind" (ismsa_c3kuxoez, under "Improvement tests") has only an improvement with its
% own title and no kind (ismsa_e2m0tmgj). The list is not recorded, and it is "open".

result(("FAIL fixture: the improvement has a kind", ismsa_e2m0tmgj)) :-
    field(ismsa_e2m0tmgj, "ismsa/fieldTypes/improvementKind", _).

result(("FAIL an improvement without a kind is recorded", ismsa_e2m0tmgj)) :-
    ismsa_recordedImprovement(ismsa_c3kuxoez, ismsa_e2m0tmgj).

result(("FAIL a list with an improvement without a kind is not open", ismsa_c3kuxoez)) :-
    not field(ismsa_c3kuxoez, "base/fieldTypes/assessment", "open").
