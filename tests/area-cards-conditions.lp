% Run with: cyberismo calc run tests/area-cards-conditions.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% Conditions of the rules of the area cards (ismsa/calculations/homeSteps and
% ismsa/calculations/activityStatus) that the fixtures of the project do not reach. The test adds
% the cards below as facts. They are not in the project. Each case fails when its condition is
% removed from the rules.

ismsa_cdCard(ismsa_tstnolisthome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_cdCard(ismsa_tstnolistact, "ismsa/cardTypes/internalControl", "ismsa_control_assign-central-security-roles").
ismsa_cdCard(ismsa_0tstoldlist, "ismsa/cardTypes/register", "ismsa_register_central-controls").
ismsa_cdCard(ismsa_tstpagehome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_cdCard(ismsa_tstpagecentral, "ismsa/cardTypes/register", "ismsa_register_central-controls").
ismsa_cdCard(ismsa_tstpage, "ismsa/cardTypes/areaPage", "ismsa_area_central").
ismsa_cdCard(ismsa_tstpagelist, "ismsa/cardTypes/register", "ismsa_register_area-activities").

projectCard(Card) :- ismsa_cdCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_cdCard(Card, CardType, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_cdCard(Card, _, Identifier).

% A new home with an activity of a step, and without the list "Activities": the button that adds
% the area cards needs that list, so the home does not get the button.

parent(ismsa_tstnolistact, ismsa_tstnolisthome).

result("FAIL home without the list Activities needs the area cards") :-
    ismsa_homeNeedsAreaCards(ismsa_tstnolisthome).

result("FAIL test fixture: the home has no activity of a step") :-
    not ismsa_homeStepControl(ismsa_tstnolisthome, _, _, _).

% Test home N1 (ismsa_nq41qqwn) has area cards, and Foundation has its own list "Activities"
% (ismsa_nkxc5j33). The test adds a second list with the identifier of the old list "Activities"
% on the home card, with a card key that comes first. Foundation keeps its own list.

parent(ismsa_0tstoldlist, ismsa_nq41qqwn).

result(("FAIL Foundation has another list", List)) :-
    ismsa_homeAreaActivityList(ismsa_nq41qqwn, "foundation", List),
    List != ismsa_nkxc5j33.

result("FAIL test fixture: Foundation of N1 has no list") :-
    not ismsa_homeAreaActivityList(ismsa_nq41qqwn, "foundation", ismsa_nkxc5j33).

% The tree hides the list "Activities" of an area card at the top of a programme. A list under an
% area page of a development version, deeper in the programme, is not hidden for this reason.

parent(ismsa_tstpagecentral, ismsa_tstpagehome).
parent(ismsa_tstpage, ismsa_tstpagecentral).
parent(ismsa_tstpagelist, ismsa_tstpage).

result("FAIL list under an area page is hidden as the list of an area card") :-
    ismsa_hiddenButCounted(ismsa_tstpagelist).

result("FAIL test fixture: the list is not the list of the area page") :-
    not ismsa_areaActivityList(ismsa_tstpage, ismsa_tstpagelist).
