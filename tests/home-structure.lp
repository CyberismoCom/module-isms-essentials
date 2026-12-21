% Run with: cyberismo calc run tests/home-structure.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa/calculations/homeStructure and in ismsa_evidenceTarget of
% ismsa/calculations/centralControls. The card keys of the fixtures do not change.
%
% The fixture is "Test home S5: cards in the area pages" under "Test content". It is a
% programme from the template with area pages. The security response and compliance basics
% library is in the list "Activities", and the coordinated vulnerability disclosure policy and a
% document that is not evidence are in the list "Documents". So the cards are in the places of
% an older programme, and the button of the dashboard has work to do. The activity "Protect
% records" has a document with a review task under it, as after the move. "Documents" has a
% review without an identifier, which is not evidence in this programme. The activity "Assign
% the security roles" is on the page Management.

% The activities move to the pages of their areas (E20-D18). The old page "Shared work" is the
% page of Foundation, and the old page "Management" is the page of Evaluation and improvement.
% The two activities of notifications go to Operations. "Assign the security roles" (the step
% "Get started") goes from Management to Foundation.
ismsa_expectActivityMove(ismsa_m72tyk05, ismsa_f2z31xqc).
ismsa_expectActivityMove(ismsa_kw2h7vr9, ismsa_f2z31xqc).
ismsa_expectActivityMove(ismsa_nm6ax9jg, ismsa_8l8xiam4).
ismsa_expectActivityMove(ismsa_yiikr5w1, ismsa_8l8xiam4).
ismsa_expectActivityMove(ismsa_wetcdils, ismsa_8l8xiam4).
ismsa_expectActivityMove(ismsa_rqmg1z45, ismsa_8l8xiam4).

% The policy is evidence of two activities. It goes under the activity of the first step,
% "Receive notifications of security issues", also from the other activity.
ismsa_expectTarget(ismsa_m72tyk05, "ismsa_document_cvd-policy", ismsa_m72tyk05).
ismsa_expectTarget(ismsa_kw2h7vr9, "ismsa_document_cvd-policy", ismsa_m72tyk05).

% Other planned evidence goes under its own activity
ismsa_expectTarget(ismsa_kw2h7vr9, "ismsa_document_incident-management-process", ismsa_kw2h7vr9).
ismsa_expectTarget(ismsa_rqmg1z45, "ismsa_review_regulation-changes", ismsa_rqmg1z45).

ismsa_expectEvidenceMove(ismsa_ku5uom2r, ismsa_m72tyk05).

% The list "Documents" counts the current documents of the whole programme: the policy, the
% other document, and the document under its activity
ismsa_expectDocumentList(ismsa_cqt2nqt9, ismsa_wx1u7gyh).
ismsa_expectCurrentDocument(ismsa_cqt2nqt9, ismsa_ku5uom2r).
ismsa_expectCurrentDocument(ismsa_cqt2nqt9, ismsa_sa1frng0).
ismsa_expectCurrentDocument(ismsa_cqt2nqt9, ismsa_mnxaqf7y).
ismsa_expectCurrentDocumentCount(ismsa_cqt2nqt9, 3).

% The tree hides the document and its review task with the activity, but the counts include
% them (ismsa_countedCard in ismsa/calculations/activityStatus)
ismsa_expectHiddenAndCounted(ismsa_mnxaqf7y).
ismsa_expectHiddenAndCounted(ismsa_66hp2hjp).

ismsa_expectMoveCount(ismsa_cqt2nqt9, 7).

result(("FAIL activity move", Control, Page)) :-
    ismsa_expectActivityMove(Control, Page),
    not ismsa_activityToMove(ismsa_cqt2nqt9, Control, Page).

result(("FAIL target", Control, Evidence, Card)) :-
    ismsa_expectTarget(Control, Evidence, Card),
    not ismsa_evidenceTarget(Control, Evidence, Card).

result(("FAIL evidence move", Evidence, Activity)) :-
    ismsa_expectEvidenceMove(Evidence, Activity),
    not ismsa_evidenceToMove(ismsa_cqt2nqt9, Evidence, Activity).

% A document that is not evidence stays where it is
result(("FAIL moved a document that is not evidence")) :-
    ismsa_evidenceToMove(_, ismsa_sa1frng0, _).

