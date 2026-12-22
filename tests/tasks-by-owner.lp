% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/tasks-by-owner.lp tasksByOwner:ismsa_ttolist)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The report ismsa/reports/tasksByOwner in a governance programme shows the open tasks and targets of
% the whole programme, also the ones that are not under the card of the report. The test also checks
% the progress of a list, which counts the recurring tasks (ismsa_task in
% ismsa/calculations/taskProgress). tests/incident-checklist.lp covers the report outside a
% programme. The test adds the cards below as facts. They are not in the project.

ismsa_ttoCard(ismsa_ttohome, "ismsa/cardTypes/moduleHome", "Active", "").
ismsa_ttoCard(ismsa_ttolist, "ismsa/cardTypes/register", "", ismsa_ttohome).
ismsa_ttoCard((ismsa_ttotask, "list"), "base/cardTypes/task", "Open", ismsa_ttolist).
ismsa_ttoCard(ismsa_ttoincident, "ismsa/cardTypes/incident", "Open", ismsa_ttohome).
ismsa_ttoCard((ismsa_ttotask, "incident"), "base/cardTypes/task", "Open", ismsa_ttoincident).
ismsa_ttoCard((ismsa_ttotask, "recurring"), "base/cardTypes/monthlyTask", "Open", ismsa_ttoincident).
ismsa_ttoCard((ismsa_ttotask, "target"), "ismsa/cardTypes/securityTarget", "Executing", ismsa_ttohome).
ismsa_ttoCard((ismsa_ttotask, "closed"), "base/cardTypes/task", "Closed as done", ismsa_ttoincident).

% A task in another programme

ismsa_ttoCard(ismsa_ttoother, "ismsa/cardTypes/moduleHome", "Active", "").
ismsa_ttoCard((ismsa_ttotask, "other"), "base/cardTypes/task", "Open", ismsa_ttoother).

% A list with one closed one-time task and one open recurring task

ismsa_ttoCard(ismsa_ttoprogress, "ismsa/cardTypes/register", "", ismsa_ttohome).
ismsa_ttoCard(ismsa_ttodone, "base/cardTypes/task", "Closed as done", ismsa_ttoprogress).
ismsa_ttoCard((ismsa_ttotask, "progress"), "base/cardTypes/monthlyTask", "Open", ismsa_ttoprogress).
field(ismsa_ttoprogress, "ismsa/fieldTypes/progress", "task-progress").

% Both programmes show the dashboard. A programme that is still in the set-up hides its cards.

ismsa_homeDashboardView(ismsa_ttohome; ismsa_ttoother).

projectCard(Card) :- ismsa_ttoCard(Card, _, _, _).
card(Card) :- ismsa_ttoCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_ttoCard(Card, CardType, _, _).
field(Home, "base/fieldTypes/identifier", "ismsa_home") :- ismsa_ttoCard(Home, "ismsa/cardTypes/moduleHome", _, _).
field(Card, "workflowState", State) :- ismsa_ttoCard(Card, _, State, _), State != "".
field(Card, "workflowStateCategory", "closed") :- ismsa_ttoCard(Card, _, "Closed as done", _).
parent(Card, Parent) :- ismsa_ttoCard(Card, _, _, Parent), Parent != "".

ismsa_ttoShown((ismsa_ttotask, ("list"; "incident"; "recurring"; "target"; "progress"))).

result(("FAIL open task or target is not in the table", Card)) :-
    ismsa_ttoShown(Card),
    not ismsa_testQueryResult("tasksByOwner", Card).

result(("FAIL card is in the table", Card)) :-
    ismsa_testQueryResult("tasksByOwner", Card),
    not ismsa_ttoShown(Card).

result("FAIL the progress does not count the recurring task") :-
    not field(ismsa_ttoprogress, "base/fieldTypes/progress", 50).
