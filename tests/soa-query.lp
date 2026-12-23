% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/soa-query.lp statementOfApplicability:ismsa_tstsoadoc)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The query of the report ismsa/reports/statementOfApplicability puts the Annex A controls of the
% programme in one table, with the activities that implement them, and the own controls in a
% second table. An own control that the field "Statement of Applicability" leaves out is in
% neither table. The test adds the cards below as facts. They are not in the project.
%
% - ismsa_tstsoahome: a governance programme, with the statement ismsa_tstsoadoc.
% - ismsa_tstsoaannex: Annex A control 5.24, implemented by the activity ismsa_tstsoaact.
% - ismsa_tstsoaown: an own control that is kept.
% - ismsa_tstsoaleft: an own control that is left out.

ismsa_soaTestCard(ismsa_tstsoahome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_soaTestCard(ismsa_tstsoadoc, "ismsa/cardTypes/statementOfApplicability", "ismsa_document_statement-of-applicability").
ismsa_soaTestCard(ismsa_tstsoalist, "ismsa/cardTypes/register", "ismsa_register_controls").
ismsa_soaTestCard(ismsa_tstsoaact, "ismsa/cardTypes/internalControl", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_soaTestCard(ismsa_tstsoaannex, "ismsa/cardTypes/control", "ismsa_iso27001-annex-a_5-24").
ismsa_soaTestCard(ismsa_tstsoaown, "ismsa/cardTypes/control", "ismsa_test_own-control").
ismsa_soaTestCard(ismsa_tstsoaleft, "ismsa/cardTypes/control", "ismsa_test_left-out-control").

projectCard(Card) :- ismsa_soaTestCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_soaTestCard(Card, CardType, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_soaTestCard(Card, _, Identifier).
field(Card, "title", Identifier) :- ismsa_soaTestCard(Card, _, Identifier).

parent(ismsa_tstsoadoc, ismsa_tstsoahome).
parent(ismsa_tstsoalist, ismsa_tstsoahome).
parent(ismsa_tstsoaact, ismsa_tstsoahome).
parent(ismsa_tstsoaannex, ismsa_tstsoalist).
parent(ismsa_tstsoaown, ismsa_tstsoalist).
parent(ismsa_tstsoaleft, ismsa_tstsoalist).

field(ismsa_tstsoaannex, "ismsa/fieldTypes/controlOrigin", "iso27001y2022Control").
field(ismsa_tstsoaleft, "ismsa/fieldTypes/controlSoaScope", "leftOut").

ismsa_soaTestRow(Table, Control) :-
    ismsa_testQueryChildResult("statementOfApplicability", result, Control, Table).

result("FAIL the Annex A control is not in the Annex A table") :-
    not ismsa_soaTestRow("annexA", ismsa_tstsoaannex).

result("FAIL the Annex A control is in the table of own controls") :-
    ismsa_soaTestRow("own", ismsa_tstsoaannex).

result("FAIL the own control that is kept is not in the table of own controls") :-
    not ismsa_soaTestRow("own", ismsa_tstsoaown).

result(("FAIL the own control that is left out is in a table", Table)) :-
    ismsa_soaTestRow(Table, ismsa_tstsoaleft).

result("FAIL the Annex A control does not show its activity") :-
    not ismsa_testQueryResultField("statementOfApplicability", ("activity", ismsa_tstsoaannex, ismsa_tstsoaact), "activityKey", ismsa_tstsoaact, _).
