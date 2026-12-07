%
% The order of the registers of the ISMS home in the tree
%
% A button of a library creates its registers after the cards that the home already has. So
% the order in the tree would follow the order of the clicks. The buttons of the home card
% (the action macros in ismsa/reports/homeSetUp and ismsa/reports/installLibraries) also rank
% the registers, so that every home has the same order, whatever the libraries and the order
% of the clicks.
%
% The rules are only for the homes made from ismsa/templates/moduleHome2 (ismsa_newHome/1 in
% ismsa/calculations/homeControl).
%

%
% ismsa_homeRegisterOrder(Identifier, N): the place of a register among the cards directly
% under the home card. A register with a smaller N comes first. The order follows the old home
% template (ismsa/templates/moduleHome).
%
% An extension module can give a place to its own register with a fact of its own, for example
% ismsa_homeRegisterOrder("mymodule_register_audits", 85). A card under the home card that has
% no fact is not moved, and it keeps its place among the other cards.
%
% Use a place above 10. The first register of the order keeps its position in the tree, and the
% buttons move the other registers after it (see "The cards that stay" below). So the process
% register must be the first register of the order. For the same reason, one click does not
% always reach the order in a home that has no process register.
%

ismsa_homeRegisterOrder("ismsa_register_processes", 10).
ismsa_homeRegisterOrder("ismsa_register_assets", 20).
ismsa_homeRegisterOrder("ismsa_register_risks", 30).
ismsa_homeRegisterOrder("ismsa_register_central-controls", 40).
ismsa_homeRegisterOrder("ismsa_register_security-targets", 50).
ismsa_homeRegisterOrder("ismsa_register_security-reviews", 60).
ismsa_homeRegisterOrder("ismsa_register_isms-tasks", 70).
ismsa_homeRegisterOrder("ismsa_register_incidents", 80).
ismsa_homeRegisterOrder("ismsa_register_compliance", 90).

%
% ismsa_homeOrderCard(Home, Card, Key, Position): a card of the home that has a place.
% Key is its place in the order to reach, and Position is its place in the tree now. Both are
% different for every card of a home, and both are compared with "<". The card key breaks a
% tie, for example when two cards have the same identifier.
%

ismsa_homeOrderCard(Home, Card, (N, Card), (Rank, Card)) :-
    ismsa_newHome(Home),
    parent(Card, Home),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_homeRegisterOrder(Identifier, _),
    N = #min { M : ismsa_homeRegisterOrder(Identifier, M) },
    field(Card, "rank", Rank).

%
% The cards that stay
%
% A rank effect places one card right after another card, and the app applies the ranks of one
% program in an order that the program cannot choose. So a program must not rank a card after
% a card that it also moves. The rules below choose the cards that stay where they are: a
% longest row of cards that are already in the right order, counted from the first card of the
% order. The first card of the order always stays, because no effect places a card before
% another card. The other cards are moved.
%

ismsa_homeOrderFirst(Home, Card) :-
    ismsa_homeOrderCard(Home, Card, Key, _),
    Key = #min { K : ismsa_homeOrderCard(Home, _, K, _) }.

% ismsa_homeOrderRun(Home, Card, Length): a row of Length cards that are in the right order in
% the tree starts with the first card of the order and ends with Card. Other cards can be
% between the cards of the row.

ismsa_homeOrderRun(Home, Card, 1) :-
    ismsa_homeOrderFirst(Home, Card).

ismsa_homeOrderRun(Home, Card, Length + 1) :-
    ismsa_homeOrderRun(Home, Before, Length),
    ismsa_homeOrderCard(Home, Before, KeyBefore, PositionBefore),
    ismsa_homeOrderCard(Home, Card, Key, Position),
    PositionBefore < Position,
    KeyBefore < Key.

ismsa_homeOrderLongest(Home, Longest) :-
    ismsa_homeOrderFirst(Home, _),
    Longest = #max { Length : ismsa_homeOrderRun(Home, _, Length) }.

% ismsa_homeOrderStays(Home, Card, Index): the card is the card number Index of the chosen
% longest row. When several rows are as long, the row with the last cards in the tree is
% chosen, from its end to its start.

ismsa_homeOrderStays(Home, Card, Longest) :-
    ismsa_homeOrderLongest(Home, Longest),
    Position = #max { P : ismsa_homeOrderRun(Home, C, Longest), ismsa_homeOrderCard(Home, C, _, P) },
    ismsa_homeOrderCard(Home, Card, _, Position).

ismsa_homeOrderStays(Home, Before, Index - 1) :-
    ismsa_homeOrderStays(Home, Card, Index),
    Index > 1,
    ismsa_homeOrderCard(Home, Card, Key, Position),
    PositionBefore = #max { P : ismsa_homeOrderRun(Home, C, Index - 1), ismsa_homeOrderCard(Home, C, K, P), P < Position, K < Key },
    ismsa_homeOrderCard(Home, Before, _, PositionBefore).

ismsa_homeOrderInPlace(Home, Card) :-
    ismsa_homeOrderStays(Home, Card, _).

%
% The ranks of one program
%
% ismsa_homeRegisterRank(Home, Card, After): the button ranks Card right after After. Card is
% a card that is moved, and After is the card before it in the order to reach. The rank is
% given only when After stays. So each program ranks at most one card after each card that
% stays, and the result does not depend on the order of the ranks.
%
% A card whose card before it is also moved waits for the next program, which is solved after
% the ranks of this program. Each program puts at least one more card in place. The buttons
% run the program three times, with the creation of the missing parts. This is enough for a
% home whose registers were in this order before the click: the new registers go after the
% incident register and the compliance register, and the longest row of moved cards has two
% cards. A home with another order can need more programs. Then the click moves the registers
% nearer to the order, and the next click continues.
%

ismsa_homeOrderBefore(Home, Card, Before) :-
    ismsa_homeOrderCard(Home, Card, Key, _),
    KeyBefore = #max { K : ismsa_homeOrderCard(Home, _, K, _), K < Key },
    ismsa_homeOrderCard(Home, Before, KeyBefore, _).

ismsa_homeRegisterRank(Home, Card, After) :-
    ismsa_homeOrderBefore(Home, Card, After),
    ismsa_homeOrderInPlace(Home, After),
    not ismsa_homeOrderInPlace(Home, Card).
