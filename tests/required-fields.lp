% Run with: cyberismo calc run tests/required-fields.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The required fields of assets, nonconformities, and risks, and the target date of controls
% (2026-12-22, review of Suvi). The rules are in the calculations assetControl, improvement,
% riskControl, and controlControl. The test adds the cards below as facts. They are not in the
% project. Each case fails when its condition is removed from the rules.
%
% Programme "all" requires all the criticality fields. Programme "overall" has no value in the
% field "Asset criticality requirement", so it requires only the overall criticality.

ismsa_rfCard(ismsa_tstrfall, "ismsa/cardTypes/moduleHome", "ismsa_home", "").
ismsa_rfCard(ismsa_tstrfalllist, "ismsa/cardTypes/register", "ismsa_register_assets", ismsa_tstrfall).
ismsa_rfCard(ismsa_tstrfallsystem, "ismsa/cardTypes/assetInformationSystem", "", ismsa_tstrfalllist).
ismsa_rfCard(ismsa_tstrfallset, "ismsa/cardTypes/assetInformationSystem", "", ismsa_tstrfalllist).
ismsa_rfCard(ismsa_tstrfallai, "ismsa/cardTypes/aiAsset", "", ismsa_tstrfalllist).
ismsa_rfCard(ismsa_tstrfalldisabled, "ismsa/cardTypes/asset", "", ismsa_tstrfalllist).
ismsa_rfCard(ismsa_tstrfoverall, "ismsa/cardTypes/moduleHome", "ismsa_home", "").
ismsa_rfCard(ismsa_tstrfoveralllist, "ismsa/cardTypes/register", "ismsa_register_assets", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfsystem, "ismsa/cardTypes/assetInformationSystem", "", ismsa_tstrfoveralllist).
ismsa_rfCard(ismsa_tstrfdata, "ismsa/cardTypes/assetData", "", ismsa_tstrfoveralllist).
ismsa_rfCard(ismsa_tstrfrisks, "ismsa/cardTypes/riskRegister", "ismsa_register_risks", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfrisk, "ismsa/cardTypes/risk", "", ismsa_tstrfrisks).
ismsa_rfCard(ismsa_tstrflinked, "ismsa/cardTypes/risk", "", ismsa_tstrfrisks).
ismsa_rfCard(ismsa_tstrfclosed, "ismsa/cardTypes/risk", "", ismsa_tstrfrisks).
ismsa_rfCard(ismsa_tstrfoutside, "ismsa/cardTypes/risk", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfnodate, "ismsa/cardTypes/improvement", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfdated, "ismsa/cardTypes/improvement", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfdone, "ismsa/cardTypes/improvement", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfidea, "ismsa/cardTypes/improvement", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrflate, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrffuture, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfverify, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).

