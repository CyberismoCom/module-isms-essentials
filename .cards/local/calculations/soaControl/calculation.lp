% The statement of applicability is a controlled document. Base applies its
% document control rules to it: approval, review tasks, field locks, and the
% policy checks of approved documents. See "Document control" in the base
% documentation.
base_controlledDocumentCardType("ismsa/cardTypes/statementOfApplicability").

% Fields of the statement of applicability itself

policyCheckFailure(Document, "Document control", "Scope statement is a required field", "Fill in the scope statement field." ):-
    base_projectCardType(Document, "ismsa/cardTypes/statementOfApplicability"),
    not field(Document, "ismsa/fieldTypes/soaScopeStatement", _).

policyCheckFailure(Document, "Document control", "Version is a required field", "Fill in the version field." ):-
    base_projectCardType(Document, "ismsa/cardTypes/statementOfApplicability"),
    not field(Document, "ismsa/fieldTypes/soaVersion", _).

% Base does not check archived documents, so these fields must be set before
% archiving. A draft can be archived without approval.
transitionDenied(Document, "Archive", "Fill in the scope statement field before archiving") :-
    base_projectCardType(Document, "ismsa/cardTypes/statementOfApplicability"),
    not field(Document, "ismsa/fieldTypes/soaScopeStatement", _).

transitionDenied(Document, "Archive", "Fill in the version field before archiving") :-
    base_projectCardType(Document, "ismsa/cardTypes/statementOfApplicability"),
    not field(Document, "ismsa/fieldTypes/soaVersion", _).
