% Run with: cyberismo calc run tests/asset-risk-lists.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The list in which the button of an asset creates its risk (E20-D61,
% ismsa/calculations/riskLists), and the list for the risks of the AI tools in the AI use basics
% library. The test adds the cards below as facts. They are not in the project.
%
% Programme "new" has all the risk lists. Programme "noai" has no list for the risks of the AI
% tools. Programme "old" has only the Risks list with an identifier. Programme "none" has no
% Risks list.

ismsa_arCard(ismsa_tstarnew, "ismsa/cardTypes/moduleHome", "ismsa_home", "").
ismsa_arCard(ismsa_tstarnoai, "ismsa/cardTypes/moduleHome", "ismsa_home", "").
ismsa_arCard(ismsa_tstarold, "ismsa/cardTypes/moduleHome", "ismsa_home", "").
ismsa_arCard(ismsa_tstarnone, "ismsa/cardTypes/moduleHome", "ismsa_home", "").

ismsa_arHome(ismsa_tstarnew; ismsa_tstarnoai; ismsa_tstarold; ismsa_tstarnone).
ismsa_arCard((Home, "activities"), "ismsa/cardTypes/register", "ismsa_register_central-controls", Home) :- ismsa_arHome(Home).
ismsa_arCard((Home, "supporting"), "ismsa/cardTypes/register", "ismsa_register_supporting-assets", Home) :- ismsa_arHome(Home).

% The assets of each programme. The generic asset "location" is in the supporting assets.

ismsa_arAsset("primary", "ismsa/cardTypes/asset").
ismsa_arAsset("data", "ismsa/cardTypes/assetData").
ismsa_arAsset("supplier", "ismsa/cardTypes/assetSupplier").
ismsa_arSupporting("system", "ismsa/cardTypes/assetInformationSystem").
ismsa_arSupporting("device", "ismsa/cardTypes/assetDevice").
ismsa_arSupporting("ai", "ismsa/cardTypes/aiAsset").
ismsa_arSupporting("location", "ismsa/cardTypes/asset").

ismsa_arCard((Home, Name), CardType, "", Home) :- ismsa_arHome(Home), ismsa_arAsset(Name, CardType).
ismsa_arCard((Home, Name), CardType, "", (Home, "supporting")) :- ismsa_arHome(Home), ismsa_arSupporting(Name, CardType).

% The risk lists

ismsa_arList("ismsa_register_primary-asset-risks"; "ismsa_register_data-asset-risks"; "ismsa_register_supporting-asset-risks"; "ismsa_register_information-system-risks"; "ismsa_register_device-risks"; "ismsa_register_supplier-risks"; "ismsa_register_ai-tool-risks").

ismsa_arCard((Home, "ismsa_register_risks"), "ismsa/cardTypes/riskRegister", "ismsa_register_risks", Home) :-
    ismsa_arHome(Home), Home != ismsa_tstarnone.
ismsa_arCard((ismsa_tstarnew, List), "ismsa/cardTypes/register", List, (ismsa_tstarnew, "ismsa_register_risks")) :-
    ismsa_arList(List).
ismsa_arCard((ismsa_tstarnoai, List), "ismsa/cardTypes/register", List, (ismsa_tstarnoai, "ismsa_register_risks")) :-
    ismsa_arList(List), List != "ismsa_register_ai-tool-risks".

projectCard(Card) :- ismsa_arCard(Card, _, _, _).
card(Card) :- ismsa_arCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_arCard(Card, CardType, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_arCard(Card, _, Identifier, _), Identifier != "".
parent(Card, Parent) :- ismsa_arCard(Card, _, _, Parent), Parent != "".

% The expected list of each asset

ismsa_arKind("primary", "ismsa_register_primary-asset-risks").
ismsa_arKind("data", "ismsa_register_data-asset-risks").
ismsa_arKind("supplier", "ismsa_register_supplier-risks").
ismsa_arKind("system", "ismsa_register_information-system-risks").
ismsa_arKind("device", "ismsa_register_device-risks").
ismsa_arKind("ai", "ismsa_register_ai-tool-risks").
ismsa_arKind("location", "ismsa_register_supporting-asset-risks").

ismsa_arExpected((ismsa_tstarnew, Name), (ismsa_tstarnew, List)) :- ismsa_arKind(Name, List).
ismsa_arExpected((ismsa_tstarnoai, Name), (ismsa_tstarnoai, List)) :- ismsa_arKind(Name, List), Name != "ai".
ismsa_arExpected((ismsa_tstarnoai, "ai"), (ismsa_tstarnoai, "ismsa_register_supporting-asset-risks")).
ismsa_arExpected((ismsa_tstarold, Name), (ismsa_tstarold, "ismsa_register_risks")) :- ismsa_arKind(Name, _).

result(("FAIL asset has no risk list", Asset, List)) :-
    ismsa_arExpected(Asset, List),
    not ismsa_assetRiskList(Asset, List).

result(("FAIL unexpected risk list", Asset, List)) :-
    ismsa_arCard(Asset, _, _, _),
    ismsa_assetRiskList(Asset, List),
    not ismsa_arExpected(Asset, List).

% The AI use basics library adds its risk list under the supporting asset risks. A programme whose
% lists have no identifiers is not offered the list.

result("FAIL the AI tool risk list is not added") :-
    not ismsa_libraryPartToAdd(ismsa_tstarnoai, "the AI use basics library", "ismsa/templates/aiToolRiskList", (ismsa_tstarnoai, "ismsa_register_supporting-asset-risks")).

result(("FAIL the AI tool risk list is added", Home)) :-
    ismsa_arHome(Home),
    Home != ismsa_tstarnoai,
    ismsa_libraryPartToAdd(Home, _, "ismsa/templates/aiToolRiskList", _).
