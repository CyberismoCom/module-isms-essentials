% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/incident-checklist.lp tasksByOwner:ismsa_ticlist)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The checklist of the task "Incident communication" (ismsa/calculations/taskControl), the template of
% the incident, and the report ismsa/reports/tasksByOwner, which shows only the open tasks and
% targets. The test adds the cards below as facts. They are not in the project.

ismsa_ticCard(ismsa_ticlist, "ismsa/cardTypes/register", "", "").
ismsa_ticCard(ismsa_ticincident, "ismsa/cardTypes/incident", "Open", ismsa_ticlist).

% The tasks of the incident: with an open item, with a missing comment, complete, and without items
% as in an incident made before version 1.17.0. The task "outside" has an open item, and it is not
% under an incident.

ismsa_ticCard((ismsa_tictask, Name), "base/cardTypes/task", "Open", ismsa_ticincident) :-
    Name = ("open"; "comment"; "complete"; "none").
ismsa_ticCard((ismsa_tictask, "outside"), "base/cardTypes/task", "Open", ismsa_ticlist).

ismsa_ticItem("open", 1, "ok"). ismsa_ticItem("open", 2, "open").
ismsa_ticItem("comment", 1, "ok"). ismsa_ticItem("comment", 2, "notApplicable").
ismsa_ticItem("complete", 1, "ok"). ismsa_ticItem("complete", 2, "notApplicable").
ismsa_ticItem("outside", 1, "open").

% A card with an open item under the incident that is not a task

ismsa_ticCard((ismsa_tictask, "page"), "base/cardTypes/page", "Draft", ismsa_ticincident).
ismsa_ticItem("page", 1, "open").

ismsa_ticCard((ismsa_ticitem, Name, N), "base/cardTypes/checklistItem", "Active", (ismsa_tictask, Name)) :- ismsa_ticItem(Name, N, _).
field((ismsa_ticitem, Name, N), "base/fieldTypes/checklistResult", Result) :- ismsa_ticItem(Name, N, Result).
field((ismsa_ticitem, "complete", 2), "base/fieldTypes/comment", "No personal data").

% A recurring task and a review with an open item under the incident. The rule does not apply to them:
% a recurring task has no such checklist, and base has its own rule for a review.

ismsa_ticCard((ismsa_tictask, "recurring"), "base/cardTypes/monthlyTask", "Open", ismsa_ticincident).
ismsa_ticItem("recurring", 1, "open").
ismsa_ticCard((ismsa_tictask, "review"), "base/cardTypes/review", "Draft", ismsa_ticincident).
ismsa_ticItem("review", 1, "open").

% Closed tasks and targets, and a target in progress

ismsa_ticCard((ismsa_tictask, "done"), "base/cardTypes/task", "Closed as done", ismsa_ticlist).
ismsa_ticCard((ismsa_tictask, "notapplicable"), "base/cardTypes/task", "Closed as not applicable", ismsa_ticlist).
ismsa_ticCard((ismsa_tictarget, "done"), "ismsa/cardTypes/securityTarget", "Closed as done", ismsa_ticlist).
ismsa_ticCard((ismsa_tictarget, "executing"), "ismsa/cardTypes/securityTarget", "Executing", ismsa_ticlist).

projectCard(Card) :- ismsa_ticCard(Card, _, _, _).
card(Card) :- ismsa_ticCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_ticCard(Card, CardType, _, _).
field(Card, "workflowState", State) :- ismsa_ticCard(Card, _, State, _), State != "".
field(Card, "workflowStateCategory", "closed") :-
    ismsa_ticCard(Card, _, ("Closed as done"; "Closed as not applicable"), _).
parent(Card, Parent) :- ismsa_ticCard(Card, _, _, Parent), Parent != "".

% A task with an incomplete checklist cannot be closed as done

ismsa_ticDenied("open"; "comment").

result(("FAIL transition is not denied", Name, Transition)) :-
    ismsa_ticDenied(Name),
    Transition = ("Done"; "Mark as done"),
    not transitionDenied((ismsa_tictask, Name), Transition, _).

result(("FAIL transition is denied", Name, Transition)) :-
    transitionDenied((ismsa_tictask, Name), Transition, _),
    Transition = ("Done"; "Mark as done"),
    not ismsa_ticDenied(Name).

% The rule applies only to the tasks of an incident that have a checklist

ismsa_ticApplies("open"; "comment"; "complete").

result(("FAIL the rule does not apply to the task", Name)) :-
    ismsa_ticApplies(Name),
    not ismsa_incidentChecklistTask((ismsa_tictask, Name)).

result(("FAIL the rule applies to the card", Name)) :-
    ismsa_incidentChecklistTask((ismsa_tictask, Name)),
    not ismsa_ticApplies(Name).

% The template: three tasks under the incident, and twelve checklist items: six groups to inform, and
% the three reports to the NIS2 authorities and to the CRA authorities, in the order of the deadlines

result(("FAIL tasks of the template", N)) :-
    N = #count { Task : ancestor(Task, ismsa_zlfe4rp7), field(Task, "cardType", "base/cardTypes/task") },
    N != 3.

result(("FAIL checklist items of the template", N)) :-
    N = #count { Item : parent(Item, ismsa_ema3br62), field(Item, "cardType", "base/cardTypes/checklistItem") },
    N != 12.

ismsa_ticReport(1, "CRA: early warning (24 hours)").
ismsa_ticReport(2, "CRA: notification (72 hours)").
ismsa_ticReport(3, "CRA: final report").
ismsa_ticReport(4, "NIS2: early warning (24 hours)").
ismsa_ticReport(5, "NIS2: incident notification (72 hours)").
ismsa_ticReport(6, "NIS2: final report (one month)").

ismsa_ticReportItem(N, Item, Rank) :-
    ismsa_ticReport(N, Title),
    parent(Item, ismsa_ema3br62),
    field(Item, "title", Title),
    field(Item, "base/fieldTypes/checklistResult", "open"),
    field(Item, "rank", Rank).

result(("FAIL report without an open item in the template", Title)) :-
    ismsa_ticReport(N, Title),
    not ismsa_ticReportItem(N, _, _).

result(("FAIL order of the reports in the template", N)) :-
    ismsa_ticReportItem(N, _, Rank),
    ismsa_ticReportItem(N + 1, _, Next),
    Rank >= Next.

% The open tasks and targets

ismsa_ticShown((ismsa_tictask, ("open"; "comment"; "complete"; "none"; "outside"; "recurring"))).
ismsa_ticShown((ismsa_tictarget, "executing")).

result(("FAIL open task or target is not in the table", Card)) :-
    ismsa_ticShown(Card),
    not ismsa_testQueryResult("tasksByOwner", Card).

result(("FAIL closed task or target is in the table", Card)) :-
    ismsa_testQueryResult("tasksByOwner", Card),
    not ismsa_ticShown(Card).
