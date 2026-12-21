% Run with: cyberismo calc run tests/control-implementation.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% The links from the activities to the Annex A controls (ismsa/calculations/controlImplementation).
% The test adds the cards below as facts. They are not in the project. Each case fails when its
% condition is removed from the rules.

ismsa_ciCard(ismsa_tstcihome, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_ciCard(ismsa_tstciact, "ismsa/cardTypes/internalControl", "ismsa_control_notify-about-vulnerabilities-and-incidents").
ismsa_ciCard(ismsa_tstcictl, "ismsa/cardTypes/control", "ismsa_iso27001-annex-a_5-24").
ismsa_ciCard(ismsa_tstciassets, "ismsa/cardTypes/internalControl", "ismsa_control_manage-assets").
ismsa_ciCard(ismsa_tstcinotimpl, "ismsa/cardTypes/control", "ismsa_iso27001-annex-a_7-1").
ismsa_ciCard(ismsa_tstcihome2, "ismsa/cardTypes/moduleHome", "ismsa_home").
ismsa_ciCard(ismsa_tstciact2, "ismsa/cardTypes/internalControl", "ismsa_control_exercise-incident-response").
ismsa_ciCard(ismsa_tstcitask, "base/cardTypes/task", "ismsa_control_exercise-incident-response").

projectCard(Card) :- ismsa_ciCard(Card, _, _).
field(Card, "cardType", CardType) :- ismsa_ciCard(Card, CardType, _).
field(Card, "base/fieldTypes/identifier", Identifier) :- ismsa_ciCard(Card, _, Identifier).

parent(ismsa_tstciact, ismsa_tstcihome).
parent(ismsa_tstcictl, ismsa_tstcihome).
parent(ismsa_tstciassets, ismsa_tstcihome).
parent(ismsa_tstcinotimpl, ismsa_tstcihome).
parent(ismsa_tstcitask, ismsa_tstcihome).
parent(ismsa_tstciact2, ismsa_tstcihome2).

% The activity of the same programme implements 5.24.

result("FAIL the incident activity does not implement 5.24") :-
    not link(ismsa_tstciact, ismsa_tstcictl, "ismsa/linkTypes/implements").

% "Manage the assets" is in the same programme, but it does not implement 5.24.

result("FAIL an activity that does not implement 5.24 is linked to it") :-
    link(ismsa_tstciassets, ismsa_tstcictl, "ismsa/linkTypes/implements").

% The incident exercise also implements 5.24, but it is in another programme.

result("FAIL an activity of another programme implements 5.24") :-
    link(ismsa_tstciact2, ismsa_tstcictl, "ismsa/linkTypes/implements").

% Only activities implement controls, not other cards with the identifier of an activity.

result("FAIL a task implements 5.24") :-
    link(ismsa_tstcitask, ismsa_tstcictl, "ismsa/linkTypes/implements").

% No activity implements 7.1, so the control has no link.

result("FAIL 7.1 has an activity") :-
    ismsa_annexAControlActivity(ismsa_tstcinotimpl, _).

% Each fact names an Annex A control and an activity of ismsa that exist as templates.

ismsa_ciTemplateIdentifier(Identifier) :-
    templateCard(Template),
    field(Template, "base/fieldTypes/identifier", Identifier).

result(("FAIL no template has the control", Control)) :-
    ismsa_controlImplementation(Control, _),
    not ismsa_ciTemplateIdentifier(Control).

result(("FAIL no template has the activity", Activity)) :-
    ismsa_controlImplementation(_, Activity),
    not ismsa_ciTemplateIdentifier(Activity).

% The module has 63 facts. A change in the count is either a new mapping or a lost one, and the
% references of the activities must show it.

result(("FAIL the count of the Annex A mappings changed", N)) :-
    N = #count { Control, Activity : ismsa_controlImplementation(Control, Activity) },
    N != 63.