result(("FAIL move count", Home, N)) :-
    ismsa_expectMoveCount(Home, Expected),
    N = #count {
        Card : ismsa_activityToMove(Home, Card, _);
        Card : ismsa_evidenceToMove(Home, Card, _)
    },
    N != Expected.

% A new home without area cards has no list "Documents": it keeps the list "Processes" of the
% older template. Test homes ismsa_g04dsanv and ismsa_qu1v00mj are such homes.

result(("FAIL a home without area cards has a Documents list", Home, Register)) :-
    Home = (ismsa_g04dsanv; ismsa_qu1v00mj),
    ismsa_homeDocumentList(Home, Register).

result(("FAIL fixture: the home is not new", Home)) :-
    Home = (ismsa_g04dsanv; ismsa_qu1v00mj),
    not ismsa_newHome(Home).

result(("FAIL fixture: the home has area cards", Home)) :-
    Home = (ismsa_g04dsanv; ismsa_qu1v00mj),
    ismsa_homeHasAreaCards(Home).

result(("FAIL document list", Home, Register)) :-
    ismsa_expectDocumentList(Home, Register),
    not ismsa_homeDocumentList(Home, Register).

result(("FAIL current document", Home, Document)) :-
    ismsa_expectCurrentDocument(Home, Document),
    not ismsa_homeCurrentDocument(Home, Document).

result(("FAIL hidden and counted", Card)) :-
    ismsa_expectHiddenAndCounted(Card),
    not hiddenInTreeView(Card).

result(("FAIL hidden and counted", Card)) :-
    ismsa_expectHiddenAndCounted(Card),
    not ismsa_countedCard(Card).

% A review that is linked only to an activity of another programme stays visible in its own
% programme. The test adds the link to the activity "Review access rights" of home L1.
link(ismsa_9of4jhhg, ismsa_1v2fdbqi, "ismsa/linkTypes/evidences").

result(("FAIL hid a review of another programme", ismsa_9of4jhhg)) :-
    hiddenInTreeView(ismsa_9of4jhhg).

% Evidence of another programme does not move to an activity of this programme. The test links
% the incident management process of home L1 to the activity "Notify about vulnerabilities and
% incidents" of S5.
link(ismsa_morxthvf, ismsa_kw2h7vr9, "ismsa/linkTypes/evidences").

result(("FAIL moved evidence of another programme", ismsa_morxthvf)) :-
    ismsa_evidenceToMove(_, ismsa_morxthvf, _).

% Only reviews and controlled documents move. A list that another module plans as evidence stays
% where it is. The test makes the list "Compliance requirements" of S5 planned evidence of the
% activity "Follow changes in regulation".
ismsa_centralEvidence("ismsa_control_follow-changes-in-regulation", "ismsa_register_compliance", "Compliance requirements").

result(("FAIL moved a list", ismsa_6g3tzew9)) :-
    ismsa_evidenceToMove(_, ismsa_6g3tzew9, _).

% A check that reads "not" holds when its fixture is missing. These fixtures must exist.
ismsa_expectFixture(ismsa_9of4jhhg).
ismsa_expectFixture(ismsa_morxthvf).
ismsa_expectFixture(ismsa_6g3tzew9).
ismsa_expectFixture(ismsa_sa1frng0).
ismsa_expectFixture(ismsa_8r2tjcv8).

result(("FAIL fixture missing", Card)) :-
    ismsa_expectFixture(Card),
    not card(Card).

% The list "Activities" counts its activities, which the tree hides, and shows their progress
% (ismsa_internalControlInRegister in ismsa/calculations/centralControls). The list has the six
% activities of the security response and compliance basics library, the three activities of the
% asset and risk management library, and one activity that is in no step.
result(("FAIL activities in the list", N)) :-
    N = #count { C : ismsa_internalControlInRegister(ismsa_9lqq86kd, C) },
    N != 10.

result(("FAIL no progress for the list Activities")) :-
    not field(ismsa_9lqq86kd, "progress", _).

