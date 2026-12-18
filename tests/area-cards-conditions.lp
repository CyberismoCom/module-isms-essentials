% Run with: cyberismo calc run tests/area-cards-conditions.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% Conditions of the rules of the area cards (ismsa/calculations/homeSteps,
% ismsa/calculations/activityStatus, and ismsa/calculations/homeAttention) that the fixtures of
% the project do not reach. The test adds the cards below as facts. They are not in the project.
% Each case fails when its condition is removed from the rules.

ismsa_cdCard(ismsa_tstnolisthome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_cdCard(ismsa_tstnolistact, "ismsa/cardTypes/internalControl", "ismsa_control_assign-central-security-roles").
ismsa_cdCard(ismsa_0tstoldlist, "ismsa/cardTypes/register", "ismsa_register_central-controls").
ismsa_cdCard(ismsa_tstpagehome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_cdCard(ismsa_tstpagecentral, "ismsa/cardTypes/register", "ismsa_register_central-controls").
ismsa_cdCard(ismsa_tstpage, "ismsa/cardTypes/areaPage", "ismsa_area_central").
ismsa_cdCard(ismsa_tstpagelist, "ismsa/cardTypes/register", "ismsa_register_area-activities").
ismsa_cdCard(ismsa_tstnotactivity, "ismsa/cardTypes/register", "ismsa_register_tst").
ismsa_cdCard(ismsa_tstoldhome, "ismsa/cardTypes/moduleHome", "ismsa_tstoldhome").
ismsa_cdCard(ismsa_tstoldrisk, "ismsa/cardTypes/risk", "ismsa_tstoldrisk").

projectCard(Card) :- ismsa_cdCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_cdCard(Card, CardType, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_cdCard(Card, _, Identifier).

% A new home with an activity of a step, and without the list "Activities": the button that adds
% the area cards needs that list, so the home does not get the button.

parent(ismsa_tstnolistact, ismsa_tstnolisthome).

result("FAIL home without the list Activities needs the area cards") :-
    ismsa_homeNeedsTopAreaCards(ismsa_tstnolisthome).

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

% A group of another module with an area that ismsa does not have gets no tile. The test adds two
% such groups with the activity of the first step of the group "assets", which N1 has. The area of
% one group has a content measure, so that both rules of ismsa_homeAreaProgress are tested.

ismsa_homeStepGroup("tstGroup", 99, "Test").
ismsa_homeStepGroup("tstMeasuredGroup", 99, "Test").
ismsa_homeStep(Group, 1, Identifier, "Test") :-
    ismsa_homeStep("assets", 1, Identifier, _),
    Group = ("tstGroup"; "tstMeasuredGroup").
ismsa_homeStepGroupArea("tstGroup", "tstArea").
ismsa_homeStepGroupArea("tstMeasuredGroup", "tstMeasuredArea").
ismsa_measuredArea("tstMeasuredArea", "Test").

result(("FAIL unknown area has a tile", Area)) :-
    ismsa_homeAreaProgress(ismsa_nq41qqwn, Area, _),
    Area = ("tstArea"; "tstMeasuredArea").

result(("FAIL test fixture: unknown area has no step", Area)) :-
    Area = ("tstArea"; "tstMeasuredArea"),
    not ismsa_homeAreaStep(ismsa_nq41qqwn, Area, _).

% A card that is not an activity, in the list "Activities" of Foundation of N1, has no area card.

parent(ismsa_tstnotactivity, ismsa_nkxc5j33).

result("FAIL a card that is not an activity has an area card") :-
    ismsa_activityAreaCard(ismsa_tstnotactivity, _).

% A risk in a home of the deprecated template (an identifier other than "ismsa_home") is not an
% open risk of the dashboard.

parent(ismsa_tstoldrisk, ismsa_tstoldhome).

result("FAIL a home of the deprecated template has an open risk") :-
    ismsa_homeOpenRisk(ismsa_tstoldhome, _).

result("FAIL test fixture: the risk is not content of the home") :-
    not ismsa_homeAreaContent(ismsa_tstoldhome, "risks", ismsa_tstoldrisk).
