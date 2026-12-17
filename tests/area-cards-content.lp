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
    not ismsa_homeAreaProgress(Home, Area, _, _, Value).

result(("FAIL tile has more than one value", Home, Area)) :-
    ismsa_cmTile(Home, Area, _),
    #count { V : ismsa_homeAreaProgress(Home, Area, _, _, V) } > 1.

% The other tiles keep the progress of their activities

result(("FAIL tile of Foundation is not the progress of its activities", Value)) :-
    ismsa_homeAreaProgress(ismsa_yt892ym6, "foundation", _, _, Value),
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
