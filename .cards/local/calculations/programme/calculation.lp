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
% through a link. Among the links, the nearest one wins: the link of the card
% itself, or else the link of the closest card above it that has one. A card with
% links to several programmes is a conflict: it gets a policy check failure, and
% neither it nor the cards inside it get a programme through those links.
%
% Use ismsa_programmeOf, and not ismsa_closestHome, in rules that connect a card
% of a project to the programme, for example a central control that implements a
% requirement of the project. Rules that connect the cards of one programme to
% each other keep ismsa_closestHome.
%

ismsa_programmeOf(Card, Home) :-
  ismsa_closestHome(Card, Home).

ismsa_governedLink(Source, Home) :-
  link(Source, Home, "ismsa/linkTypes/governedBy"),
  base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

ismsa_governedSource(Source) :-
  ismsa_governedLink(Source, _).

ismsa_governedLinkConflict(Source) :-
  ismsa_governedLink(Source, Home),
  ismsa_governedLink(Source, Other),
  Home != Other.

% ismsa_governedBySource(Card, Source): Source is Card itself or a card above it,
% and Source has a "governed by" link.

ismsa_governedBySource(Source, Source) :-
  ismsa_governedSource(Source).

ismsa_governedBySource(Card, Source) :-
  ismsa_governedSource(Source),
  ancestor(Card, Source).

% A source is not the nearest when another source is between it and the card.

ismsa_governedBySourceHidden(Card, Source) :-
  ismsa_governedBySource(Card, Source),
  ismsa_governedBySource(Card, Nearer),
  ancestor(Nearer, Source).

ismsa_programmeOf(Card, Home) :-
  ismsa_governedBySource(Card, Source),
  not ismsa_governedBySourceHidden(Card, Source),
  not ismsa_governedLinkConflict(Source),
  ismsa_governedLink(Source, Home),
  not ismsa_closestHome(Card, _).

policyCheckFailure(
  Source,
  "Governance programme",
  "Several governance programmes linked",
  "The card is linked to several governance programmes with 'governed by'. A card can have only one governance programme. Remove the links that are not right."
) :-
  ismsa_governedLinkConflict(Source).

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