projectCard(Card) :- ismsa_rfCard(Card, _, _, _).
card(Card) :- ismsa_rfCard(Card, _, _, _).
field(Card, "cardType", CardType) :- ismsa_rfCard(Card, CardType, _, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_rfCard(Card, _, Identifier, _), Identifier != "".
parent(Card, Parent) :- ismsa_rfCard(Card, _, _, Parent), Parent != "".

% Criticality

field(ismsa_tstrfalllist, "ismsa/fieldTypes/assetCriticalityRequirement", "allRequired").
ismsa_disableAssetControl(ismsa_tstrfalldisabled).

ismsa_rfField(1, "ismsa/fieldTypes/assetConfidentiality").
ismsa_rfField(2, "ismsa/fieldTypes/assetIntegrity").
ismsa_rfField(3, "ismsa/fieldTypes/assetAvailability").
ismsa_rfField(4, "ismsa/fieldTypes/assetHse").
ismsa_rfField(5, "ismsa/fieldTypes/assetCompliance").

field(ismsa_tstrfallset, Field, "N/A") :- ismsa_rfField(_, Field).

ismsa_rfExpected(ismsa_tstrfallsystem, Field) :- ismsa_rfField(_, Field).
ismsa_rfExpected(ismsa_tstrfdata, Field) :- ismsa_rfField(N, Field), N <= 3.

ismsa_rfAsset(ismsa_tstrfallsystem; ismsa_tstrfallset; ismsa_tstrfallai; ismsa_tstrfalldisabled; ismsa_tstrfsystem; ismsa_tstrfdata).

result(("FAIL criticality is not required", Asset, Field)) :-
    ismsa_rfExpected(Asset, Field),
    not policyCheckFailure(Asset, "ISMS", _, _, Field).

result(("FAIL criticality is required", Asset, Field)) :-
    ismsa_rfAsset(Asset),
    ismsa_rfField(_, Field),
    not ismsa_rfExpected(Asset, Field),
    policyCheckFailure(Asset, "ISMS", _, _, Field).

% The overall criticality is required in both programmes

result(("FAIL overall criticality is not required", Asset)) :-
    Asset = (ismsa_tstrfallsystem; ismsa_tstrfallai; ismsa_tstrfsystem; ismsa_tstrfdata),
    not policyCheckFailure(Asset, "ISMS", _, _, "ismsa/fieldTypes/assetCriticalityForOperations").

% The due date of a nonconformity

field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity") :-
    Card = (ismsa_tstrfnodate; ismsa_tstrfdated; ismsa_tstrfdone).
field(ismsa_tstrfidea, "ismsa/fieldTypes/improvementKind", "observation").
field(ismsa_tstrfdated, "base/fieldTypes/dueDate", "2999-12-31").
field(ismsa_tstrfdone, "workflowState", "Closed").

result("FAIL a nonconformity without a due date passes") :-
    not policyCheckFailure(ismsa_tstrfnodate, "Improvement", "'Due date' is a required field", _, "base/fieldTypes/dueDate").

result(("FAIL a due date is required", Card)) :-
    Card = (ismsa_tstrfdated; ismsa_tstrfdone; ismsa_tstrfidea),
    policyCheckFailure(Card, "Improvement", "'Due date' is a required field", _, _).

% A risk without an asset

field(ismsa_tstrfclosed, "workflowStateCategory", "closed").
link(ismsa_tstrfsystem, ismsa_tstrflinked, "ismsa/linkTypes/presentsRisk").

% A risk in a Risks list outside a programme, as in a security project, and a risk in a list of
% another kind

ismsa_rfCard(ismsa_tstrfprojectrisks, "ismsa/cardTypes/riskRegister", "", "").
ismsa_rfCard(ismsa_tstrfprojectrisk, "ismsa/cardTypes/risk", "", ismsa_tstrfprojectrisks).
ismsa_rfCard(ismsa_tstrfotherlist, "ismsa/cardTypes/register", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfotherrisk, "ismsa/cardTypes/risk", "", ismsa_tstrfotherlist).

result("FAIL a risk without an asset has no notification") :-
    not notification(ismsa_tstrfrisk, "ISMS", "No asset is linked to this risk", _).

result(("FAIL a risk has the notification of a missing asset", Risk)) :-
    Risk = (ismsa_tstrflinked; ismsa_tstrfclosed; ismsa_tstrfoutside; ismsa_tstrfprojectrisk; ismsa_tstrfotherrisk),
    notification(Risk, "ISMS", "No asset is linked to this risk", _).

% The target date of a control

field(ismsa_tstrflate, "base/fieldTypes/dueDate", "2020-01-31").
field(ismsa_tstrffuture, "base/fieldTypes/dueDate", "2999-12-31").
field(ismsa_tstrfverify, "base/fieldTypes/dueDate", "2020-01-31").
field(ismsa_tstrfverify, "workflowStateCategory", "closed").

result("FAIL an overdue control passes") :-
    not policyCheckFailure(ismsa_tstrflate, "ISMS", "The target date has passed", _, "base/fieldTypes/dueDate").

% The user sets the Status before the transitions "Ready for verification" and "Not applicable", so
% a control with the Status "Implemented" or "N/A" is not overdue. A task with a due date in the past
% is not a control.

ismsa_rfCard(ismsa_tstrfimplemented, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfnotapplicable, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrfplanned, "ismsa/cardTypes/control", "", ismsa_tstrfoverall).
ismsa_rfCard(ismsa_tstrftask, "base/cardTypes/task", "", ismsa_tstrfoverall).

field(Card, "base/fieldTypes/dueDate", "2020-01-31") :-
    Card = (ismsa_tstrfimplemented; ismsa_tstrfnotapplicable; ismsa_tstrfplanned; ismsa_tstrftask).
field(ismsa_tstrfimplemented, "ismsa/fieldTypes/controlStatus", "implemented").
field(ismsa_tstrfnotapplicable, "ismsa/fieldTypes/controlStatus", "notApplicable").
field(ismsa_tstrfplanned, "ismsa/fieldTypes/controlStatus", "planned").

result("FAIL an overdue control that is planned passes") :-
    not ismsa_overdueControl(ismsa_tstrfplanned).

result(("FAIL a control is overdue", Control)) :-
    ismsa_overdueControl(Control),
    ismsa_rfCard(Control, _, _, _),
    Control != ismsa_tstrflate,
    Control != ismsa_tstrfplanned.

% A risk evaluation of a critical asset
%
% ismsa_rfEvaluation(Asset, CardType, Criticality, RiskEvaluationNeeded, State)

ismsa_rfEvaluation(ismsa_tstrfhigh, "ismsa/cardTypes/assetSupplier", "high", "no", "Active").
ismsa_rfEvaluation(ismsa_tstrfhighai, "ismsa/cardTypes/aiAsset", "high", "no", "Active").
ismsa_rfEvaluation(ismsa_tstrfhighyes, "ismsa/cardTypes/assetSupplier", "high", "yes", "Active").
ismsa_rfEvaluation(ismsa_tstrfmedium, "ismsa/cardTypes/assetSupplier", "medium", "no", "Active").
ismsa_rfEvaluation(ismsa_tstrfinactive, "ismsa/cardTypes/assetSupplier", "high", "no", "Inactive").
ismsa_rfEvaluation(ismsa_tstrfhighoff, "ismsa/cardTypes/assetSupplier", "high", "no", "Active").
ismsa_rfEvaluation(ismsa_tstrfhighrisk, "ismsa/cardTypes/aiAsset", "high", "no", "Active").
ismsa_rfCard(Asset, CardType, "", ismsa_tstrfoveralllist) :- ismsa_rfEvaluation(Asset, CardType, _, _, _).
field(Asset, "ismsa/fieldTypes/assetCriticalityForOperations", Value) :- ismsa_rfEvaluation(Asset, _, Value, _, _).
field(Asset, "ismsa/fieldTypes/assetRiskEvaluationNeeded", Value) :- ismsa_rfEvaluation(Asset, _, _, Value, _).
field(Asset, "workflowState", State) :- ismsa_rfEvaluation(Asset, _, _, _, State).
field(ismsa_tstrfhighrisk, "ismsa/fieldTypes/assetAiRiskCategory", "highRisk").
ismsa_disableAssetControl(ismsa_tstrfhighoff).

ismsa_rfEvaluationExpected(ismsa_tstrfhigh; ismsa_tstrfhighai).

result(("FAIL a critical asset has no notification of the risk evaluation", Asset)) :-
    ismsa_rfEvaluationExpected(Asset),
    not notification(Asset, "ISMS", "A critical asset needs a risk evaluation", _).

result(("FAIL an asset has the notification of the risk evaluation", Asset)) :-
    ismsa_rfEvaluation(Asset, _, _, _, _),
    not ismsa_rfEvaluationExpected(Asset),
    notification(Asset, "ISMS", "A critical asset needs a risk evaluation", _).
