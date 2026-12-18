%
% Tests for a library of another module that the answers require: its name on the home card
% (ismsa_libraryTitle/2 and ismsa_libraryOfOtherModule/2 in ismsa/calculations/libraryChoice),
% and the libraries that the set-up button adds or cannot add (ismsa_requiredLibraryToAdd/2 and
% ismsa_requiredLibraryBlocked/2 in ismsa/calculations/homeSteps)
%
% Run with: cyberismo calc run tests/library-of-another-module.lp
% The test passes when the result is empty.
%
% This file declares five libraries as another module would. It is a separate file, because the
% libraries change the library choice of the test homes of tests/home-libraries.lp.
%

% The first library has a part in the control register, and no title and no rank: the questions
% do not decide it. The AI use basics library includes it, so a "yes" to the AI question
% requires it.

ismsa_installableExtension(
    "ismsa_register_central-controls",
    "the test included library",
    "ismsa/templates/testIncludedLibrary",
    "Add the test included library",
    "ismsa_test_included-library"
).

ismsa_libraryIncludes("the AI use basics library", "the test included library").

% The second library is a framework library of the CRA question. Its only part goes to a register
% that no home has, so no home can add it.

ismsa_frameworkLibrary("cra", "the test blocked library", "Test blocked library").

ismsa_installableExtension(
    "ismsa_test_register-that-no-home-has",
    "the test blocked library",
    "ismsa/templates/testBlockedLibrary",
    "Add the test blocked library",
    "ismsa_test_blocked-library"
).

% The third library is included by the AI use basics library, and it has no part: its module is
% not installed. A "yes" to the AI question requires it, and no home can add it. The AI use
% basics library is then never added in full.

ismsa_libraryIncludes("the AI use basics library", "the test library that is not installed").

% The fourth library has no question, and no library includes it. Its only part goes to a
% register that no home has, so it is in no home.

ismsa_installableExtension(
    "ismsa_test_register-that-no-home-has",
    "the test library without a question",
    "ismsa/templates/testLibraryWithoutQuestion",
    "Add the test library without a question",
    "ismsa_test_library-without-question"
).

% The fifth library has no question. Its only part goes to the security reviews, a register of
% the information security management basics library, and it includes that library. A home
% without the security reviews has no part of the fifth library, and the button of the fifth
% library can add the included library there.

ismsa_installableExtension(
    "ismsa_register_security-reviews",
    "the test library on an included library",
    "ismsa/templates/testLibraryOnIncludedLibrary",
    "Add the test library on an included library",
    "ismsa_test_library-on-included-library"
).

ismsa_libraryIncludes(
    "the test library on an included library",
    "the information security management basics library"
).

% The test homes of the library tests

ismsa_omTestHome("L1", ismsa_g04dsanv).
ismsa_omTestHome("L4", ismsa_l866q2o1).
ismsa_omTestHome("L5", ismsa_qu1v00mj).
ismsa_omTestHome("L7", ismsa_tunfxhm0).
ismsa_omTestHome("L8", ismsa_chi8jp44).
ismsa_omTestHome("L10", ismsa_85xta2fg).

