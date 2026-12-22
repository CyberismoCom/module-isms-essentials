%
% Tests for the order of the registers of the ISMS home in the tree
% (ismsa/calculations/homeRegisterOrder)
%
% Run with: cyberismo calc run tests/home-register-order.lp
% The test passes when the result is empty.
%
% The buttons of the home card run the rank rule three times, and each run sees the ranks of
% the run before. A test cannot apply ranks. So each scenario below gives the tree after each
% program as a separate state, and it expects the ranks that the next program gives. A rank
% places a register right after another register, or first under the home card.
%

%
% The registers of the scenarios, with their place in the order to reach
%
% P process register, A asset register, R risk register, C control register, Tg security
% targets, Rv security reviews, Tk tasks, I incident register, Co compliance register.
% X is a register of another module, and C2 is a second control register. Y is a register of
% another module that comes before the process register.
%

ismsa_roPlace("P", 10). ismsa_roPlace("A", 20). ismsa_roPlace("R", 30). ismsa_roPlace("C", 40).
ismsa_roPlace("C2", 41). ismsa_roPlace("Tg", 50). ismsa_roPlace("Rv", 60). ismsa_roPlace("Tk", 70).
ismsa_roPlace("I", 80). ismsa_roPlace("X", 85). ismsa_roPlace("Co", 90). ismsa_roPlace("Y", 5).

%
% ismsa_roAt(Scenario, State, Position, Register): the registers of a state, in the order of
% the tree.
% ismsa_roExpect(Scenario, State, Register, After): the program ranks Register right after
% After. A state without this fact expects no rank.
% ismsa_roExpectFirst(Scenario, State, Register): the program ranks Register first under the
% home card.
%

ismsa_parentOrderCard((Scenario, State), Register, Place, Position) :-
    ismsa_roAt(Scenario, State, Position, Register),
    ismsa_roPlace(Register, Place).

% A new home, and one click adds all libraries. The first program creates the registers, and it
% ranks nothing. State 1 is the tree after it.

% State 1: P C I Co Tg Rv Tk A R
ismsa_roAt("new, all", 1, 1, "P"). ismsa_roAt("new, all", 1, 2, "C"). ismsa_roAt("new, all", 1, 3, "I"). ismsa_roAt("new, all", 1, 4, "Co"). ismsa_roAt("new, all", 1, 5, "Tg"). ismsa_roAt("new, all", 1, 6, "Rv"). ismsa_roAt("new, all", 1, 7, "Tk"). ismsa_roAt("new, all", 1, 8, "A"). ismsa_roAt("new, all", 1, 9, "R").
ismsa_roExpect("new, all", 1, "A", "P"). ismsa_roExpect("new, all", 1, "I", "Tk").

% State 2: P A C Co Tg Rv Tk I R
ismsa_roAt("new, all", 2, 1, "P"). ismsa_roAt("new, all", 2, 2, "A"). ismsa_roAt("new, all", 2, 3, "C"). ismsa_roAt("new, all", 2, 4, "Co"). ismsa_roAt("new, all", 2, 5, "Tg"). ismsa_roAt("new, all", 2, 6, "Rv"). ismsa_roAt("new, all", 2, 7, "Tk"). ismsa_roAt("new, all", 2, 8, "I"). ismsa_roAt("new, all", 2, 9, "R").
ismsa_roExpect("new, all", 2, "R", "A"). ismsa_roExpect("new, all", 2, "Co", "I").

% State 3: P A R C Tg Rv Tk I Co
ismsa_roAt("new, all", 3, 1, "P"). ismsa_roAt("new, all", 3, 2, "A"). ismsa_roAt("new, all", 3, 3, "R"). ismsa_roAt("new, all", 3, 4, "C"). ismsa_roAt("new, all", 3, 5, "Tg"). ismsa_roAt("new, all", 3, 6, "Rv"). ismsa_roAt("new, all", 3, 7, "Tk"). ismsa_roAt("new, all", 3, 8, "I"). ismsa_roAt("new, all", 3, 9, "Co").

% A new home, and one click adds the information security management basics library.

% State 1: P C I Co Tg Rv Tk
ismsa_roAt("new, management", 1, 1, "P"). ismsa_roAt("new, management", 1, 2, "C"). ismsa_roAt("new, management", 1, 3, "I"). ismsa_roAt("new, management", 1, 4, "Co"). ismsa_roAt("new, management", 1, 5, "Tg"). ismsa_roAt("new, management", 1, 6, "Rv"). ismsa_roAt("new, management", 1, 7, "Tk").
ismsa_roExpect("new, management", 1, "I", "Tk").

% State 2: P C Co Tg Rv Tk I
ismsa_roAt("new, management", 2, 1, "P"). ismsa_roAt("new, management", 2, 2, "C"). ismsa_roAt("new, management", 2, 3, "Co"). ismsa_roAt("new, management", 2, 4, "Tg"). ismsa_roAt("new, management", 2, 5, "Rv"). ismsa_roAt("new, management", 2, 6, "Tk"). ismsa_roAt("new, management", 2, 7, "I").
ismsa_roExpect("new, management", 2, "Co", "I").

% State 3: P C Tg Rv Tk I Co
ismsa_roAt("new, management", 3, 1, "P"). ismsa_roAt("new, management", 3, 2, "C"). ismsa_roAt("new, management", 3, 3, "Tg"). ismsa_roAt("new, management", 3, 4, "Rv"). ismsa_roAt("new, management", 3, 5, "Tk"). ismsa_roAt("new, management", 3, 6, "I"). ismsa_roAt("new, management", 3, 7, "Co").

% A new home, and one click adds the asset and risk management library.

% State 1: P C I Co A R
ismsa_roAt("new, assets", 1, 1, "P"). ismsa_roAt("new, assets", 1, 2, "C"). ismsa_roAt("new, assets", 1, 3, "I"). ismsa_roAt("new, assets", 1, 4, "Co"). ismsa_roAt("new, assets", 1, 5, "A"). ismsa_roAt("new, assets", 1, 6, "R").
ismsa_roExpect("new, assets", 1, "A", "P").

