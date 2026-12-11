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