% An archived document is not a current document. It is a record of its activity, and the open
% task under it keeps it visible.
result(("FAIL archived document is current", ismsa_8r2tjcv8)) :-
    ismsa_homeCurrentDocument(_, ismsa_8r2tjcv8).

%
% The lists "Security reviews" of a programme with area pages
%
% The tree hides a list that holds only lists, here an empty list of an earlier year. A list that
% holds a review stays visible, also when the tree hides the review. The second list holds only
% the expired review, which the tree hides as a record of its activity.

result(("FAIL Security reviews with only lists is shown", ismsa_st3e400n)) :-
    not hiddenInTreeView(ismsa_st3e400n).

result(("FAIL Security reviews in use is hidden", ismsa_7d2tg5lj)) :-
    hiddenInTreeView(ismsa_7d2tg5lj).

%
% Records of activities (ismsa/calculations/activityStatus)
%
% The expired review under "Security reviews" has only a review task and a checklist item under
% it, so the tree hides it. Its checklist item is hidden for its own reason, so it is not counted.
% The archived document has an open task under it, so the tree shows it.

ismsa_expectRecord(ismsa_l0pvmy8z).
ismsa_expectRecord(ismsa_8r2tjcv8).

result(("FAIL record", Card)) :-
    ismsa_expectRecord(Card),
    not ismsa_activityRecord(Card).

result(("FAIL record with only a review task and a checklist item is shown", ismsa_l0pvmy8z)) :-
    not hiddenInTreeView(ismsa_l0pvmy8z).

result(("FAIL record with work", ismsa_8r2tjcv8)) :-
    not ismsa_evidenceHasWork(ismsa_8r2tjcv8).

result(("FAIL record with work is hidden", ismsa_8r2tjcv8)) :-
    hiddenInTreeView(ismsa_8r2tjcv8).

ismsa_expectHiddenAndCounted(ismsa_l0pvmy8z).
ismsa_expectHiddenAndCounted(ismsa_pyu96vps).

% Cards that the tree hides for another reason are not counted: the checklist item of the review,
% the empty AI page, and the incident in a list of home L6, which the tree hides until the set-up
% of L6 is done.
ismsa_expectNotCounted(ismsa_zhoq41kz).
ismsa_expectNotCounted(ismsa_otzz5cyy).
ismsa_expectNotCounted(ismsa_2yufm5bp).

result(("FAIL counted", Card)) :-
    ismsa_expectNotCounted(Card),
    ismsa_countedCard(Card).

result(("FAIL counted", Card)) :-
    ismsa_expectNotCounted(Card),
    not card(Card).

%
% "Content ready" of the lists (ismsa/calculations/registerControl)
%
% The items of a list include the activities on the area pages under it, and the current
% documents of the whole programme. A list that holds only hidden cards that count is not
% empty. A list that holds only a hidden list is empty.

result(("FAIL item of the list", ismsa_9lqq86kd, ismsa_nm6ax9jg)) :-
    not ismsa_registerItem(ismsa_9lqq86kd, ismsa_nm6ax9jg).

result(("FAIL item of the list", ismsa_wx1u7gyh, ismsa_mnxaqf7y)) :-
    not ismsa_registerItem(ismsa_wx1u7gyh, ismsa_mnxaqf7y).

result(("FAIL list with hidden records is empty", ismsa_7d2tg5lj)) :-
    transitionDenied(ismsa_7d2tg5lj, "Content ready", "Register should contain at least one item before marking content ready").

result(("FAIL list with only a hidden list is not empty", ismsa_st3e400n)) :-
    not transitionDenied(ismsa_st3e400n, "Content ready", "Register should contain at least one item before marking content ready").

%
% The targets of the dashboard (ismsa/calculations/homeSteps)
%
% A tile opens the page of its area. In a programme without area pages, it opens the first open
% activity of the area. The button "Add the area pages" puts them in the list "Activities" of a
% programme that has activities and no pages, and ranks each page after the page before it.

ismsa_expectAreaTarget(ismsa_cqt2nqt9, "foundation", ismsa_8l8xiam4).
ismsa_expectAreaTarget(ismsa_cqt2nqt9, "operations", ismsa_f2z31xqc).
ismsa_expectAreaTarget(ismsa_g04dsanv, "foundation", ismsa_a5lhc901).
ismsa_expectAreaTarget(ismsa_g04dsanv, "operations", ismsa_owq3iyol).

