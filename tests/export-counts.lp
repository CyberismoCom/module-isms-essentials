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

% The card "Test content" has the label, so every fixture of the module is test content in an
% export. The cases of cards outside the test content are in tests/home-attention.lp, which marks
% single cards as test content.

result(("FAIL run the test with -c exportedSite")) :-
    not exportedSite.

result(("FAIL counted in the test content", Card)) :-
    ismsa_expectNotCounted(Card),
    ismsa_countedCard(Card).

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
