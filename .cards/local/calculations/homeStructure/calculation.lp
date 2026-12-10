%
% Structure of a governance programme with area pages (E20 step 5)
%
% In a programme with area pages (ismsa_homeHasAreaPages in ismsa/calculations/homeSteps),
% the cards follow the areas of work, as the cards of secdeva follow the phases:
%
% - each activity of a step is under the page of its area
% - the planned evidence of an activity is under the activity
%   (ismsa_evidenceTarget in ismsa/calculations/centralControls)
% - the list "Documents" shows the current documents of the whole programme, wherever they are
% - the list "Security reviews" is not needed, because the reviews are under their activities.
%
% The tree hides the activities on the area pages (ismsa/calculations/activityStatus), so it
% hides their evidence too. An activity that is in no step, for example an activity of another
% module, stays in the list "Activities", and its evidence goes under it.
%
% A programme that is older than the area pages keeps its structure until the button of the
% dashboard adds the pages (ismsa/reports/homeDashboard). The button also moves the cards.
%

%
% Cards to move
%
% ismsa_homeActivityMove(Home, Control, Page): the activity Control of a step is not under the
% page Page of its area. The button of the dashboard and the buttons of the libraries
% (ismsa/reports/installLibraries) move it there. A library creates its activities in the list
% "Activities", because one library can have activities of more than one area.
%

ismsa_homeActivityMove(Home, Control, Page) :-
    ismsa_newHome(Home),
    ismsa_homeStepControl(Home, Group, _, Control),
    ismsa_homeArea(Group, Area, _, _),
    ismsa_homeAreaPageCard(Home, Area, Page),
    not parent(Control, Page).

% ismsa_homeEvidenceMove(Home, Evidence, Activity): the planned evidence Evidence is not under
% the activity Activity that owns it. Only the evidence that the identifiers link to an activity
% moves (ismsa_centralEvidence). Other documents stay where they are. Earlier evidence, for
% example an old review, moves too, so that all the records of an activity are under it.

ismsa_homeEvidenceMove(Home, Evidence, Activity) :-
    ismsa_newHome(Home),
    ismsa_homeHasAreaPages(Home),
    link(Evidence, Control, "ismsa/linkTypes/evidences"),
    ismsa_closestHome(Control, Home),
    field(Control, "base/fieldTypes/identifier", ControlIdentifier),
    field(Evidence, "base/fieldTypes/identifier", EvidenceIdentifier),
    ismsa_centralEvidence(ControlIdentifier, EvidenceIdentifier, _),
    ismsa_evidenceTarget(Control, EvidenceIdentifier, Activity),
    base_projectCardType(Activity, "ismsa/cardTypes/internalControl"),
    not parent(Evidence, Activity).

ismsa_homeHasCardsToMove(Home) :-
    ismsa_homeActivityMove(Home, _, _).

ismsa_homeHasCardsToMove(Home) :-
    ismsa_homeEvidenceMove(Home, _, _).

%
% The list "Documents"
%
% ismsa_homeDocumentList(Home, Register): the list "Documents" of a programme with area pages.
% It shows the current documents of the programme (ismsa_homeCurrentDocument), and its
% progress counts them, wherever they are in the programme. The rules of
% ismsa/calculations/processProgress do not cover this list.
%

ismsa_homeDocumentList(Home, Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_processes"),
    ismsa_closestHome(Register, Home),
    ismsa_newHome(Home),
    ismsa_homeHasAreaPages(Home).

ismsa_homeCurrentDocument(Home, Document) :-
    ismsa_homeDocumentList(Home, _),
    base_projectCardType(Document, "base/cardTypes/controlledDocument"),
    ismsa_closestHome(Document, Home),
    not field(Document, "workflowState", "Archived").

field(Register, "base/fieldTypes/progress", (100 * Ok + 60 * Reviewed) / Total) :-
    ismsa_homeDocumentList(Home, Register),
    Total = #count { Document : ismsa_homeCurrentDocument(Home, Document) },
    Total > 0,
    Ok = #count {
        Document :
            ismsa_homeCurrentDocument(Home, Document),
            field(Document, "workflowState", "Approved")
    },
    Reviewed = #count {
        Document :
            ismsa_homeCurrentDocument(Home, Document),
            field(Document, "workflowState", "Reviewed")
    }.

%
% The list "Security reviews"
%
% New programmes do not have the list. In an older programme the button of the dashboard moves
% the reviews to their activities. The tree then hides the list, when it holds only lists, for
% example the empty lists of earlier years.
%

ismsa_homeSecurityReviewsInUse(Register) :-
    ancestor(Card, Register),
    not base_projectCardType(Card, "ismsa/cardTypes/register").

hiddenInTreeView(Register) :-
    field(Register, "base/fieldTypes/identifier", "ismsa_register_security-reviews"),
    ismsa_closestHome(Register, Home),
    ismsa_newHome(Home),
    ismsa_homeHasAreaPages(Home),
    not ismsa_homeSecurityReviewsInUse(Register).
