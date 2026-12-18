% Run with: cyberismo calc run "$(tests/lib/with-report-queries.sh tests/unidentified-evidence.lp activityStatus:ismsa_8xhe1nv1 areaPage:ismsa_f2z31xqc)"
% The test passes when "results" is empty and "error" is null. Each result is one failure.
% The rules are in ismsa/calculations/activityStatus (E20-D34, N2). A document made from the template of
% a piece of planned evidence without its identifier, for example a Statement of Applicability made
% before the template had the identifier, is not the evidence. While the activity misses the
% evidence, the card has a notification, and the status block points to the card in place of the
% button. tests/iso27001-library.lp of ismsb covers the Statement of Applicability.
%
% The cards below are not in the project. The test adds them under the area card Risks of Test home
% N1 (ismsa_ci61mi74), and under the activity "Manage information security risks" of Test home L1
% (ismsa_t9byp5bg). In both programmes, the activity "Manage information security risks" misses the
% risk management process. The template card of the process is ismsa_v89sat0n.
%
% - ismsa_tstnoid: made from the template, without the identifier. It is in N1.
% - ismsa_tstnoidl1: the same in L1.
% - ismsa_tstarchived: made from the template, without the identifier, and archived.
% - ismsa_tstnotemplate: a document without the identifier, not made from a template.
% - ismsa_tstpage: a page made from the template, without the identifier. It is not a document.
% - ismsa_tstnotmissing: made from the template of the asset management process (ismsa_dqfyhzop),
%   without the identifier, in N1. The activity "Manage the assets of the organisation"
%   (ismsa_lfrehnrd) of N1 has the process, so the card makes no notification.
% - ismsa_tstwithid: made from the template of the asset management process, with the identifier.
% - ismsa_tstnotneeded: made from the template of the continuity and recovery plan (ismsa_f3qdewam),
%   without the identifier, under the activity ismsa_9q27jyvd. The activity misses the plan, but it is
%   "Not needed", so the card makes no notification.
% - ismsa_tstnoidops: made from the template of the incident management process (ismsa_8z53bfay),
%   without the identifier, under the area card Operations (ismsa_f2z31xqc) of Test home S5. The
%   activity "Notify about vulnerabilities and incidents" (ismsa_kw2h7vr9) misses only the process.
%
% The test also loads the queries of two reports (tests/lib/with-report-queries.sh): the status
% block of the activity ismsa_8xhe1nv1 (activityStatus), and the area card Operations of S5
% (areaPage). The button of the evidence must not be in the main group of buttons of the status
% block, and the area card must have no button for it. "cyberismo report" renders the buttons as
% empty lines, so the render tests do not see them.

projectCard(ismsa_tstnoid; ismsa_tstnoidl1; ismsa_tstarchived; ismsa_tstnotemplate; ismsa_tstpage;
    ismsa_tstnotmissing; ismsa_tstwithid; ismsa_tstnotneeded; ismsa_tstnoidops).
field(ismsa_tstnoidops, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstnoidops, "templateCardKey", ismsa_8z53bfay).
parent(ismsa_tstnoidops, ismsa_f2z31xqc).
field(ismsa_tstnotneeded, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstnotneeded, "templateCardKey", ismsa_f3qdewam).
parent(ismsa_tstnotneeded, ismsa_9q27jyvd).
field(ismsa_tstpage, "cardType", "base/cardTypes/page").
field(ismsa_tstpage, "templateCardKey", ismsa_v89sat0n).
parent(ismsa_tstpage, ismsa_ci61mi74).
field(ismsa_tstnotmissing, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstnotmissing, "templateCardKey", ismsa_dqfyhzop).
parent(ismsa_tstnotmissing, ismsa_ci61mi74).
field(ismsa_tstwithid, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstwithid, "templateCardKey", ismsa_dqfyhzop).
field(ismsa_tstwithid, "base/fieldTypes/identifier", "ismsa_document_asset-management-process").
parent(ismsa_tstwithid, ismsa_ci61mi74).
field(ismsa_tstnoid, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstnoid, "templateCardKey", ismsa_v89sat0n).
field(ismsa_tstnoid, "workflowState", "Draft").
parent(ismsa_tstnoid, ismsa_ci61mi74).
field(ismsa_tstnoidl1, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstnoidl1, "templateCardKey", ismsa_v89sat0n).
parent(ismsa_tstnoidl1, ismsa_t9byp5bg).
field(ismsa_tstarchived, "cardType", "base/cardTypes/controlledDocument").
field(ismsa_tstarchived, "templateCardKey", ismsa_v89sat0n).
field(ismsa_tstarchived, "workflowState", "Archived").
parent(ismsa_tstarchived, ismsa_ci61mi74).
field(ismsa_tstnotemplate, "cardType", "base/cardTypes/controlledDocument").
parent(ismsa_tstnotemplate, ismsa_ci61mi74).

ismsa_tstIdentifier("ismsa_document_risk-management-process").

result("FAIL fixture: the risk activity of N1 does not miss the process") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_activityMissingEvidence(ismsa_8xhe1nv1, Identifier, _).

result("FAIL a card from the template without the identifier is not found") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_activityUnidentifiedEvidence(ismsa_8xhe1nv1, Identifier, ismsa_tstnoid).

result("FAIL a card from the template without the identifier has no notification") :-
    not notification(ismsa_tstnoid, "ISMS", "This card is not the evidence of its activity", _).

% The notification gives the identifier in quotes, so that the reader sees where it ends.

result("FAIL the notification does not give the identifier in quotes") :-
    ismsa_tstIdentifier(Identifier),
    field(ismsa_8xhe1nv1, "title", Title),
    not notification(ismsa_tstnoid, "ISMS", "This card is not the evidence of its activity",
        @concatenate("This card is made from the template of the evidence of the activity \"", Title,
            "\", but it has no identifier, so the activity does not count it. If this card is the evidence, click Show more, and set the field Identifier to \"",
            Identifier, "\". If this card is another document made from the same template, it needs no identifier.")).