% State 2: P A C I Co R
ismsa_roAt("new, assets", 2, 1, "P"). ismsa_roAt("new, assets", 2, 2, "A"). ismsa_roAt("new, assets", 2, 3, "C"). ismsa_roAt("new, assets", 2, 4, "I"). ismsa_roAt("new, assets", 2, 5, "Co"). ismsa_roAt("new, assets", 2, 6, "R").
ismsa_roExpect("new, assets", 2, "R", "A").

% State 3: P A R C I Co
ismsa_roAt("new, assets", 3, 1, "P"). ismsa_roAt("new, assets", 3, 2, "A"). ismsa_roAt("new, assets", 3, 3, "R"). ismsa_roAt("new, assets", 3, 4, "C"). ismsa_roAt("new, assets", 3, 5, "I"). ismsa_roAt("new, assets", 3, 6, "Co").

% A home in the right order with the asset and risk management library, and a click adds the
% information security management basics library.

% State 1: P A R C I Co Tg Rv Tk
ismsa_roAt("assets, then management", 1, 1, "P"). ismsa_roAt("assets, then management", 1, 2, "A"). ismsa_roAt("assets, then management", 1, 3, "R"). ismsa_roAt("assets, then management", 1, 4, "C"). ismsa_roAt("assets, then management", 1, 5, "I"). ismsa_roAt("assets, then management", 1, 6, "Co"). ismsa_roAt("assets, then management", 1, 7, "Tg"). ismsa_roAt("assets, then management", 1, 8, "Rv"). ismsa_roAt("assets, then management", 1, 9, "Tk").
ismsa_roExpect("assets, then management", 1, "I", "Tk").

% State 2: P A R C Co Tg Rv Tk I
ismsa_roAt("assets, then management", 2, 1, "P"). ismsa_roAt("assets, then management", 2, 2, "A"). ismsa_roAt("assets, then management", 2, 3, "R"). ismsa_roAt("assets, then management", 2, 4, "C"). ismsa_roAt("assets, then management", 2, 5, "Co"). ismsa_roAt("assets, then management", 2, 6, "Tg"). ismsa_roAt("assets, then management", 2, 7, "Rv"). ismsa_roAt("assets, then management", 2, 8, "Tk"). ismsa_roAt("assets, then management", 2, 9, "I").
ismsa_roExpect("assets, then management", 2, "Co", "I").

% State 3: P A R C Tg Rv Tk I Co
ismsa_roAt("assets, then management", 3, 1, "P"). ismsa_roAt("assets, then management", 3, 2, "A"). ismsa_roAt("assets, then management", 3, 3, "R"). ismsa_roAt("assets, then management", 3, 4, "C"). ismsa_roAt("assets, then management", 3, 5, "Tg"). ismsa_roAt("assets, then management", 3, 6, "Rv"). ismsa_roAt("assets, then management", 3, 7, "Tk"). ismsa_roAt("assets, then management", 3, 8, "I"). ismsa_roAt("assets, then management", 3, 9, "Co").

% A home in the right order with the information security management basics library, and a
% click adds the asset and risk management library.

% State 1: P C Tg Rv Tk I Co A R
ismsa_roAt("management, then assets", 1, 1, "P"). ismsa_roAt("management, then assets", 1, 2, "C"). ismsa_roAt("management, then assets", 1, 3, "Tg"). ismsa_roAt("management, then assets", 1, 4, "Rv"). ismsa_roAt("management, then assets", 1, 5, "Tk"). ismsa_roAt("management, then assets", 1, 6, "I"). ismsa_roAt("management, then assets", 1, 7, "Co"). ismsa_roAt("management, then assets", 1, 8, "A"). ismsa_roAt("management, then assets", 1, 9, "R").
ismsa_roExpect("management, then assets", 1, "A", "P").

% State 2: P A C Tg Rv Tk I Co R
ismsa_roAt("management, then assets", 2, 1, "P"). ismsa_roAt("management, then assets", 2, 2, "A"). ismsa_roAt("management, then assets", 2, 3, "C"). ismsa_roAt("management, then assets", 2, 4, "Tg"). ismsa_roAt("management, then assets", 2, 5, "Rv"). ismsa_roAt("management, then assets", 2, 6, "Tk"). ismsa_roAt("management, then assets", 2, 7, "I"). ismsa_roAt("management, then assets", 2, 8, "Co"). ismsa_roAt("management, then assets", 2, 9, "R").
ismsa_roExpect("management, then assets", 2, "R", "A").

% State 3: P A R C Tg Rv Tk I Co
ismsa_roAt("management, then assets", 3, 1, "P"). ismsa_roAt("management, then assets", 3, 2, "A"). ismsa_roAt("management, then assets", 3, 3, "R"). ismsa_roAt("management, then assets", 3, 4, "C"). ismsa_roAt("management, then assets", 3, 5, "Tg"). ismsa_roAt("management, then assets", 3, 6, "Rv"). ismsa_roAt("management, then assets", 3, 7, "Tk"). ismsa_roAt("management, then assets", 3, 8, "I"). ismsa_roAt("management, then assets", 3, 9, "Co").

% A home from an earlier version of the template: the control register is before the process
% register. The first program of a click moves it, before the new registers are there.

% State 1: C P I Co
ismsa_roAt("old core", 1, 1, "C"). ismsa_roAt("old core", 1, 2, "P"). ismsa_roAt("old core", 1, 3, "I"). ismsa_roAt("old core", 1, 4, "Co").
ismsa_roExpect("old core", 1, "C", "P").

% State 2: P C I Co
ismsa_roAt("old core", 2, 1, "P"). ismsa_roAt("old core", 2, 2, "C"). ismsa_roAt("old core", 2, 3, "I"). ismsa_roAt("old core", 2, 4, "Co").

% The same home with all libraries after the core registers. It needs three programs.

