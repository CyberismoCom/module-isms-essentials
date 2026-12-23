% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/assessed-card-types-only.lp homeContent:ismsa_nq41qqwn openRequirements:ismsa_nq41qqwn)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% Test home N1 (ismsa_nq41qqwn) has no compliance requirement. The test adds one card of a card type
% of another module (ismsa_assessedRequirementCardType) as facts. The card is not needed, so no
% requirement is open. The table of open requirements must not say that the list is empty.

ismsa_assessedRequirementCardType("ismsb/cardTypes/annexAControl", "control", "Annex A control").
calculatedField("ismsb/cardTypes/annexAControl", ("base/fieldTypes/assessment"; "base/fieldTypes/assessmentExplanation")).

projectCard(ismsa_tstaocontrol).
card(ismsa_tstaocontrol).
parent(ismsa_tstaocontrol, ismsa_nq41qqwn).
field(ismsa_tstaocontrol, "cardType", "ismsb/cardTypes/annexAControl").
field(ismsa_tstaocontrol, "title", "Test control").
field(ismsa_tstaocontrol, "rank", "0|zz").
field(ismsa_tstaocontrol, "base/fieldTypes/identifier", "ismsa_test_ao_control").
field(ismsa_tstaocontrol, "workflowState", "Not needed").
field(ismsa_tstaocontrol, "base/fieldTypes/justification", "Test justification").

ismsa_aoReport("homeContent"; "openRequirements").

result(("FAIL the report says that the list is empty", Report)) :-
    ismsa_aoReport(Report),
    not ismsa_testQueryResultField(Report, _, "anyRequirement", "yes", "shortText").

% The control is the only requirement of N1, and it is not open. Without this, the test shows nothing.

result(("FAIL N1 has another requirement", Card)) :-
    base_projectCardType(Card, ("ismsa/cardTypes/assessedComplianceRequirement"; "ismsa/cardTypes/complianceRequirement")),
    ismsa_closestHome(Card, ismsa_nq41qqwn).

result(("FAIL a requirement of N1 is open", Report)) :-
    ismsa_testQueryResultField(Report, _, ("any"; "anyOpen"), "yes", _).
