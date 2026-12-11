%
% The governance programme of a card
%
% ismsa_programmeOf(Card, Home) says that the governance programme Home does the
% central work for Card. A card has a programme in two ways:
%
% 1. Card is inside the programme (ismsa_closestHome).
% 2. Card is, or is inside, a card that is linked to the programme with
%    ismsa/linkTypes/governedBy. For example a security project at the root of
%    the workspace. The link can be a calculated link: secdeva links a security
%    project to the only programme of the workspace.
%
% The tree wins: a card inside a programme does not get a second programme
% through a link. Use ismsa_programmeOf, and not ismsa_closestHome, in rules that
% connect a card of a project to the programme, for example a central control
% that implements a requirement of the project. Rules that connect the cards of
% one programme to each other keep ismsa_closestHome.
%

ismsa_programmeOf(Card, Home) :-
  ismsa_closestHome(Card, Home).

ismsa_governedCard(Source, Home) :-
  link(Source, Home, "ismsa/linkTypes/governedBy"),
  base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

ismsa_governedCard(Card, Home) :-
  ismsa_governedCard(Source, Home),
  ancestor(Card, Source).

ismsa_programmeOf(Card, Home) :-
  ismsa_governedCard(Card, Home),
  not ismsa_closestHome(Card, _).

%
% Organisation-level implementations
%
% ismsa_organisationImplementation(Identifier) says that the card with the
% identifier belongs to the governance programme and not to a project. The
% shared activities of ismsa (ismsa_centralEvidence) are organisation-level.
% Other modules can add facts for their own shared activities.
%

ismsa_organisationImplementation(ControlIdentifier) :-
  ismsa_centralEvidence(ControlIdentifier, _, _).

%
% A programme in another workspace
%
% ismsa_programmeExternal(Card) says that the governance programme of Card is in
% another workspace, so the organisation-level implementations of the
% requirements under Card are assessed there. The module that owns the card
% derives the fact, for example secdeva from the field "Governance programme" of
% a security project. A programme in this workspace wins: ismsa ignores the fact
% for a card that has a programme here.
%
% ismsa_externalImplementation(Requirement, Identifier) says that the
% organisation-level card with the identifier implements the requirement, and
% that the programme in another workspace assesses it. The module that maps the
% requirement derives the fact in place of ismsa_missingImplementation, for
% example secdeva/calculations/requirementMapping. ismsa decides the effect (see
% ismsa/calculations/assessedComplianceRequirement): the requirement is assessed
% on the rest of its implementation, and a requirement with nothing else is
% assessed in the other workspace as a whole.
%

ismsa_programmeExternalActive(Card) :-
  ismsa_programmeExternal(Card),
  not ismsa_programmeOf(Card, _).
