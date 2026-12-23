% Run with: cyberismo calc run tests/incident-times.lp
%
% Assertion tests for the time fields of an incident (2026-12-21, review of Suvi). The incident
% management process starts the reporting deadlines from Reportable at, and needs Detected at.
% Start date and time is optional.
%
% Fixtures: incident I1 (ismsa_58k57ll6) has no times. Incident T1 (ismsa_g2wg4xwu) has Detected at and
% Reportable at, and no Start date and time.

ismsa_testDetectedCheck(Card) :-
    base_policyCheckFailure(Card, _, "Detected at is a required field", _).

result(("FAIL an incident without Detected at has no failure", ismsa_58k57ll6)) :-
    not ismsa_testDetectedCheck(ismsa_58k57ll6).

result(("FAIL an incident with Detected at has a failure", ismsa_g2wg4xwu)) :-
    ismsa_testDetectedCheck(ismsa_g2wg4xwu).

result(("FAIL Start date and time is still required", Card)) :-
    base_policyCheckFailure(Card, _, "Start date and time is a required field", _).

result(("FAIL incident T1 has a failure", Title)) :-
    base_policyCheckFailure(ismsa_g2wg4xwu, _, Title, _).

% A closed incident does not need Detected at, because it cannot be edited without "Reopen".
% The closed incident ismsa_nxldwnsz has no Detected at.

result(("FAIL a closed incident fails Detected at", ismsa_nxldwnsz)) :-
    ismsa_testDetectedCheck(ismsa_nxldwnsz).

result("FAIL the closed incident fixture is not closed") :-
    not field(ismsa_nxldwnsz, "workflowStateCategory", "closed").