% State 1: C P I Co Tg Rv Tk A R
ismsa_roAt("old core, all", 1, 1, "C"). ismsa_roAt("old core, all", 1, 2, "P"). ismsa_roAt("old core, all", 1, 3, "I"). ismsa_roAt("old core, all", 1, 4, "Co"). ismsa_roAt("old core, all", 1, 5, "Tg"). ismsa_roAt("old core, all", 1, 6, "Rv"). ismsa_roAt("old core, all", 1, 7, "Tk"). ismsa_roAt("old core, all", 1, 8, "A"). ismsa_roAt("old core, all", 1, 9, "R").
ismsa_roExpect("old core, all", 1, "A", "P"). ismsa_roExpect("old core, all", 1, "I", "Tk").

% State 2: C P A Co Tg Rv Tk I R
ismsa_roAt("old core, all", 2, 1, "C"). ismsa_roAt("old core, all", 2, 2, "P"). ismsa_roAt("old core, all", 2, 3, "A"). ismsa_roAt("old core, all", 2, 4, "Co"). ismsa_roAt("old core, all", 2, 5, "Tg"). ismsa_roAt("old core, all", 2, 6, "Rv"). ismsa_roAt("old core, all", 2, 7, "Tk"). ismsa_roAt("old core, all", 2, 8, "I"). ismsa_roAt("old core, all", 2, 9, "R").
ismsa_roExpect("old core, all", 2, "R", "A"). ismsa_roExpect("old core, all", 2, "Co", "I").

% State 3: C P A R Tg Rv Tk I Co
ismsa_roAt("old core, all", 3, 1, "C"). ismsa_roAt("old core, all", 3, 2, "P"). ismsa_roAt("old core, all", 3, 3, "A"). ismsa_roAt("old core, all", 3, 4, "R"). ismsa_roAt("old core, all", 3, 5, "Tg"). ismsa_roAt("old core, all", 3, 6, "Rv"). ismsa_roAt("old core, all", 3, 7, "Tk"). ismsa_roAt("old core, all", 3, 8, "I"). ismsa_roAt("old core, all", 3, 9, "Co").
ismsa_roExpect("old core, all", 3, "C", "R").

% State 4: P A R C Tg Rv Tk I Co
ismsa_roAt("old core, all", 4, 1, "P"). ismsa_roAt("old core, all", 4, 2, "A"). ismsa_roAt("old core, all", 4, 3, "R"). ismsa_roAt("old core, all", 4, 4, "C"). ismsa_roAt("old core, all", 4, 5, "Tg"). ismsa_roAt("old core, all", 4, 6, "Rv"). ismsa_roAt("old core, all", 4, 7, "Tk"). ismsa_roAt("old core, all", 4, 8, "I"). ismsa_roAt("old core, all", 4, 9, "Co").

% Two rows of three cards are in the right order: P I Co, and P A R. The row with the last cards
% in the tree stays.

% State 1: C P I Co A R
ismsa_roAt("equal rows", 1, 1, "C"). ismsa_roAt("equal rows", 1, 2, "P"). ismsa_roAt("equal rows", 1, 3, "I"). ismsa_roAt("equal rows", 1, 4, "Co"). ismsa_roAt("equal rows", 1, 5, "A"). ismsa_roAt("equal rows", 1, 6, "R").
ismsa_roExpect("equal rows", 1, "C", "R").

% State 2: P I Co A R C
ismsa_roAt("equal rows", 2, 1, "P"). ismsa_roAt("equal rows", 2, 2, "I"). ismsa_roAt("equal rows", 2, 3, "Co"). ismsa_roAt("equal rows", 2, 4, "A"). ismsa_roAt("equal rows", 2, 5, "R"). ismsa_roAt("equal rows", 2, 6, "C").
ismsa_roExpect("equal rows", 2, "I", "C").

% State 3: P Co A R C I
ismsa_roAt("equal rows", 3, 1, "P"). ismsa_roAt("equal rows", 3, 2, "Co"). ismsa_roAt("equal rows", 3, 3, "A"). ismsa_roAt("equal rows", 3, 4, "R"). ismsa_roAt("equal rows", 3, 5, "C"). ismsa_roAt("equal rows", 3, 6, "I").
ismsa_roExpect("equal rows", 3, "Co", "I").

% State 4: P A R C I Co
ismsa_roAt("equal rows", 4, 1, "P"). ismsa_roAt("equal rows", 4, 2, "A"). ismsa_roAt("equal rows", 4, 3, "R"). ismsa_roAt("equal rows", 4, 4, "C"). ismsa_roAt("equal rows", 4, 5, "I"). ismsa_roAt("equal rows", 4, 6, "Co").

% Two rows of three cards are in the right order: P I Co, and P A Co. Both end with the same
% card. The row with the later card before it stays.

% State 1: P I A Co
ismsa_roAt("equal rows in the middle", 1, 1, "P"). ismsa_roAt("equal rows in the middle", 1, 2, "I"). ismsa_roAt("equal rows in the middle", 1, 3, "A"). ismsa_roAt("equal rows in the middle", 1, 4, "Co").
ismsa_roExpect("equal rows in the middle", 1, "I", "A").

% State 2: P A I Co
ismsa_roAt("equal rows in the middle", 2, 1, "P"). ismsa_roAt("equal rows in the middle", 2, 2, "A"). ismsa_roAt("equal rows in the middle", 2, 3, "I"). ismsa_roAt("equal rows in the middle", 2, 4, "Co").

% A register of another module has a place between the incident register and the compliance
% register.

% State 1: P C I Co X
ismsa_roAt("other module", 1, 1, "P"). ismsa_roAt("other module", 1, 2, "C"). ismsa_roAt("other module", 1, 3, "I"). ismsa_roAt("other module", 1, 4, "Co"). ismsa_roAt("other module", 1, 5, "X").
ismsa_roExpect("other module", 1, "Co", "X").

% State 2: P C I X Co
ismsa_roAt("other module", 2, 1, "P"). ismsa_roAt("other module", 2, 2, "C"). ismsa_roAt("other module", 2, 3, "I"). ismsa_roAt("other module", 2, 4, "X"). ismsa_roAt("other module", 2, 5, "Co").

