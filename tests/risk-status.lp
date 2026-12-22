%* Assertion tests for the Assessment field of risks
(ismsa/calculations/riskStatus)

Run from the project root:

    cyberismo calc run tests/risk-status.lp

The tests pass when "results" is empty. Each result is one failed assertion.

The fixtures are facts in this file: one risk in each workflow state, with
and without a policy check failure. A risk without the initial likelihood
fails a required field check, so that is the failure of the fixtures.
*%

% ismsa_test_risk(Risk, State, Complete, Expected assessment)
% Complete is "yes" when the risk has all the required fields.

ismsa_test_risk(ismsa_test_ra_open, "Open", "yes", "notStarted").
ismsa_test_risk(ismsa_test_ra_openNew, "Open", "no", "notStarted").
ismsa_test_risk(ismsa_test_ra_analysed, "Analysed", "yes", "inProgress").
ismsa_test_risk(ismsa_test_ra_planned, "Treatment planned", "yes", "inProgress").
ismsa_test_risk(ismsa_test_ra_inProgress, "Treatment in progress", "yes", "inProgress").
ismsa_test_risk(ismsa_test_ra_complete, "Treatment complete", "yes", "ok").
ismsa_test_risk(ismsa_test_ra_monitoring, "Needs monitoring", "yes", "ok").
ismsa_test_risk(ismsa_test_ra_accepted, "Closed as accepted", "yes", "ok").
ismsa_test_risk(ismsa_test_ra_transferred, "Closed as transferred", "yes", "ok").
ismsa_test_risk(ismsa_test_ra_avoided, "Closed as avoided", "yes", "ok").
ismsa_test_risk(ismsa_test_ra_duplicate, "Closed as duplicate", "yes", "notApplicable").
ismsa_test_risk(ismsa_test_ra_notApplicable, "Closed as not applicable", "yes", "notApplicable").
ismsa_test_risk(ismsa_test_ra_analysedFails, "Analysed", "no", "notOk").
ismsa_test_risk(ismsa_test_ra_acceptedFails, "Closed as accepted", "no", "notOk").
ismsa_test_risk(ismsa_test_ra_duplicateFails, "Closed as duplicate", "no", "notApplicable").

projectCard(Risk) :- ismsa_test_risk(Risk, _, _, _).
field(Risk, "cardType", "ismsa/cardTypes/risk") :- ismsa_test_risk(Risk, _, _, _).
field(Risk, "workflowState", State) :- ismsa_test_risk(Risk, State, _, _).
field(Risk, "ismsa/fieldTypes/riskInitialLikelihood", "low") :- ismsa_test_risk(Risk, _, "yes", _).
field(Risk, "ismsa/fieldTypes/riskInitialImpact", "low") :- ismsa_test_risk(Risk, _, _, _).
field(Risk, "ismsa/fieldTypes/riskMitigationStrategy", "accept") :- ismsa_test_risk(Risk, _, _, _).

% The owner and the classification are required on every card, so each fixture has them.

field(Risk, "base/fieldTypes/owner", "test.owner@example.com") :- projectCard(Risk).
field(Risk, "base/fieldTypes/informationClassification", "internal") :- projectCard(Risk).

% A risk with an overridden assessment, with and without its own explanation

ismsa_test_override(ismsa_test_ra_overrideExplained, "yes").
ismsa_test_override(ismsa_test_ra_overrideUnexplained, "no").

projectCard(Risk) :- ismsa_test_override(Risk, _).
field(Risk, "cardType", "ismsa/cardTypes/risk") :- ismsa_test_override(Risk, _).
field(Risk, "workflowState", "Analysed") :- ismsa_test_override(Risk, _).
field(Risk, "ismsa/fieldTypes/riskInitialLikelihood", "low") :- ismsa_test_override(Risk, _).
field(Risk, "ismsa/fieldTypes/riskInitialImpact", "low") :- ismsa_test_override(Risk, _).
field(Risk, "ismsa/fieldTypes/riskMitigationStrategy", "accept") :- ismsa_test_override(Risk, _).
fieldOverride(Risk, "base/fieldTypes/assessment", "notApplicable") :- ismsa_test_override(Risk, _).
fieldOverride(Risk, "base/fieldTypes/assessmentExplanation", "Covered by the central risk register") :-
    ismsa_test_override(Risk, "yes").

% Assertions: one assessment and one explanation for each risk

ismsa_test_failure(Risk, "the risk does not have the expected assessment") :-
    ismsa_test_risk(Risk, _, _, Expected),
    not ismsa_riskStatus(Risk, Expected, _).

ismsa_test_failure(Risk, "the risk has more than one assessment") :-
    ismsa_riskStatus(Risk, A1, _),
    ismsa_riskStatus(Risk, A2, _),
    A1 != A2.

ismsa_test_failure(Risk, "the risk has no explanation") :-
    ismsa_test_risk(Risk, _, _, _),
    not field(Risk, "base/fieldTypes/assessmentExplanation", _).

ismsa_test_failure(Risk, "the field assessment does not match the calculation") :-
    ismsa_test_risk(Risk, _, _, Expected),
    not field(Risk, "base/fieldTypes/assessment", Expected).

ismsa_test_failure(State, "the workflow state has no assessment") :-
    ismsa_test_workflowState(State),
    not ismsa_riskState(State, _, _).

ismsa_test_workflowState(State) :- ismsa_test_risk(_, State, _, _).

% Assertions: the override

ismsa_test_overrideFails(Risk) :-
    policyCheckFailure(Risk, "ISMS", "Assessment explanation not given for overridden assessment", _, _).

ismsa_test_failure(Risk, "the overridden assessment without an explanation passes") :-
    ismsa_test_override(Risk, "no"),
    not ismsa_test_overrideFails(Risk).

ismsa_test_failure(Risk, "the overridden assessment with an explanation fails") :-
    ismsa_test_override(Risk, "yes"),
    ismsa_test_overrideFails(Risk).

ismsa_test_failure(Risk, "the overridden assessment has a calculated explanation") :-
    ismsa_test_override(Risk, _),
    fieldCalculated(Risk, "base/fieldTypes/assessmentExplanation", _).

result((Subject, Reason)) :- ismsa_test_failure(Subject, Reason).