result("FAIL the card of another programme is found") :-
    ismsa_activityUnidentifiedEvidence(ismsa_8xhe1nv1, _, ismsa_tstnoidl1).

result("FAIL the card of L1 is not found in L1") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_activityUnidentifiedEvidence(ismsa_t9byp5bg, Identifier, ismsa_tstnoidl1).

result("FAIL fixture: the activity that is not needed does not miss the plan") :-
    not ismsa_activityMissingEvidence(ismsa_9q27jyvd, "ismsa_document_continuity-and-recovery-plan", _).

result("FAIL fixture: the activity ismsa_9q27jyvd is not in the state Not needed") :-
    not field(ismsa_9q27jyvd, "workflowState", "Not needed").

result("FAIL fixture: the card under the activity that is not needed is not without its identifier") :-
    not ismsa_documentWithoutTemplateIdentifier(ismsa_tstnotneeded, "ismsa_document_continuity-and-recovery-plan").

result("FAIL a card of an activity that is not needed is found") :-
    ismsa_activityUnidentifiedEvidence(_, _, ismsa_tstnotneeded).

result("FAIL a card of an activity that is not needed has the notification") :-
    notification(ismsa_tstnotneeded, "ISMS", "This card is not the evidence of its activity", _).

result("FAIL an archived card is found") :-
    ismsa_activityUnidentifiedEvidence(_, _, ismsa_tstarchived).

result("FAIL fixture: a document from the template of evidence that is not missing is not found") :-
    not ismsa_documentWithoutTemplateIdentifier(ismsa_tstnotmissing, "ismsa_document_asset-management-process").

result("FAIL evidence that the activity has is unidentified evidence") :-
    ismsa_activityUnidentifiedEvidence(_, _, ismsa_tstnotmissing).

result("FAIL a document with the identifier of its template is without it") :-
    ismsa_documentWithoutTemplateIdentifier(ismsa_tstwithid, _).

result("FAIL a card that is not a document is found") :-
    ismsa_activityUnidentifiedEvidence(_, _, ismsa_tstpage).

result("FAIL a card that is not made from a template is found") :-
    ismsa_activityUnidentifiedEvidence(_, _, ismsa_tstnotemplate).

result(("FAIL a template card is found", Card)) :-
    ismsa_documentWithoutTemplateIdentifier(Card, _),
    field(Card, "container", "template").

% A card that is the evidence, or evidence that is not missing, does not make the notification. No
% card of the project content has it.

result(("FAIL a card of the project content has the notification", Card)) :-
    notification(Card, "ISMS", "This card is not the evidence of its activity", _),
    not ismsa_tstAdded(Card).

ismsa_tstAdded(ismsa_tstnoid; ismsa_tstnoidl1; ismsa_tstnoidops).

result(("FAIL fixture missing", Card)) :-
    Card = (ismsa_ci61mi74; ismsa_t9byp5bg; ismsa_8xhe1nv1; ismsa_9q27jyvd; ismsa_f2z31xqc; ismsa_kw2h7vr9),
    not base_projectCardType(Card, _).

%
% The buttons in the report queries
%

result("FAIL the report queries are not loaded: use the command on the first line") :-
    not ismsa_testQuerySelectAll("activityStatus");
    not ismsa_testQuerySelectAll("areaPage").

% The status block of ismsa_8xhe1nv1 lists ismsa_tstnoid, and has the button of the process only in
% the collapsible block "createAnyway".

result("FAIL the status block does not list the card without the identifier") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_testQueryChildResult("activityStatus", ("missing", Identifier), ismsa_tstnoid, "unidentified").

result("FAIL the status block has the button of the process in the main group") :-
    ismsa_tstIdentifier(Identifier),
    ismsa_testQueryChildResult("activityStatus", ismsa_8xhe1nv1, ("create", Identifier), "create").

result("FAIL the status block has no button of the process in the collapsible block") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_testQueryChildResult("activityStatus", ismsa_8xhe1nv1, ("createAnyway", Identifier), "createAnyway").

% The area card Operations of S5 says that ismsa_kw2h7vr9 has a card without the identifier, and
% has no button for the process.

ismsa_tstOpsIdentifier("ismsa_document_incident-management-process").

result("FAIL fixture: the area card does not list the missing process") :-
    ismsa_tstOpsIdentifier(Identifier),
    not ismsa_testQueryChildResult("areaPage", ismsa_kw2h7vr9, ("missing", ismsa_kw2h7vr9, Identifier), "missing").

result("FAIL fixture: the activity misses other evidence that has a button") :-
    ismsa_tstOpsIdentifier(Identifier),
    ismsa_activityMissingEvidence(ismsa_kw2h7vr9, Other, _),
    ismsa_activityCreate(ismsa_kw2h7vr9, Other, _, _, _),
    Other != Identifier.

result("FAIL the area card does not say that a card has no identifier") :-
    ismsa_tstOpsIdentifier(Identifier),
    not ismsa_testQueryResultField("areaPage", ("missing", ismsa_kw2h7vr9, Identifier), "unidentified", "true", _).

result("FAIL the area card has the template of the button of the process") :-
    ismsa_tstOpsIdentifier(Identifier),
    ismsa_testQueryResultFields("areaPage", ("missing", ismsa_kw2h7vr9, Identifier), "template", _, _, _, _, _, _, _, _).

result("FAIL the area card can create evidence for the activity") :-
    ismsa_testQueryResultField("areaPage", ismsa_kw2h7vr9, "canCreate", _, _).
