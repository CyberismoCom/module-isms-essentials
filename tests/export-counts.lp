% Run with: cyberismo calc run -c exportedSite tests/export-counts.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa_countedCard of ismsa/calculations/activityStatus.
%
% An export hides the test content and the cards under it. The counts must skip them too, also
% the cards that the tree hides for the area pages. The test marks "Test home S5: cards in the
% area pages" as test content, so its activity "Protect records" and the document and review
% task under it are in the test content.

label(ismsa_cqt2nqt9, "test-content").

% Cards in the test content: a hidden activity, and the document and review task under it
ismsa_expectNotCounted(ismsa_wetcdils).
ismsa_expectNotCounted(ismsa_mnxaqf7y).
ismsa_expectNotCounted(ismsa_66hp2hjp).

% A hidden review outside the test content is still counted
ismsa_expectCounted(ismsa_6qlsfvdm).

result(("FAIL run the test with -c exportedSite")) :-
    not exportedSite.

result(("FAIL counted in the test content", Card)) :-
    ismsa_expectNotCounted(Card),
    ismsa_countedCard(Card).

result(("FAIL not counted", Card)) :-
    ismsa_expectCounted(Card),
    not ismsa_countedCard(Card).

% "Needs attention" and the list "Documents" count the same cards. In an export, the test content
% of S5 gives no activity that needs attention, no open incident, no due review, and no current
% document. Each of these exists when the test runs without -c exportedSite.
result(("FAIL attention in the test content", C)) :-
    ismsa_homeActivityAttention(ismsa_cqt2nqt9, C).

result(("FAIL open incident in the test content", I)) :-
    ismsa_homeOpenIncident(ismsa_cqt2nqt9, I).

result(("FAIL review due in the test content", R)) :-
    ismsa_homeReviewDue(ismsa_cqt2nqt9, R, _, _, _).

result(("FAIL current document in the test content", D)) :-
    ismsa_homeCurrentDocument(ismsa_cqt2nqt9, D).

% Without these fixtures the checks above hold anyway
ismsa_expectFixture(ismsa_m72tyk05).
ismsa_expectFixture(ismsa_sadxg2fg).
ismsa_expectFixture(ismsa_l0pvmy8z).
ismsa_expectFixture(ismsa_ku5uom2r).

result(("FAIL fixture missing", Card)) :-
    ismsa_expectFixture(Card),
    not card(Card).

% The reviews of "Reviews that are due" count only when they are not in the test content. The
% test marks two reviews of home L1 as test content and links them to needed activities of L1,
% which are not in the test content:
% - the expired review ismsa_cqkryq33 is the only review of "ismsa_klij0r88", so it is not due
% - the valid review ismsa_l48mr87l and the expired review ismsa_ng7qzwze are the reviews of
%   "ismsa_8ppvaopx". The valid review does not count, so the expired review is due.
label(ismsa_cqkryq33, "test-content").
label(ismsa_l48mr87l, "test-content").
link(ismsa_cqkryq33, ismsa_klij0r88, "ismsa/linkTypes/evidences").
link(ismsa_l48mr87l, ismsa_8ppvaopx, "ismsa/linkTypes/evidences").
link(ismsa_ng7qzwze, ismsa_8ppvaopx, "ismsa/linkTypes/evidences").

result(("FAIL review due in the test content", ismsa_cqkryq33)) :-
    ismsa_homeReviewDue(_, ismsa_cqkryq33, _, _, _).

result(("FAIL review not due when the valid review is in the test content", ismsa_ng7qzwze)) :-
    not ismsa_homeReviewDue(ismsa_g04dsanv, ismsa_ng7qzwze, ismsa_8ppvaopx, _, _).

ismsa_expectFixture(ismsa_cqkryq33).
ismsa_expectFixture(ismsa_l48mr87l).
ismsa_expectFixture(ismsa_klij0r88).