% A home without the process register, and one click adds the asset and risk management
% library. The asset register is then the first register of the order, and it is new.

% State 1: C I Co A R
ismsa_roAt("no process, assets", 1, 1, "C"). ismsa_roAt("no process, assets", 1, 2, "I"). ismsa_roAt("no process, assets", 1, 3, "Co"). ismsa_roAt("no process, assets", 1, 4, "A"). ismsa_roAt("no process, assets", 1, 5, "R").
ismsa_roExpectFirst("no process, assets", 1, "A").

% State 2: A C I Co R
ismsa_roAt("no process, assets", 2, 1, "A"). ismsa_roAt("no process, assets", 2, 2, "C"). ismsa_roAt("no process, assets", 2, 3, "I"). ismsa_roAt("no process, assets", 2, 4, "Co"). ismsa_roAt("no process, assets", 2, 5, "R").
ismsa_roExpect("no process, assets", 2, "R", "A").

% State 3: A R C I Co
ismsa_roAt("no process, assets", 3, 1, "A"). ismsa_roAt("no process, assets", 3, 2, "R"). ismsa_roAt("no process, assets", 3, 3, "C"). ismsa_roAt("no process, assets", 3, 4, "I"). ismsa_roAt("no process, assets", 3, 5, "Co").

% A home without the process register, and one click adds all libraries.

% State 1: C I Co Tg Rv Tk A R
ismsa_roAt("no process, all", 1, 1, "C"). ismsa_roAt("no process, all", 1, 2, "I"). ismsa_roAt("no process, all", 1, 3, "Co"). ismsa_roAt("no process, all", 1, 4, "Tg"). ismsa_roAt("no process, all", 1, 5, "Rv"). ismsa_roAt("no process, all", 1, 6, "Tk"). ismsa_roAt("no process, all", 1, 7, "A"). ismsa_roAt("no process, all", 1, 8, "R").
ismsa_roExpectFirst("no process, all", 1, "A"). ismsa_roExpect("no process, all", 1, "I", "Tk").

% State 2: A C Co Tg Rv Tk I R
ismsa_roAt("no process, all", 2, 1, "A"). ismsa_roAt("no process, all", 2, 2, "C"). ismsa_roAt("no process, all", 2, 3, "Co"). ismsa_roAt("no process, all", 2, 4, "Tg"). ismsa_roAt("no process, all", 2, 5, "Rv"). ismsa_roAt("no process, all", 2, 6, "Tk"). ismsa_roAt("no process, all", 2, 7, "I"). ismsa_roAt("no process, all", 2, 8, "R").
ismsa_roExpect("no process, all", 2, "R", "A"). ismsa_roExpect("no process, all", 2, "Co", "I").

% State 3: A R C Tg Rv Tk I Co
ismsa_roAt("no process, all", 3, 1, "A"). ismsa_roAt("no process, all", 3, 2, "R"). ismsa_roAt("no process, all", 3, 3, "C"). ismsa_roAt("no process, all", 3, 4, "Tg"). ismsa_roAt("no process, all", 3, 5, "Rv"). ismsa_roAt("no process, all", 3, 6, "Tk"). ismsa_roAt("no process, all", 3, 7, "I"). ismsa_roAt("no process, all", 3, 8, "Co").

% A home in the order to reach gets a register of another module that comes before the process
% register.

% State 1: P A R C I Co Y
ismsa_roAt("other module, first", 1, 1, "P"). ismsa_roAt("other module, first", 1, 2, "A"). ismsa_roAt("other module, first", 1, 3, "R"). ismsa_roAt("other module, first", 1, 4, "C"). ismsa_roAt("other module, first", 1, 5, "I"). ismsa_roAt("other module, first", 1, 6, "Co"). ismsa_roAt("other module, first", 1, 7, "Y").
ismsa_roExpectFirst("other module, first", 1, "Y").

% State 2: Y P A R C I Co
ismsa_roAt("other module, first", 2, 1, "Y"). ismsa_roAt("other module, first", 2, 2, "P"). ismsa_roAt("other module, first", 2, 3, "A"). ismsa_roAt("other module, first", 2, 4, "R"). ismsa_roAt("other module, first", 2, 5, "C"). ismsa_roAt("other module, first", 2, 6, "I"). ismsa_roAt("other module, first", 2, 7, "Co").

% A home has two cards with the identifier of the control register. They are next to each other.

% State 1: C2 P C I Co
ismsa_roAt("two controls", 1, 1, "C2"). ismsa_roAt("two controls", 1, 2, "P"). ismsa_roAt("two controls", 1, 3, "C"). ismsa_roAt("two controls", 1, 4, "I"). ismsa_roAt("two controls", 1, 5, "Co").
ismsa_roExpect("two controls", 1, "C2", "C").

% State 2: P C C2 I Co
ismsa_roAt("two controls", 2, 1, "P"). ismsa_roAt("two controls", 2, 2, "C"). ismsa_roAt("two controls", 2, 3, "C2"). ismsa_roAt("two controls", 2, 4, "I"). ismsa_roAt("two controls", 2, 5, "Co").

% A home with one register that has a place.

% State 1: C
ismsa_roAt("one", 1, 1, "C").

% All registers in the reverse order. Each program puts one more card in place, so the home
% needs eight programs. The test has the first four.

% State 1: Co I Tk Rv Tg C R A P
ismsa_roAt("reverse", 1, 1, "Co"). ismsa_roAt("reverse", 1, 2, "I"). ismsa_roAt("reverse", 1, 3, "Tk"). ismsa_roAt("reverse", 1, 4, "Rv"). ismsa_roAt("reverse", 1, 5, "Tg"). ismsa_roAt("reverse", 1, 6, "C"). ismsa_roAt("reverse", 1, 7, "R"). ismsa_roAt("reverse", 1, 8, "A"). ismsa_roAt("reverse", 1, 9, "P").
ismsa_roExpect("reverse", 1, "A", "P").

