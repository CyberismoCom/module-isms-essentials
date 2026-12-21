% Run with: cyberismo calc run tests/area-cards-content.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The content of the area cards: the content measures of the tiles Assets and Risks (E20-D15 and
% E20-D16 (1)) in ismsa/calculations/homeSteps, and the place of the new cards that are not
% planned evidence (E20-D16 (2)).
%
% Home C1 (ismsa_yt892ym6) is made from ismsa/templates/moduleHome2. Its list Assets has four
% assets: one evaluated, one draft that is not classified, one with a failed policy check, and one
% inactive. Its list Risks has four risks: one with a treatment plan, one analysed without a
% plan, one with a treatment plan and failed policy checks that is over the acceptable level, and
% one closed. So each tile shows 1 of 3, which is 33 per cent.
%
% Home N1 (ismsa_nq41qqwn) has the activities of Assets and Risks, and no assets or risks.

ismsa_cmFixture(ismsa_yt892ym6; ismsa_xgodwkd1; ismsa_1san2ax5; ismsa_pjj6f1v5; ismsa_jfscisdq;
    ismsa_zwfo6o4m; ismsa_jd6ajf1v; ismsa_9cox1qby; ismsa_zje4kdv9; ismsa_nq41qqwn).

result(("FAIL fixture missing", Card)) :-
    ismsa_cmFixture(Card),
    not card(Card).

% The measured cards and the cards that are done

ismsa_cmExpect("assets", ismsa_xgodwkd1, "done").
ismsa_cmExpect("assets", ismsa_1san2ax5, "notDone").
ismsa_cmExpect("assets", ismsa_pjj6f1v5, "notDone").
ismsa_cmExpect("risks", ismsa_zwfo6o4m, "done").
ismsa_cmExpect("risks", ismsa_jd6ajf1v, "notDone").
ismsa_cmExpect("risks", ismsa_9cox1qby, "notDone").

result(("FAIL card not measured", Area, Card)) :-
    ismsa_cmExpect(Area, Card, _),
    not ismsa_homeAreaMeasuredCard(ismsa_yt892ym6, Area, Card).

result(("FAIL card measured, but it is inactive or closed, or in the wrong area", Area, Card)) :-
    ismsa_homeAreaMeasuredCard(ismsa_yt892ym6, Area, Card),
    not ismsa_cmExpect(Area, Card, _).

result(("FAIL card not done", Area, Card)) :-
    ismsa_cmExpect(Area, Card, "done"),
    not ismsa_homeAreaMeasuredCardDone(ismsa_yt892ym6, Area, Card).

result(("FAIL card done", Area, Card)) :-
    ismsa_cmExpect(Area, Card, "notDone"),
    ismsa_homeAreaMeasuredCardDone(ismsa_yt892ym6, Area, Card).

% The tiles show the content measures, and each tile has one value

ismsa_cmTile(ismsa_yt892ym6, "assets", 33).
ismsa_cmTile(ismsa_yt892ym6, "risks", 33).
ismsa_cmTile(ismsa_nq41qqwn, "assets", 0).
ismsa_cmTile(ismsa_nq41qqwn, "risks", 0).

result(("FAIL tile value", Home, Area, Value)) :-
    ismsa_cmTile(Home, Area, Value),
    not ismsa_homeAreaProgress(Home, Area, Value).

result(("FAIL tile has more than one value", Home, Area)) :-
    ismsa_cmTile(Home, Area, _),
    #count { V : ismsa_homeAreaProgress(Home, Area, V) } > 1.

% The other tiles keep the progress of their activities

result(("FAIL tile of Foundation is not the progress of its activities", Value)) :-
    ismsa_homeAreaProgress(ismsa_yt892ym6, "foundation", Value),
    not ismsa_homeAreaActivityProgress(ismsa_yt892ym6, "foundation", Value).

% A tile still opens the card of its area, and the activity of an area does not depend on the
% content measure

result(("FAIL tile does not open the area card", Area)) :-
    (Area, Card) = (("assets", ismsa_lqjfube6); ("risks", ismsa_6omm3oo3)),
    not ismsa_homeAreaTarget(ismsa_yt892ym6, Area, Card).

result(("FAIL area has no activity", Area)) :-
    (Area, Control) = (("assets", ismsa_bf1jezqn); ("risks", ismsa_sifyy7jb)),
    not ismsa_homeAreaControl(ismsa_yt892ym6, Area, Control).

% The risk over the acceptable level is counted for the tile

result(("FAIL risk not over the acceptable level", ismsa_9cox1qby)) :-
    not ismsa_homeRiskOverAcceptable(ismsa_yt892ym6, ismsa_9cox1qby, _, _).

%
% New cards go under the area cards, and not under the card Documents (E20-D16 (2))
%

% C1 has no role assignments, so the activity "Set the AI policy" creates the role of the AI
% responsible under Foundation (ismsa_roleTarget in ismsa/calculations/centralControls).

result(("FAIL role does not go under Foundation", Target)) :-
    ismsa_roleTarget(ismsa_yt892ym6, Target),
    Target != ismsa_ix8pa8ak.

result(("FAIL role has no place")) :-
    not ismsa_roleTarget(ismsa_yt892ym6, _).

%
% The tree and the row of ismsa/reports/dashboard show the value of the tile on the area card
%