result(("FAIL test home not found", Id)) :-
    ismsa_omTestHome(Id, Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

%
% ismsa_omExpect(Home, Group, Library): the libraries of each group in the home
%
% "toAdd": a required library that the set-up button adds.
% "blocked": a required library that the set-up button cannot add.
% "other": a library that the home card lists under "Libraries of other modules".
%

% L1 answers "no" to the AI question and to the CRA question, and all its libraries are added.
% The included library is then a library of another module, with its own button.

ismsa_omExpect("L1", "other", "the test included library").

% L4 and L7 answer "yes" to the CRA question, and their other libraries are added. The blocked
% library is the only library that is missing, so the set-up button adds nothing.

ismsa_omExpect("L4", "blocked", "the test blocked library").
ismsa_omExpect("L4", "other", "the test included library").
ismsa_omExpect("L7", "blocked", "the test blocked library").
ismsa_omExpect("L7", "other", "the test included library").
% L7 has the activity "Handle nonconformities and improvements", but not its Improvements list, so
% the set-up button also adds the list of the information security management basics library
% (E20-D30).
ismsa_omExpect("L7", "toAdd", "the information security management basics library").

% L5 answers "yes" to the CRA question, and two of its other libraries are not added. The
% set-up button adds these two, and it cannot add the blocked library. The label of the button
% counts two libraries, and the set-up names the blocked library in a warning.

ismsa_omExpect("L5", "toAdd", "the NIS2 basics library").
ismsa_omExpect("L5", "toAdd", "the asset and risk management library").
ismsa_omExpect("L5", "blocked", "the test blocked library").
ismsa_omExpect("L5", "other", "the test included library").

% L8 and L10 answer "yes" only to the AI question, which requires the included library. The
% library is then with the libraries that the user chose, and it is not a library of another
% module. L8 has the asset and risk management library. L10 does not have it.

% The library that is not installed is required too, and the set-up button cannot add it.

ismsa_omExpect("L8", "toAdd", "the AI use basics library").
ismsa_omExpect("L8", "toAdd", "the test included library").
ismsa_omExpect("L8", "blocked", "the test library that is not installed").
ismsa_omExpect("L10", "toAdd", "the AI use basics library").
ismsa_omExpect("L10", "toAdd", "the asset and risk management library").
ismsa_omExpect("L10", "toAdd", "the test included library").
ismsa_omExpect("L10", "blocked", "the test library that is not installed").

% The fifth library is a library of another module in every test home. L1, L4, and L7 have the
% security reviews, so they have a part of the library. L5, L8, and L10 do not have the security
% reviews. The home card lists the library there because its button adds the included library.

ismsa_omExpect("L1", "other", "the test library on an included library").
ismsa_omExpect("L4", "other", "the test library on an included library").
ismsa_omExpect("L5", "other", "the test library on an included library").
ismsa_omExpect("L7", "other", "the test library on an included library").
ismsa_omExpect("L8", "other", "the test library on an included library").
ismsa_omExpect("L10", "other", "the test library on an included library").

ismsa_omGroup(Id, "toAdd", Library) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryToAdd(Home, Library).

ismsa_omGroup(Id, "blocked", Library) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryBlocked(Home, Library).

ismsa_omGroup(Id, "other", Library) :-
    ismsa_omTestHome(Id, Home),
    ismsa_libraryOfOtherModule(Home, Library).

result(("FAIL library is not in the group", Id, Group, Library)) :-
    ismsa_omExpect(Id, Group, Library),
    not ismsa_omGroup(Id, Group, Library).

result(("FAIL unexpected library in the group", Id, Group, Library)) :-
    ismsa_omGroup(Id, Group, Library),
    not ismsa_omExpect(Id, Group, Library).

% In a home without the security reviews, the fifth library has no part, and its button adds
% the two parts of the included library.

ismsa_omWithoutSecurityReviews("L5").
ismsa_omWithoutSecurityReviews("L8").
ismsa_omWithoutSecurityReviews("L10").

result(("FAIL library has a part in a home without its register", Id)) :-
    ismsa_omWithoutSecurityReviews(Id),
    ismsa_omTestHome(Id, Home),
    ismsa_libraryInHome(Home, "the test library on an included library").

result(("FAIL button does not add the included library", Id, Template)) :-
    ismsa_omWithoutSecurityReviews(Id),
    ismsa_omTestHome(Id, Home),
    ismsa_libraryPart(Home, "the information security management basics library", Template, _),
    not ismsa_libraryButtonPartToAdd(Home, "the test library on an included library", Template, _, _).

result(("FAIL button adds a part of the library before its register is in the home", Id)) :-
    ismsa_omWithoutSecurityReviews(Id),
    ismsa_omTestHome(Id, Home),
    ismsa_libraryButtonPartToAdd(
        Home,
        "the test library on an included library",
        "ismsa/templates/testLibraryOnIncludedLibrary",
        _,
        _
    ).

%
% The name of a library on the home card
%

% A library without a title has its module description as the name. A choice library keeps its
% title.

ismsa_omLibraryWithoutTitle("the test included library").
ismsa_omLibraryWithoutTitle("the test library that is not installed").
ismsa_omLibraryWithoutTitle("the test library without a question").
ismsa_omLibraryWithoutTitle("the test library on an included library").

result(("FAIL name of a library without a title", Library)) :-
    ismsa_omLibraryWithoutTitle(Library),
    not ismsa_libraryTitle(Library, Library).

result(("FAIL name of a choice library", Library, Title)) :-
    ismsa_choiceLibrary(Library, Title),
    not ismsa_libraryTitle(Library, Title).

% Every required library has exactly one name

result(("FAIL required library does not have one name", Id, Library, N)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_libraryRequired(Home, Library),
    N = #count { Title : ismsa_libraryTitle(Library, Title) },
    N != 1.

% The AI question requires the included library

result(("FAIL included library is not required", Id)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_homeAnswer(Home, "aiUse", "yes"),
    not ismsa_libraryRequired(Home, "the test included library").

% A required library is listed once: it is never a library of another module

result(("FAIL required library is listed as a library of another module", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_libraryRequired(Home, Library),
    ismsa_libraryOfOtherModule(Home, Library).

%
% The libraries that the set-up button adds
%

% A required library that is not added is in exactly one group. A library that is added is in
% no group.

result(("FAIL missing library is in no group", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_libraryRequired(Home, Library),
    not ismsa_libraryAdded(Home, Library),
    not ismsa_requiredLibraryToAdd(Home, Library),
    not ismsa_requiredLibraryBlocked(Home, Library).

result(("FAIL library is in both groups", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryToAdd(Home, Library),
    ismsa_requiredLibraryBlocked(Home, Library).

result(("FAIL library that is added is in a group", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_libraryAdded(Home, Library),
    ismsa_omGroup(Id, Group, Library),
    Group != "other".

% The button and its label agree: the button has a part for each library that the label counts,
% and each part of the button belongs to a library that the label counts.

result(("FAIL counted library without a part in the button", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryToAdd(Home, Library),
    not ismsa_omButtonPart(Home, Library).

ismsa_omButtonPart(Home, Library) :-
    ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, Order),
    ismsa_requiredLibraryPartToAdd(Home, Template, Target, Order).

result(("FAIL part in the button of no counted library", Id, Template)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryPartToAdd(Home, Template, Target, _),
    not ismsa_omCountedPart(Home, Template, Target).

ismsa_omCountedPart(Home, Template, Target) :-
    ismsa_requiredLibraryToAdd(Home, Library),
    ismsa_libraryButtonPartToAdd(Home, Library, Template, Target, _).

% A blocked library has no part in the button

result(("FAIL blocked library has a part in the button", Id, Library)) :-
    ismsa_omTestHome(Id, Home),
    ismsa_requiredLibraryBlocked(Home, Library),
    ismsa_libraryButtonPartToAdd(Home, Library, _, _, _).