% State 2: Co I Tk Rv Tg C R P A
ismsa_roAt("reverse", 2, 1, "Co"). ismsa_roAt("reverse", 2, 2, "I"). ismsa_roAt("reverse", 2, 3, "Tk"). ismsa_roAt("reverse", 2, 4, "Rv"). ismsa_roAt("reverse", 2, 5, "Tg"). ismsa_roAt("reverse", 2, 6, "C"). ismsa_roAt("reverse", 2, 7, "R"). ismsa_roAt("reverse", 2, 8, "P"). ismsa_roAt("reverse", 2, 9, "A").
ismsa_roExpect("reverse", 2, "R", "A").

% State 3: Co I Tk Rv Tg C P A R
ismsa_roAt("reverse", 3, 1, "Co"). ismsa_roAt("reverse", 3, 2, "I"). ismsa_roAt("reverse", 3, 3, "Tk"). ismsa_roAt("reverse", 3, 4, "Rv"). ismsa_roAt("reverse", 3, 5, "Tg"). ismsa_roAt("reverse", 3, 6, "C"). ismsa_roAt("reverse", 3, 7, "P"). ismsa_roAt("reverse", 3, 8, "A"). ismsa_roAt("reverse", 3, 9, "R").
ismsa_roExpect("reverse", 3, "C", "R").

% State 4: Co I Tk Rv Tg P A R C
ismsa_roAt("reverse", 4, 1, "Co"). ismsa_roAt("reverse", 4, 2, "I"). ismsa_roAt("reverse", 4, 3, "Tk"). ismsa_roAt("reverse", 4, 4, "Rv"). ismsa_roAt("reverse", 4, 5, "Tg"). ismsa_roAt("reverse", 4, 6, "P"). ismsa_roAt("reverse", 4, 7, "A"). ismsa_roAt("reverse", 4, 8, "R"). ismsa_roAt("reverse", 4, 9, "C").
ismsa_roExpect("reverse", 4, "Tg", "C").

result(("FAIL register is not ranked", Scenario, State, Register, After)) :-
    ismsa_roExpect(Scenario, State, Register, After),
    not ismsa_parentOrderRank((Scenario, State), Register, After).

result(("FAIL unexpected rank", Scenario, State, Register, After)) :-
    ismsa_roAt(Scenario, State, _, Register),
    ismsa_parentOrderRank((Scenario, State), Register, After),
    not ismsa_roExpect(Scenario, State, Register, After).

result(("FAIL register is not ranked first", Scenario, State, Register)) :-
    ismsa_roExpectFirst(Scenario, State, Register),
    not ismsa_parentOrderRankFirst((Scenario, State), Register).

result(("FAIL unexpected rank to the first place", Scenario, State, Register)) :-
    ismsa_roAt(Scenario, State, _, Register),
    ismsa_parentOrderRankFirst((Scenario, State), Register),
    not ismsa_roExpectFirst(Scenario, State, Register).

% The last state of each scenario that ends is in the order to reach

ismsa_roEnds("new, all", 3). ismsa_roEnds("new, management", 3). ismsa_roEnds("new, assets", 3).
ismsa_roEnds("assets, then management", 3). ismsa_roEnds("management, then assets", 3).
ismsa_roEnds("old core", 2). ismsa_roEnds("old core, all", 4). ismsa_roEnds("equal rows", 4).
ismsa_roEnds("equal rows in the middle", 2).
ismsa_roEnds("other module", 2). ismsa_roEnds("two controls", 2). ismsa_roEnds("one", 1).
ismsa_roEnds("no process, assets", 3). ismsa_roEnds("no process, all", 3).
ismsa_roEnds("other module, first", 2).

result(("FAIL last state is not in the order to reach", Scenario, State)) :-
    ismsa_roEnds(Scenario, State),
    ismsa_roOutOfOrder((Scenario, State)).

result(("FAIL last state not found", Scenario, State)) :-
    ismsa_roEnds(Scenario, State),
    not ismsa_roAt(Scenario, State, _, _).

%
% Rules that hold for every parent (ismsa_parentOrderRank): the states above, and the home cards
% and the area cards of the test content
%

ismsa_roParent(Parent) :-
    ismsa_parentOrderCard(Parent, _, _, _).

% Two cards of the parent are in the wrong order in the tree.

ismsa_roOutOfOrder(Parent) :-
    ismsa_parentOrderCard(Parent, _, Key1, Position1),
    ismsa_parentOrderCard(Parent, _, Key2, Position2),
    Position1 < Position2,
    Key1 > Key2.

% A program ranks a card of a parent exactly when the parent is not in the order to reach. So
% each program puts at least one card in place, and a parent in the order to reach does not
% change.

result(("FAIL no rank in a parent that is not in order", Parent)) :-
    ismsa_roOutOfOrder(Parent),
    not ismsa_parentOrderRank(Parent, _, _),
    not ismsa_parentOrderRankFirst(Parent, _).

result(("FAIL rank in a parent that is in order", Parent, Card, After)) :-
    ismsa_roParent(Parent),
    not ismsa_roOutOfOrder(Parent),
    ismsa_parentOrderRank(Parent, Card, After).

result(("FAIL rank to the first place in a parent that is in order", Parent, Card)) :-
    ismsa_roParent(Parent),
    not ismsa_roOutOfOrder(Parent),
    ismsa_parentOrderRankFirst(Parent, Card).

% The ranks of one program do not depend on each other: a card has one rank, a card has one
% card ranked after it at most, and no card is ranked after a card that is moved.

result(("FAIL rank after a card and rank to the first place of one card", Parent, Card)) :-
    ismsa_parentOrderRank(Parent, Card, _),
    ismsa_parentOrderRankFirst(Parent, Card).

result(("FAIL two cards ranked to the first place", Parent)) :-
    ismsa_parentOrderRankFirst(Parent, Card1),
    ismsa_parentOrderRankFirst(Parent, Card2),
    Card1 < Card2.

