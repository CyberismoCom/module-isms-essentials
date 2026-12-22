% Run with: cyberismo calc run tests/own-controls.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The list in which the button of a risk creates a control (ismsa/calculations/riskLists), and the
% part of the asset and risk management library that adds it. The test adds the cards below as
% facts. They are not in the project.
%
% Programme "new" has the Risks list with a list under it, and the list Own controls. Programme
% "old" has only the Risks list. Programme "two" has two lists with the identifier.

ismsa_tocHome(ismsa_tocnew; ismsa_tocold; ismsa_toctwo).

ismsa_tocCard(Home, "ismsa/cardTypes/moduleHome", "ismsa_home", "") :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "activities"), "ismsa/cardTypes/register", "ismsa_register_central-controls", Home) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "risks"), "ismsa/cardTypes/riskRegister", "ismsa_register_risks", Home) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "sublist"), "ismsa/cardTypes/register", "", (Home, "risks")) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "asset"), "ismsa/cardTypes/asset", "", Home) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "project"), "ismsa/cardTypes/register", "", Home) :- ismsa_tocHome(Home).

ismsa_tocCard((ismsa_tocnew, "own"), "ismsa/cardTypes/register", "ismsa_register_own-controls", ismsa_tocnew).
ismsa_tocCard((ismsa_toctwo, "own1"), "ismsa/cardTypes/register", "ismsa_register_own-controls", ismsa_toctwo).
ismsa_tocCard((ismsa_toctwo, "own2"), "ismsa/cardTypes/register", "ismsa_register_own-controls", ismsa_toctwo).

% The risks: directly in the Risks list, in a list under it, under an asset, and in a card that is
% not the Risks list, for example a security project

ismsa_tocCard((Home, "risk"), "ismsa/cardTypes/risk", "", (Home, "risks")) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "risk-sub"), "ismsa/cardTypes/risk", "", (Home, "sublist")) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "risk-asset"), "ismsa/cardTypes/risk", "", (Home, "asset")) :- ismsa_tocHome(Home).
ismsa_tocCard((Home, "risk-project"), "ismsa/cardTypes/risk", "", (Home, "project")) :- ismsa_tocHome(Home).

% A programme under the Risks list of the programme "new". It has the list Own controls, and no Risks
% list of its own. Its risk is under a Risks list, but of another programme, so it has no list for
% its controls.

ismsa_tocCard(ismsa_tocinner, "ismsa/cardTypes/moduleHome", "ismsa_home", (ismsa_tocnew, "risks")).
ismsa_tocCard((ismsa_tocinner, "own"), "ismsa/cardTypes/register", "ismsa_register_own-controls", ismsa_tocinner).
ismsa_tocCard((ismsa_tocinner, "risk"), "ismsa/cardTypes/risk", "", ismsa_tocinner).

projectCard(Card) :- ismsa_tocCard(Card, _, _, _).
card(Card) :- ismsa_tocCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_tocCard(Card, CardType, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_tocCard(Card, _, Identifier, _), Identifier != "".
parent(Card, Parent) :- ismsa_tocCard(Card, _, _, Parent), Parent != "".

ismsa_tocExpected((ismsa_tocnew, ("risk"; "risk-sub")), (ismsa_tocnew, "own")).
ismsa_tocExpected((ismsa_toctwo, ("risk"; "risk-sub")), (ismsa_toctwo, "own1")).

result(("FAIL risk has no list for its controls", Risk, List)) :-
    ismsa_tocExpected(Risk, List),
    not ismsa_ownControlList(Risk, List).

result(("FAIL unexpected list for the controls", Risk, List)) :-
    ismsa_tocCard(Risk, _, _, _),
    ismsa_ownControlList(Risk, List),
    not ismsa_tocExpected(Risk, List).

% The library adds the list to a programme that does not have it, on the start page. The list belongs
% under the area card Risk management, after the Risks list.

result("FAIL the list is not added") :-
    not ismsa_libraryPartToAdd(ismsa_tocold, "the asset and risk management library", "ismsa/templates/ownControlList", ismsa_tocold).

result(("FAIL the list is added again", Home)) :-
    Home = (ismsa_tocnew; ismsa_toctwo),
    ismsa_libraryPartToAdd(Home, _, "ismsa/templates/ownControlList", _).

% A programme of the old template, without the list "Activities", does not get the list Own controls.
% Test home L3 (ismsa_6c54egay) is such a programme.

result("FAIL test home L3 is not found") :-
    not base_projectCardType(ismsa_6c54egay, "ismsa/cardTypes/moduleHome").

result("FAIL the list is offered in a programme of the old template") :-
    ismsa_libraryOfferedInHome("ismsa/templates/ownControlList", ismsa_6c54egay).

result("FAIL the area of the list") :-
    not ismsa_listArea("ismsa_register_own-controls", "risks").

result("FAIL the place of the list") :-
    not ismsa_tocPlace.
ismsa_tocPlace :-
    ismsa_homeRegisterOrder("ismsa_register_risks", Risks),
    ismsa_homeRegisterOrder("ismsa_register_own-controls", Own),
    Risks < Own.

% The template has the identifier of the library part

result("FAIL the template of the list has another identifier") :-
    not field(ismsa_w3nc8ltq, "base/fieldTypes/identifier", "ismsa_register_own-controls").
