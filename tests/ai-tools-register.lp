%
% Tests for the notification of a register "AI tools" that is on the home card
% (ismsa/calculations/aiAssetControl)
%
% Run with: cyberismo calc run tests/ai-tools-register.lp
% The test passes when the result is empty.
%
% Test home L10 of the library tests has the register "AI tools" on the home card, and it has
% no asset register. The facts below give L10 a card with the identifier of the supporting
% assets, as the home has after the asset and risk management library is added. This is a
% separate file, because the facts change the library choice of L10 in tests/home-libraries.lp.
%

field(ismsa_attestsupportingassets, "base/fieldTypes/identifier", "ismsa_register_supporting-assets").
ismsa_closestHome(ismsa_attestsupportingassets, ismsa_85xta2fg).

% The registers "AI tools" of the test content: L10 has it on the home card, and L8 has it
% under the supporting assets.

ismsa_atRegister("L10", ismsa_l5nk8agy, ismsa_85xta2fg).
ismsa_atRegister("L8", ismsa_oljrz9p7, ismsa_8hglpfyw).

result(("FAIL test register not found", Id)) :-
    ismsa_atRegister(Id, Register, _),
    not field(Register, "base/fieldTypes/identifier", "ismsa_register_ai-tools").

result(("FAIL test register is not under the expected card", Id)) :-
    ismsa_atRegister(Id, Register, Parent),
    not parent(Register, Parent).

ismsa_atMove(Card) :-
    notification(Card, "ISMS", "Move this register to the supporting assets", _).

% The register on the home card has the notification, when the home has the supporting assets

result("FAIL register on the home card has no notification") :-
    not ismsa_atMove(ismsa_l5nk8agy).

% Only that register has the notification

result(("FAIL unexpected notification", Card)) :-
    ismsa_atMove(Card),
    Card != ismsa_l5nk8agy.