result(("FAIL rank after a card that is moved to the first place", Parent, Card, After)) :-
    ismsa_parentOrderRank(Parent, Card, After),
    ismsa_parentOrderRankFirst(Parent, After).

% Only the first card of the order is ranked first, and only when another card with a place is
% before it in the tree.

result(("FAIL card ranked to the first place is not the first card of the order", Parent, Card)) :-
    ismsa_parentOrderRankFirst(Parent, Card),
    ismsa_parentOrderCard(Parent, Card, Key, _),
    ismsa_parentOrderCard(Parent, _, KeyBefore, _),
    KeyBefore < Key.

result(("FAIL card ranked to the first place is already before the other cards", Parent, Card)) :-
    ismsa_parentOrderRankFirst(Parent, Card),
    ismsa_parentOrderCard(Parent, Card, _, Position),
    Position = #min { P : ismsa_parentOrderCard(Parent, _, _, P) }.

result(("FAIL two ranks of one card", Parent, Card)) :-
    ismsa_parentOrderRank(Parent, Card, After1),
    ismsa_parentOrderRank(Parent, Card, After2),
    After1 < After2.

result(("FAIL two cards ranked after one card", Parent, After)) :-
    ismsa_parentOrderRank(Parent, Card1, After),
    ismsa_parentOrderRank(Parent, Card2, After),
    Card1 < Card2.

result(("FAIL rank after a card that is moved", Parent, Card, After)) :-
    ismsa_parentOrderRank(Parent, Card, After),
    ismsa_parentOrderRank(Parent, After, _).

result(("FAIL card ranked after itself", Parent, Card)) :-
    ismsa_parentOrderRank(Parent, Card, Card).

% The card that a rank moves is right after the other card in the order to reach.

result(("FAIL rank after a card that is not the card before", Parent, Card, After)) :-
    ismsa_parentOrderRank(Parent, Card, After),
    ismsa_parentOrderCard(Parent, Card, Key, _),
    ismsa_parentOrderCard(Parent, After, KeyAfter, _),
    ismsa_parentOrderCard(Parent, _, KeyBetween, _),
    KeyAfter < KeyBetween,
    KeyBetween < Key.

result(("FAIL rank after a card that is later in the order", Parent, Card, After)) :-
    ismsa_parentOrderRank(Parent, Card, After),
    ismsa_parentOrderCard(Parent, Card, Key, _),
    ismsa_parentOrderCard(Parent, After, KeyAfter, _),
    KeyAfter >= Key.

%
% The cards of the test content
%

% Home L1 of the library tests has all libraries, in the order of an earlier version of the
% template: control register, process register, incident register, compliance register, asset
% register, risk register, security targets, security reviews, tasks, and then Improvements. The
% places of its registers come from their identifiers and their ranks. Improvements (65) comes
% before Tasks (70), so the first program ranks Tasks after Improvements. Incidents waits for the
% next program, because Tasks is moved.

ismsa_roCardExpect(ismsa_g04dsanv, "ismsa_register_central-controls", "ismsa_register_own-controls").
ismsa_roCardExpect(ismsa_g04dsanv, "ismsa_register_isms-tasks", "ismsa_register_improvements").

ismsa_roCardRank(Home, Identifier, AfterIdentifier) :-
    ismsa_homeRegisterRank(Home, Card, After),
    field(Card, "base/fieldTypes/identifier", Identifier),
    field(After, "base/fieldTypes/identifier", AfterIdentifier).

result(("FAIL test home not found", Home)) :-
    ismsa_roCardExpect(Home, _, _),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

result(("FAIL register of the test home is not ranked", Home, Identifier, AfterIdentifier)) :-
    ismsa_roCardExpect(Home, Identifier, AfterIdentifier),
    not ismsa_roCardRank(Home, Identifier, AfterIdentifier).

result(("FAIL unexpected rank in the test home", Home, Identifier, AfterIdentifier)) :-
    ismsa_roCardExpect(Home, _, _),
    ismsa_roCardRank(Home, Identifier, AfterIdentifier),
    not ismsa_roCardExpect(Home, Identifier, AfterIdentifier).

% L1 is older than the area cards, so the check skips them, and the list "Activities" of an area
% card.

ismsa_roUnderAreaCards("ismsa_register_area-activities").

result(("FAIL register of the test home has no place", Home, Identifier)) :-
    ismsa_roCardExpect(Home, _, _),
    ismsa_homeRegisterOrder(Identifier, _),
    not ismsa_areaCardIdentifier(Identifier, _),
    not ismsa_roUnderAreaCards(Identifier),
    not ismsa_roCardPlaced(Home, Identifier).

ismsa_roCardPlaced(Home, Identifier) :-
    ismsa_parentOrderCard(Home, Card, _, _),
    field(Card, "base/fieldTypes/identifier", Identifier).

% Two cards of one home with the same identifier. The scenarios above give the places as
% numbers, so they do not use the card key that breaks a tie. The facts below describe a home
% with a process register and two control registers, as the cards of a project do. In the tree,
% the control register with the later card key is first. The rule ranks it after the other
% control register.

ismsa_newHome(ismsa_rotwinhome).

parent(ismsa_rotwinp, ismsa_rotwinhome).
field(ismsa_rotwinp, "base/fieldTypes/identifier", "ismsa_register_processes").
field(ismsa_rotwinp, "rank", "0|a").

parent(ismsa_rotwinb, ismsa_rotwinhome).
field(ismsa_rotwinb, "base/fieldTypes/identifier", "ismsa_register_central-controls").
field(ismsa_rotwinb, "rank", "0|b").

parent(ismsa_rotwina, ismsa_rotwinhome).
field(ismsa_rotwina, "base/fieldTypes/identifier", "ismsa_register_central-controls").
field(ismsa_rotwina, "rank", "0|c").

result(("FAIL second card of an identifier is not ranked after the first", Card, After)) :-
    ismsa_homeRegisterRank(ismsa_rotwinhome, Card, After),
    (Card, After) != (ismsa_rotwinb, ismsa_rotwina).

