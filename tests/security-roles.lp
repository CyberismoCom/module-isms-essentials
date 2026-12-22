% Run with: cyberismo calc run tests/security-roles.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The list "Security roles" (E20-D62, ismsa_homeRoleList in ismsa/calculations/centralControls and
% ismsa_roleToMove in ismsa/calculations/homeStructure), and the button for a new review when a
% review has expired (ismsa_activityReviewExpired in ismsa/calculations/activityStatus). The test
% adds the cards below as facts. They are not in the project.
%
% - Programme "old" has the review of the role assignments with the roles under it, from before the
%   list. The library adds only the list.
% - Programme "half" has the list, a role under the current review, a role under an earlier review,
%   a role under Foundation, a role in the list, and a role in a card of another kind.
% - Programme "some" has the list and one role of the template that is not the security lead. The
%   library adds nothing.
% - Programme "new" has only the start page and the list. The library adds the roles.
% - Programme "kept" has the list with only one role of the template, which is not the security lead.
%   The library does not add the roles again. It also has a role on the start page and a role in the
%   old list of processes.

ismsa_tsrHome(ismsa_tsrold; ismsa_tsrhalf; ismsa_tsrsome; ismsa_tsrnew; ismsa_tsrkept).

ismsa_tsrCard(Home, "ismsa/cardTypes/moduleHome", "ismsa_home", "") :- ismsa_tsrHome(Home).
ismsa_tsrCard((Home, "activities"), "ismsa/cardTypes/register", "ismsa_register_central-controls", Home) :- ismsa_tsrHome(Home).

ismsa_tsrCard((ismsa_tsrold, "review"), "base/cardTypes/review", "ismsa_review_central-role-assignments", ismsa_tsrold).
ismsa_tsrCard((ismsa_tsrold, "lead"), "ismsa/cardTypes/securityRole", "ismsa_role_compliance", (ismsa_tsrold, "review")).

ismsa_tsrCard((ismsa_tsrhalf, "foundation"), "ismsa/cardTypes/areaPage", "ismsa_area_foundation", ismsa_tsrhalf).
ismsa_tsrCard((ismsa_tsrhalf, "list"), "ismsa/cardTypes/register", "ismsa_register_security-roles", ismsa_tsrhalf).
ismsa_tsrCard((ismsa_tsrhalf, "review"), "base/cardTypes/review", "ismsa_review_central-role-assignments", ismsa_tsrhalf).
ismsa_tsrCard((ismsa_tsrhalf, "earlier"), "base/cardTypes/review", "ismsa_review_central-role-assignments", ismsa_tsrhalf).
ismsa_tsrCard((ismsa_tsrhalf, "project"), "ismsa/cardTypes/register", "", ismsa_tsrhalf).
ismsa_tsrCard((ismsa_tsrhalf, "role-review"), "ismsa/cardTypes/securityRole", "ismsa_role_security-lead", (ismsa_tsrhalf, "review")).
ismsa_tsrCard((ismsa_tsrhalf, "role-earlier"), "ismsa/cardTypes/securityRole", "ismsa_role_security-lead", (ismsa_tsrhalf, "earlier")).
ismsa_tsrCard((ismsa_tsrhalf, "role-foundation"), "ismsa/cardTypes/securityRole", "ismsa_role_ai-responsible", (ismsa_tsrhalf, "foundation")).
ismsa_tsrCard((ismsa_tsrhalf, "role-list"), "ismsa/cardTypes/securityRole", "", (ismsa_tsrhalf, "list")).
ismsa_tsrCard((ismsa_tsrhalf, "role-project"), "ismsa/cardTypes/securityRole", "", (ismsa_tsrhalf, "project")).
ismsa_supersededReview(ismsa_tsractivity, (ismsa_tsrhalf, "earlier")).

ismsa_tsrCard((ismsa_tsrsome, "list"), "ismsa/cardTypes/register", "ismsa_register_security-roles", ismsa_tsrsome).
ismsa_tsrCard((ismsa_tsrsome, "role"), "ismsa/cardTypes/securityRole", "ismsa_role_compliance", (ismsa_tsrsome, "list")).

ismsa_tsrCard((ismsa_tsrnew, "list"), "ismsa/cardTypes/register", "ismsa_register_security-roles", ismsa_tsrnew).

