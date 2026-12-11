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
% review without an identifier, which is not evidence in this programme.

% The activities move to the pages of their areas: "Assign the security roles" (the step "Get
% started") to Management, and the others to Shared work
ismsa_expectActivityMove(ismsa_nm6ax9jg, ismsa_ypd84zjk).
ismsa_expectActivityMove(ismsa_m72tyk05, ismsa_8l8xiam4).
ismsa_expectActivityMove(ismsa_kw2h7vr9, ismsa_8l8xiam4).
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

result(("FAIL current document count", Home, N)) :-
    ismsa_expectCurrentDocumentCount(Home, Expected),
    N = #count { D : ismsa_homeCurrentDocument(Home, D) },
    N != Expected.

% The list "Documents" has one progress value: the rules of ismsa/calculations/processProgress
% skip it. Both documents are drafts, so the value is 0.
result(("FAIL document list progress", Register, N)) :-
    ismsa_expectDocumentList(_, Register),
    N = #count { V : field(Register, "base/fieldTypes/progress", V) },
    N != 1.

result(("FAIL document list progress value", Register, V)) :-
    ismsa_expectDocumentList(_, Register),
    field(Register, "base/fieldTypes/progress", V),
    V != 0.

% A programme without area pages keeps its structure: nothing moves, and the evidence
% does not go under an activity
result(("FAIL move in a programme without area pages", Home, Card)) :-
    ismsa_activityToMove(Home, Card, _),
    not ismsa_homeHasAreaPages(Home).

result(("FAIL move in a programme without area pages", Home, Card)) :-
    ismsa_evidenceToMove(Home, Card, _),
    not ismsa_homeHasAreaPages(Home).

result(("FAIL evidence under an activity without area pages", Control, Evidence)) :-
    ismsa_evidenceTarget(Control, Evidence, Card),
    base_projectCardType(Card, "ismsa/cardTypes/internalControl"),
    ismsa_closestHome(Control, Home),
    not ismsa_homeHasAreaPages(Home).


% The tree hides the page of an area that has no step in the programme (ismsa/calculations/homeSteps).
% The fixture has only the security response and compliance basics library, so the pages of
% Assets and risks, Operations, and AI are hidden. The rule must not read the progress of the
% area: that makes a cycle through hiddenInTreeView, and a large project then takes minutes to
% calculate.
ismsa_expectHiddenPage(ismsa_wcpc9gb4).
ismsa_expectHiddenPage(ismsa_f2z31xqc).
ismsa_expectHiddenPage(ismsa_otzz5cyy).
ismsa_expectVisiblePage(ismsa_8l8xiam4).
ismsa_expectVisiblePage(ismsa_ypd84zjk).

result(("FAIL page not hidden", Page)) :-
    ismsa_expectHiddenPage(Page),
    not hiddenInTreeView(Page).

result(("FAIL page hidden", Page)) :-
    ismsa_expectVisiblePage(Page),
    hiddenInTreeView(Page).