result(("FAIL area target", H, A, C)) :-
    ismsa_expectAreaTarget(H, A, C),
    not ismsa_homeAreaTarget(H, A, C).

% The button of the dashboard adds the area cards to the programmes without them: the older
% programme L1, and S5 with the area pages of a development version before 1.17.0
% (ismsa_homeNeedsTopAreaCards).

result(("FAIL no area cards target", Home)) :-
    Home = (ismsa_g04dsanv; ismsa_cqt2nqt9),
    not ismsa_homeNeedsTopAreaCards(Home).

% The old page Management has no step of Evaluation and improvement in S5. It stays visible
% without progress while it holds the activity "Assign the security roles", which the button
% moves to Foundation.
result(("FAIL no progress on the page", Page)) :-
    ismsa_expectVisiblePage(Page),
    Page != ismsa_ypd84zjk,
    not field(Page, "progress", _).

% An activity in no step gets the key 100000 for its evidence (ismsa_evidenceActivity in
% ismsa/calculations/centralControls). The test plans evidence for it, as another module can.
ismsa_centralEvidence("ismsa_test_activity-in-no-step", "ismsa_test_evidence", "Test evidence").

result(("FAIL evidence of an activity in no step", ismsa_6wb3z19g)) :-
    not ismsa_evidenceActivity(ismsa_cqt2nqt9, "ismsa_test_evidence", 100000, ismsa_6wb3z19g).

result(("FAIL current document count", Home, N)) :-
    ismsa_expectCurrentDocumentCount(Home, Expected),
    N = #count { D : ismsa_homeCurrentDocument(Home, D) },
    N != Expected.

% The list "Documents" has one progress value: the rules of ismsa/calculations/processProgress
% skip it. One of the three current documents is approved, so the value is 33. The rules of
% processProgress would give another value, so a second value shows if they do not skip it.
result(("FAIL document list progress", Register, N)) :-
    ismsa_expectDocumentList(_, Register),
    N = #count { V : field(Register, "base/fieldTypes/progress", V) },
    N != 1.

result(("FAIL document list progress value", Register, V)) :-
    ismsa_expectDocumentList(_, Register),
    field(Register, "base/fieldTypes/progress", V),
    V != 33.

% A programme without area pages keeps its structure: nothing moves, and the evidence
% does not go under an activity
result(("FAIL move in a programme without area pages", Home, Card)) :-
    ismsa_activityToMove(Home, Card, _),
    not ismsa_homeHasAreaCards(Home).

result(("FAIL move in a programme without area pages", Home, Card)) :-
    ismsa_evidenceToMove(Home, Card, _),
    not ismsa_homeHasAreaCards(Home).

result(("FAIL evidence under an activity without area pages", Control, Evidence)) :-
    ismsa_evidenceTarget(Control, Evidence, Card),
    base_projectCardType(Card, "ismsa/cardTypes/internalControl"),
    ismsa_closestHome(Control, Home),
    not ismsa_homeHasAreaCards(Home).


% The tree hides the page of an area that has no step in the programme (ismsa/calculations/homeSteps).
% The fixture has the security response and compliance basics library and the asset and risk
% management library. Operations has the two activities of notifications (E20-D18), so its page
% is visible. The page AI is hidden. The page "Assets and risks"
% of this older programme is the page of the two areas Assets and Risks, and it is visible. The
% rule must not read the progress of the area: that makes a cycle through hiddenInTreeView, and
% a large project then takes minutes to calculate.
ismsa_expectVisiblePage(ismsa_wcpc9gb4).
ismsa_expectVisiblePage(ismsa_f2z31xqc).
ismsa_expectHiddenPage(ismsa_otzz5cyy).
ismsa_expectVisiblePage(ismsa_8l8xiam4).
ismsa_expectVisiblePage(ismsa_ypd84zjk).

result(("FAIL page not hidden", Page)) :-
    ismsa_expectHiddenPage(Page),
    not hiddenInTreeView(Page).

result(("FAIL page hidden", Page)) :-
    ismsa_expectVisiblePage(Page),
    hiddenInTreeView(Page).