result(("FAIL tree and tile differ", Card, Progress, Value)) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, Area, Card),
    ismsa_homeAreaProgress(Home, Area, Value),
    field(Card, "progress", Progress),
    Progress != Value.

% When the tile shows the text of an area with nothing to measure ("No assets"), the tree shows no
% percentage. The areas Assets and Risks of N1 have nothing to measure. An area page shows the
% progress of its activities, and not a content measure.

result(("FAIL tree shows a percentage for an area with nothing to measure", Card)) :-
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaEmpty(Home, Area),
    ismsa_homeAreaCard(Home, Area, Card),
    field(Card, "progress", _).

result(("FAIL test fixture: the area has something to measure", Area)) :-
    Area = ("assets"; "risks"),
    not ismsa_homeAreaEmpty(ismsa_nq41qqwn, Area).

result(("FAIL area card does not show the content measure", Card)) :-
    Card = (ismsa_lqjfube6; ismsa_6omm3oo3),
    not field(Card, "progress", 33).

%
% The conditions of the content measures
%
% The cards below are not in the project. The test adds them, so that each condition has a case
% that fails when the condition is removed.
%

% A card that the tree hides is not content of its area: a hidden asset in the list Assets of C1,
% and a hidden risk in its list Risks

ismsa_cmHidden(ismsa_tsthiddenasset; ismsa_tsthiddenrisk).
projectCard(C) :- ismsa_cmHidden(C).
hiddenInTreeView(C) :- ismsa_cmHidden(C).
field(ismsa_tsthiddenasset, "cardType", "ismsa/cardTypes/asset").
parent(ismsa_tsthiddenasset, ismsa_4w9rhdx8).
field(ismsa_tsthiddenrisk, "cardType", "ismsa/cardTypes/risk").
parent(ismsa_tsthiddenrisk, ismsa_t82na2u9).

result(("FAIL hidden card is content of the area", Card)) :-
    ismsa_cmHidden(Card),
    ismsa_homeAreaContent(_, _, Card).

result(("FAIL test card is not in C1", Card)) :-
    ismsa_cmHidden(Card),
    not ismsa_closestHome(Card, ismsa_yt892ym6).

% An asset is evaluated only when it has an owner. The policy check of the owner skips a draft
% asset, so the test uses two draft assets outside a programme, with and without an owner.

ismsa_cmDraftAsset(ismsa_tstownedasset; ismsa_tstunownedasset).
projectCard(C) :- ismsa_cmDraftAsset(C).
field(C, "cardType", "ismsa/cardTypes/asset") :- ismsa_cmDraftAsset(C).
field(C, "workflowState", "Draft") :- ismsa_cmDraftAsset(C).
field(C, "base/fieldTypes/informationClassification", "internal") :- ismsa_cmDraftAsset(C).
field(C, "ismsa/fieldTypes/assetCriticalityForOperations", "high") :- ismsa_cmDraftAsset(C).
field(C, "ismsa/fieldTypes/assetRiskEvaluationNeeded", "no") :- ismsa_cmDraftAsset(C).
field(ismsa_tstownedasset, "base/fieldTypes/owner", "a@example.com").

result("FAIL draft asset with an owner is not evaluated") :-
    not ismsa_assetEvaluated(ismsa_tstownedasset).

result("FAIL asset without an owner is evaluated") :-
    ismsa_assetEvaluated(ismsa_tstunownedasset).

% A risk in each state after "Analysed" has a treatment plan

ismsa_cmRiskState(ismsa_tstrisk1, "Treatment planned").
ismsa_cmRiskState(ismsa_tstrisk2, "Treatment in progress").
ismsa_cmRiskState(ismsa_tstrisk3, "Treatment complete").
ismsa_cmRiskState(ismsa_tstrisk4, "Needs monitoring").
projectCard(C) :- ismsa_cmRiskState(C, _).
field(C, "cardType", "ismsa/cardTypes/risk") :- ismsa_cmRiskState(C, _).
field(C, "workflowState", State) :- ismsa_cmRiskState(C, State).
field(C, "base/fieldTypes/owner", "r@example.com") :- ismsa_cmRiskState(C, _).
field(C, "ismsa/fieldTypes/riskInitialLikelihood", "low") :- ismsa_cmRiskState(C, _).
field(C, "ismsa/fieldTypes/riskInitialImpact", "low") :- ismsa_cmRiskState(C, _).
field(C, "ismsa/fieldTypes/riskMitigationStrategy", "mitigate") :- ismsa_cmRiskState(C, _).
field(C, "base/fieldTypes/informationClassification", "internal") :- ismsa_cmRiskState(C, _).

result(("FAIL risk has no treatment plan", State)) :-
    ismsa_cmRiskState(Risk, State),
    not ismsa_riskTreatmentPlanned(Risk).

% A home whose risks are all closed has content, so it is not empty. It has nothing to measure,
% so its measure is 100. Test home L12 (ismsa_j2whjt1j) has one risk, closed as accepted
% (ismsa_11opsxj1).

result("FAIL fixture: the risk of L12 is not closed") :-
    not field(ismsa_11opsxj1, "workflowStateCategory", "closed").

result("FAIL a home with only closed risks shows No risks") :-
    ismsa_homeAreaEmpty(ismsa_j2whjt1j, "risks").

result("FAIL a home with only closed risks does not measure 100") :-
    not ismsa_homeAreaMeasure(ismsa_j2whjt1j, "risks", 100).
