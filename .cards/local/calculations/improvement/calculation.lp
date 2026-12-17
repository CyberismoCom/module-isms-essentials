%
% Improvements (E20-D20)
%
% The list "Improvements" (identifier "ismsa_register_improvements") holds the nonconformities,
% the observations, and the improvement ideas of a governance programme
% (ismsa/cardTypes/improvement). They come from audits, incidents, reviews, tests, and other
% sources. A nonconformity also has the steps of ISO/IEC 27001 clause 10.2: the immediate
% correction, the root cause, the corrective action, and the effectiveness review.
%
% The list is the planned evidence of the activity "Handle nonconformities and improvements"
% (ismsa/calculations/homeLibraries). The list has an assessment, so that the activity can read
% it as it reads the assessment of a document or a review.
%

% ismsa_improvementList(List): the card is a list "Improvements".

ismsa_improvementList(List) :-
    base_projectCardType(List, "ismsa/cardTypes/register"),
    field(List, "base/fieldTypes/identifier", "ismsa_register_improvements").

% ismsa_improvementListItem(List, Card): the improvement Card is in the list List.

ismsa_improvementListItem(List, Card) :-
    ismsa_improvementList(List),
    parent(Card, List),
    base_projectCardType(Card, "ismsa/cardTypes/improvement").

% ismsa_overdueNonconformity(Card): the nonconformity is not closed, and its due date has passed.

ismsa_overdueNonconformity(Card) :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity"),
    not field(Card, "workflowState", "Closed"),
    field(Card, "base/fieldTypes/dueDate", DueDate),
    @daysSince(DueDate) > 0.

policyCheckFailure(
    Card,
    "Improvement",
    "Nonconformity open after its due date",
    "The nonconformity is not closed, and its due date has passed. Complete the actions, or agree on a new due date.",
    "base/fieldTypes/dueDate"
) :-
    ismsa_overdueNonconformity(Card).

% A nonconformity is closed only after the review of the effectiveness of its corrective action
% (ISO/IEC 27001 clause 10.2 d).

transitionDenied(Card, "Close", "To close a nonconformity, record the effectiveness review first. Fill in the field 'Effectiveness review'.") :-
    base_projectCardType(Card, "ismsa/cardTypes/improvement"),
    field(Card, "ismsa/fieldTypes/improvementKind", "nonconformity"),
    not field(Card, "ismsa/fieldTypes/effectivenessReview", _).

%
% The assessment of the list
%
% ismsa_improvementListAssessment(List, Assessment, Explanation): the list is "notOk" when a
% nonconformity in it is open after its due date, "ok" when it has improvements and none of
% them is overdue, and "open" when it has no improvements yet.
%

ismsa_improvementListAssessment(List, "notOk", "A nonconformity in the list is open after its due date") :-
    ismsa_improvementListItem(List, Card),
    ismsa_overdueNonconformity(Card).

ismsa_improvementListAssessment(List, "ok", "The list has improvements, and no nonconformity is open after its due date") :-
    ismsa_improvementListItem(List, _),
    not ismsa_overdueNonconformity(Card) : ismsa_improvementListItem(List, Card).

ismsa_improvementListAssessment(List, "open", "The list has no improvements yet") :-
    ismsa_improvementList(List),
    not ismsa_improvementListItem(List, _).

field(List, "base/fieldTypes/assessment", Assessment) :-
    ismsa_improvementListAssessment(List, Assessment, _).

field(List, "base/fieldTypes/assessmentExplanation", Explanation) :-
    ismsa_improvementListAssessment(List, _, Explanation).

% The status block of the activity tells what to do next (ismsa/calculations/activityStatus).

ismsa_evidenceNextAction(List, "Record the nonconformities, the observations, and the improvement ideas in the list.") :-
    ismsa_improvementListAssessment(List, "open", _).

ismsa_evidenceNextAction(List, "Complete the actions of the nonconformities that are open after their due date.") :-
    ismsa_improvementListAssessment(List, "notOk", _).
