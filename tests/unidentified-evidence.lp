% Run with: cyberismo calc run tests/unidentified-evidence.lp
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

projectCard(ismsa_tstnoid; ismsa_tstnoidl1; ismsa_tstarchived; ismsa_tstnotemplate; ismsa_tstpage;
    ismsa_tstnotmissing; ismsa_tstwithid).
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

result("FAIL the card of another programme is found") :-
    ismsa_activityUnidentifiedEvidence(ismsa_8xhe1nv1, _, ismsa_tstnoidl1).

result("FAIL the card of L1 is not found in L1") :-
    ismsa_tstIdentifier(Identifier),
    not ismsa_activityUnidentifiedEvidence(ismsa_t9byp5bg, Identifier, ismsa_tstnoidl1).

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

ismsa_tstAdded(ismsa_tstnoid; ismsa_tstnoidl1).

result(("FAIL fixture missing", Card)) :-
    Card = (ismsa_ci61mi74; ismsa_t9byp5bg; ismsa_8xhe1nv1),
    not base_projectCardType(Card, _).