result("FAIL second card of an identifier has no rank") :-
    not ismsa_homeRegisterRank(ismsa_rotwinhome, ismsa_rotwinb, ismsa_rotwina).

% Only the cards directly under the home card of a new home, or directly under an area card of a
% new home with area cards, have a place

ismsa_roOrderParent(Home) :-
    ismsa_newHome(Home).

ismsa_roOrderParent(Area) :-
    ismsa_newHome(Home),
    ismsa_homeHasTopAreaCards(Home),
    ismsa_homeAreaCard(Home, _, Area).

result(("FAIL card with a place is not under a new home or its area card", Parent, Card)) :-
    ismsa_parentOrderCard(Parent, Card, _, _),
    projectCard(Card),
    not ismsa_roOrderParent(Parent).

result(("FAIL card with a place is not directly under its parent", Parent, Card)) :-
    ismsa_parentOrderCard(Parent, Card, _, _),
    projectCard(Card),
    not parent(Card, Parent).

%
% The lists under the area cards (E20 I7)
%
% A button moves a list to its area card after the lists that are there. The buttons of the home
% card then rank the lists of each area card in the same order as on the home card. The facts below
% describe a home with area cards, as the cards of a project do.
%
% - Foundation (ismsa_roarf): Activities, Compliance requirements, Security roles. Security
%   roles came last with the move. The longest row that ends last is Activities, Security
%   roles, so Compliance requirements goes after Security roles.
% - Evaluation and improvement (ismsa_roare): Security reviews, Activities. The list "Activities"
%   comes first, so Security reviews goes after it.
% - Risks (ismsa_roarr): Security roles, Compliance requirements, Activities. Activities is the
%   first in the order, and it is moved, so it goes first.
% - Operations (ismsa_roaro): Security roles, Activities. Security roles belongs under
%   Foundation (ismsa_listArea), so the button moves it (ismsa_listToMove). The program must not
%   also rank it, so it has no place under Operations, and nothing is ranked.
% - A home with area pages (ismsa_roarhome2), without area cards at the top, has the same lists as
%   Foundation under its area page ismsa_roarp. The lists of an area page keep their order.
%

ismsa_newHome(ismsa_roarhome).
ismsa_homeHasTopAreaCards(ismsa_roarhome).
ismsa_homeAreaCard(ismsa_roarhome, "foundation", ismsa_roarf).
ismsa_homeAreaCard(ismsa_roarhome, "evaluation", ismsa_roare).
ismsa_homeAreaCard(ismsa_roarhome, "risks", ismsa_roarr).
ismsa_homeAreaCard(ismsa_roarhome, "operations", ismsa_roaro).

ismsa_roAreaCardList(ismsa_roarf, ismsa_roarf1, "ismsa_register_central-controls", "0|a").
ismsa_roAreaCardList(ismsa_roarf, ismsa_roarf2, "ismsa_register_compliance", "0|b").
ismsa_roAreaCardList(ismsa_roarf, ismsa_roarf3, "ismsa_register_security-roles", "0|c").
ismsa_roAreaCardList(ismsa_roare, ismsa_roare1, "ismsa_register_security-reviews", "0|a").
ismsa_roAreaCardList(ismsa_roare, ismsa_roare2, "ismsa_register_area-activities", "0|b").
ismsa_roAreaCardList(ismsa_roarr, ismsa_roarr1, "ismsa_register_security-roles", "0|a").
ismsa_roAreaCardList(ismsa_roarr, ismsa_roarr2, "ismsa_register_compliance", "0|b").
ismsa_roAreaCardList(ismsa_roarr, ismsa_roarr3, "ismsa_register_area-activities", "0|c").
ismsa_roAreaCardList(ismsa_roaro, ismsa_roaro1, "ismsa_register_security-roles", "0|a").
ismsa_roAreaCardList(ismsa_roaro, ismsa_roaro2, "ismsa_register_area-activities", "0|b").
ismsa_roAreaCardList(ismsa_roarp, ismsa_roarp1, "ismsa_register_central-controls", "0|a").
ismsa_roAreaCardList(ismsa_roarp, ismsa_roarp2, "ismsa_register_compliance", "0|b").
ismsa_roAreaCardList(ismsa_roarp, ismsa_roarp3, "ismsa_register_security-roles", "0|c").

ismsa_newHome(ismsa_roarhome2).
ismsa_homeAreaCard(ismsa_roarhome2, "foundation", ismsa_roarp).

parent(List, Area) :- ismsa_roAreaCardList(Area, List, _, _).
ismsa_closestHome(ismsa_roaro1, ismsa_roarhome).
field(List, "base/fieldTypes/identifier", Identifier) :- ismsa_roAreaCardList(_, List, Identifier, _).
field(List, "rank", Rank) :- ismsa_roAreaCardList(_, List, _, Rank).

ismsa_roAreaExpect(ismsa_roarf2, ismsa_roarf3).
ismsa_roAreaExpect(ismsa_roare1, ismsa_roare2).
ismsa_roAreaExpectFirst(ismsa_roarr3).

result(("FAIL list of an area card is not ranked", Card, After)) :-
    ismsa_roAreaExpect(Card, After),
    not ismsa_homeRegisterRank(ismsa_roarhome, Card, After).

result(("FAIL unexpected rank of a list of an area card", Card, After)) :-
    ismsa_homeRegisterRank(ismsa_roarhome, Card, After),
    not ismsa_roAreaExpect(Card, After).

result(("FAIL list of an area card is not ranked first", Card)) :-
    ismsa_roAreaExpectFirst(Card),
    not ismsa_homeRegisterRankFirst(ismsa_roarhome, Card).

result(("FAIL unexpected first rank of a list of an area card", Card)) :-
    ismsa_homeRegisterRankFirst(ismsa_roarhome, Card),
    not ismsa_roAreaExpectFirst(Card).

result(("FAIL list to move has a place under an area card", Card)) :-
    ismsa_parentOrderCard(ismsa_roaro, Card, _, _),
    Card != ismsa_roaro2.