ismsa_tsrCard((ismsa_tsrkept, "list"), "ismsa/cardTypes/register", "ismsa_register_security-roles", ismsa_tsrkept).
ismsa_tsrCard((ismsa_tsrkept, "role-list"), "ismsa/cardTypes/securityRole", "ismsa_role_compliance", (ismsa_tsrkept, "list")).
ismsa_tsrCard((ismsa_tsrkept, "role-home"), "ismsa/cardTypes/securityRole", "", ismsa_tsrkept).
ismsa_tsrCard((ismsa_tsrkept, "processes"), "ismsa/cardTypes/register", "ismsa_register_processes", ismsa_tsrkept).
ismsa_tsrCard((ismsa_tsrkept, "role-processes"), "ismsa/cardTypes/securityRole", "", (ismsa_tsrkept, "processes")).

projectCard(Card) :- ismsa_tsrCard(Card, _, _, _).
card(Card) :- ismsa_tsrCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_tsrCard(Card, CardType, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_tsrCard(Card, _, Identifier, _), Identifier != "".
parent(Card, Parent) :- ismsa_tsrCard(Card, _, _, Parent), Parent != "".

% The parts that the library adds

ismsa_tsrPart(Home, Template) :-
    ismsa_tsrHome(Home),
    ismsa_libraryPartToAdd(Home, "the security response and compliance basics library", Template, _),
    Template = ("ismsa/templates/securityRoleList"; "ismsa/templates/centralSecurityRoles").

ismsa_tsrExpectPart(ismsa_tsrold, "ismsa/templates/securityRoleList").
ismsa_tsrExpectPart(ismsa_tsrnew, "ismsa/templates/centralSecurityRoles").

result(("FAIL part is not added", Home, Template)) :-
    ismsa_tsrExpectPart(Home, Template), not ismsa_tsrPart(Home, Template).
result(("FAIL part is added", Home, Template)) :-
    ismsa_tsrPart(Home, Template), not ismsa_tsrExpectPart(Home, Template).

% Each role of the template counts, so that a removed role does not come back with the button

ismsa_tsrTemplateRole(Identifier) :-
    templateCard(Card),
    field(Card, "cardType", "ismsa/cardTypes/securityRole"),
    ancestor(Card, "ismsa/templates/centralSecurityRoles"),
    field(Card, "base/fieldTypes/identifier", Identifier).

result(("FAIL number of roles in the template", N)) :-
    N = #count { Identifier : ismsa_tsrTemplateRole(Identifier) },
    N != 5.

result(("FAIL role of the template is not in the facts", Identifier)) :-
    ismsa_tsrTemplateRole(Identifier),
    Identifier != "ismsa_role_security-lead",
    not ismsa_libraryPartIdentifier("ismsa/templates/centralSecurityRoles", Identifier).

% The roles that move

ismsa_tsrExpectMove((ismsa_tsrhalf, ("role-review"; "role-foundation"))).
ismsa_tsrExpectMove((ismsa_tsrkept, ("role-home"; "role-processes"))).

result(("FAIL role does not move", (Home, Role))) :-
    ismsa_tsrExpectMove((Home, Role)), not ismsa_roleToMove(Home, (Home, Role), (Home, "list")).
result(("FAIL role is not moved by the buttons", (Home, Role))) :-
    ismsa_tsrExpectMove((Home, Role)), not ismsa_listToMove(Home, (Home, Role), (Home, "list")).
result(("FAIL role moves", Role)) :-
    ismsa_tsrHome(Home), ismsa_roleToMove(Home, Role, _), not ismsa_tsrExpectMove(Role).

% An activity creates its role itself only without the list and without the review

result(("FAIL role target", Home)) :- ismsa_tsrHome(Home), ismsa_roleTarget(Home, _).

% The areas of the two lists

result(("FAIL area of a list", Identifier)) :-
    (Identifier, Area) = (("ismsa_register_security-roles", "foundation"); ("ismsa_register_security-targets", "evaluation")),
    not ismsa_listArea(Identifier, Area).
result(("FAIL list has two areas", Identifier)) :-
    ismsa_listArea(Identifier, Area1), ismsa_listArea(Identifier, Area2), Area1 < Area2.

%
% Expired reviews
%
% The test adds activities with reviews as facts. The activity "notneeded" is not needed. The review
% of "failed" has failed, so its next action is to fix what it found. The new review of "drafted" is a
% draft with an old review date. The review of "checks" is valid, and it fails a policy check. The
% review of "expired" also fails one, but its next action is a new review. The review of
% "failedchecks" has failed and is not old, and it also fails a policy check.
%

% ismsa_tsrReview(Activity, Review, State, LastReviewed)

ismsa_tsrReview("expired", 1, "Passed", "2020-01-01").
ismsa_tsrReview("draft", 1, "Passed", "2020-01-01").
ismsa_tsrReview("draft", 2, "Draft", "").
ismsa_tsrReview("valid", 1, "Passed", "2020-01-01").
ismsa_tsrReview("valid", 2, "Passed", "2999-01-01").
ismsa_tsrReview("notneeded", 1, "Passed", "2020-01-01").
ismsa_tsrReview("drafted", 1, "Passed", "2020-01-01").
ismsa_tsrReview("drafted", 2, "Draft", "2020-01-01").
ismsa_tsrReview("failed", 1, "Failed", "2020-01-01").
ismsa_tsrReview("checks", 1, "Passed", "2999-01-01").

ismsa_tsrReview("failedchecks", 1, "Failed", "2999-01-01").

policyCheckFailure(("review", ("expired"; "checks"; "failedchecks"), 1), "Test", "Test check", "The test check fails").

% Without these fields, each review fails a policy check of base

field(("review", Activity, N), "base/fieldTypes/owner", "reviewer@example.com") :- ismsa_tsrReview(Activity, N, _, _).
field(("review", Activity, N), "base/fieldTypes/informationClassification", "internal") :- ismsa_tsrReview(Activity, N, _, _).

ismsa_activity(Activity) :- ismsa_tsrReview(Activity, _, _, _).
field(Activity, "workflowState", "Needed") :- ismsa_tsrReview(Activity, _, _, _), Activity != "notneeded".
field("notneeded", "workflowState", "Not needed").
ismsa_internalControlCountedEvidence(Activity, ("review", Activity, N)) :- ismsa_tsrReview(Activity, N, _, _).
projectCard(("review", Activity, N)) :- ismsa_tsrReview(Activity, N, _, _).
field(("review", Activity, N), "cardType", "base/cardTypes/review") :- ismsa_tsrReview(Activity, N, _, _).
field(("review", Activity, N), "base/fieldTypes/identifier", "ismsa_test_review") :- ismsa_tsrReview(Activity, N, _, _).
field(("review", Activity, N), "base/fieldTypes/reviewPeriod", 365) :- ismsa_tsrReview(Activity, N, _, _).
field(("review", Activity, N), "workflowState", State) :- ismsa_tsrReview(Activity, N, State, _).
field(("review", Activity, N), "base/fieldTypes/lastReviewed", Date) :- ismsa_tsrReview(Activity, N, _, Date), Date != "".

result(("FAIL expired review", "expired")) :-
    not ismsa_activityReviewExpired("expired", "ismsa_test_review").
result(("FAIL review is not expired", Activity)) :-
    Activity = ("draft"; "drafted"; "valid"; "notneeded"; "checks"; "failedchecks"), ismsa_activityReviewExpired(Activity, "ismsa_test_review").

% The next action for each review. A review has at most one.

ismsa_tsrNextAction("expired", 1, "The review has expired. Create a new review.").
ismsa_tsrNextAction(("draft"; "drafted"), 2, "Do the review, and then mark it as passed or failed.").
ismsa_tsrNextAction(("failed"; "failedchecks"), 1, "Fix what the review found, and then create a new review.").
ismsa_tsrNextAction("checks", 1, "Open the review and fix its policy check failures.").

result(("FAIL next action is missing", Activity, N)) :-
    ismsa_tsrNextAction(Activity, N, Text),
    not ismsa_evidenceNextAction(("review", Activity, N), Text).
result(("FAIL next action", Activity, N, Text)) :-
    ismsa_tsrReview(Activity, N, _, _),
    ismsa_evidenceNextAction(("review", Activity, N), Text),
    not ismsa_tsrNextAction(Activity, N, Text).