result(("FAIL list to move is not found", Card)) :-
    Card = ismsa_roaro1,
    not ismsa_listToMove(ismsa_roarhome, Card, ismsa_roarf).

result(("FAIL list of an area page is ranked", Card)) :-
    ismsa_homeRegisterRank(ismsa_roarhome2, Card, _).

result(("FAIL list of an area page is ranked first", Card)) :-
    ismsa_homeRegisterRankFirst(ismsa_roarhome2, Card).

%
% The templates
%
% The templates of the home and of the libraries have their registers in the order to reach.
% So a new home is in order before the first click, and the registers of a library are created
% in order.
%

% The deprecated template ismsa/templates/moduleHome keeps its old order. Its home has no
% identifier, so the rules do not order its homes (ismsa_newHome in ismsa/calculations/homeControl).

ismsa_roOldTemplateHome(Home) :-
    card(Home),
    not projectCard(Home),
    field(Home, "cardType", "ismsa/cardTypes/moduleHome"),
    not field(Home, "base/fieldTypes/identifier", "ismsa_home").

ismsa_roTemplateCard(Card, Parent, N, Rank) :-
    card(Card),
    not projectCard(Card),
    parent(Card, Parent),
    not ismsa_roOldTemplateHome(Parent),
    field(Card, "base/fieldTypes/identifier", Identifier),
    ismsa_homeRegisterOrder(Identifier, N),
    field(Card, "rank", Rank).

result(("FAIL registers of a template are not in the order to reach", Card1, Card2)) :-
    ismsa_roTemplateCard(Card1, Parent, N1, Rank1),
    ismsa_roTemplateCard(Card2, Parent, N2, Rank2),
    N1 < N2,
    Rank1 >= Rank2.

% The area cards and the list Documents of the home template have a place. The list
% "Activities" of Foundation is under its area card (E20-D12, E20-D18). The lists Incidents and
% Compliance requirements are under their area cards (E20-D19).

ismsa_roCoreRegister("ismsa_area_foundation").
ismsa_roCoreRegister("ismsa_area_assets").
ismsa_roCoreRegister("ismsa_area_risks").
ismsa_roCoreRegister("ismsa_area_operations").
ismsa_roCoreRegister("ismsa_area_evaluation").
ismsa_roCoreRegister("ismsa_register_processes").

ismsa_roAreaList("ismsa_register_incidents", "ismsa_area_operations").
ismsa_roAreaList("ismsa_register_compliance", "ismsa_area_foundation").

result(("FAIL list of the home template is not under its area card", Identifier)) :-
    ismsa_roAreaList(Identifier, AreaIdentifier),
    not ismsa_roTemplateAreaList(Identifier, AreaIdentifier).

ismsa_roTemplateAreaList(Identifier, AreaIdentifier) :-
    card(List),
    not projectCard(List),
    field(List, "base/fieldTypes/identifier", Identifier),
    parent(List, Area),
    field(Area, "base/fieldTypes/identifier", AreaIdentifier),
    parent(Area, Home),
    field(Home, "base/fieldTypes/identifier", "ismsa_home").

result(("FAIL core register of the home template has no place", Identifier)) :-
    ismsa_roCoreRegister(Identifier),
    not ismsa_roTemplateRegister(Identifier).

ismsa_roTemplateRegister(Identifier) :-
    ismsa_roTemplateCard(Card, Parent, _, _),
    field(Parent, "base/fieldTypes/identifier", "ismsa_home"),
    field(Card, "base/fieldTypes/identifier", Identifier).

%
% The place of "Documents"
%
% In a home with area cards, "Documents" is the last card, because it only sums up the documents of
% the areas. A home without area cards keeps the order of 1.16.0, in which "Documents" holds the
% documents and comes first. So a library button does not move it in an older programme.
%

ismsa_roDocuments(Home, Card, N, AreaCards) :-
    ismsa_parentOrderCard(Home, Card, (N, Card), _),
    projectCard(Card),
    field(Card, "base/fieldTypes/identifier", "ismsa_register_processes"),
    AreaCards = #count { 1 : ismsa_homeHasTopAreaCards(Home) }.

result(("FAIL Documents is not last in a home with area cards", Home, N)) :-
    ismsa_roDocuments(Home, _, N, 1),
    N != 95.

result(("FAIL Documents is not first in a home without area cards", Home, N)) :-
    ismsa_roDocuments(Home, _, N, 0),
    N != 10.

result(("FAIL Documents moved in a home without area cards", Home)) :-
    ismsa_roDocuments(Home, Card, _, 0),
    not ismsa_parentOrderInPlace(Home, Card).

result(("FAIL test fixture: no home with Documents", AreaCards)) :-
    AreaCards = (0; 1),
    not ismsa_roDocuments(_, _, _, AreaCards).

%
% Every list with an area has a place
%
% A list that ismsa_listArea puts under an area card needs an ismsa_homeRegisterOrder fact.
% Without it, the list keeps the place where the button moves it, so a new programme and a
% programme that is moved to the area cards show it in different places.
%

result(("FAIL list with an area has no place", Identifier)) :-
    ismsa_listArea(Identifier, _),
    not ismsa_homeRegisterOrder(Identifier, _).

%
% The area of each list of ismsa
%

ismsa_troListArea("ismsa_register_security-roles", "foundation").
ismsa_troListArea("ismsa_register_compliance", "foundation").
ismsa_troListArea("ismsa_register_assets", "assets").
ismsa_troListArea("ismsa_register_risks", "risks").
ismsa_troListArea("ismsa_register_own-controls", "risks").
ismsa_troListArea("ismsa_register_incidents", "operations").
ismsa_troListArea("ismsa_register_security-targets", "evaluation").
ismsa_troListArea("ismsa_register_security-reviews", "evaluation").
ismsa_troListArea("ismsa_register_improvements", "evaluation").

result(("FAIL area of a list", Identifier, Area)) :-
    ismsa_troListArea(Identifier, Area),
    not ismsa_listArea(Identifier, Area).
