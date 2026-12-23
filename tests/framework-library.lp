%
% Tests for the framework libraries of other modules (ismsa_frameworkLibrary/3 in
% ismsa/calculations/libraryChoice)
%
% Run with: cyberismo calc run tests/framework-library.lp
% The test passes when the result is empty.
%
% This file declares a library as another module would, for example eucra for the CRA. It is a
% separate file, because the library changes the library choice of the test homes of
% tests/home-libraries.lp.
%

ismsa_frameworkLibrary("cra", "the test CRA library", "Test CRA library").
ismsa_libraryRank("the test CRA library", 9).
ismsa_libraryCoverage("the test CRA library", "The test requirements.", "Nothing else.").

% The test homes of the library tests:
% L1 answers "no" to the CRA, L4 and L5 answer "yes", and L6 has no answers.

ismsa_fwTestHome("L1", ismsa_g04dsanv).
ismsa_fwTestHome("L4", ismsa_l866q2o1).
ismsa_fwTestHome("L5", ismsa_qu1v00mj).
ismsa_fwTestHome("L6", ismsa_ny30dov7).

% ismsa_fwExpect(Home, State, Reason)

ismsa_fwExpect("L1", "notNeeded", "The CRA does not apply.").
ismsa_fwExpect("L4", "required", "the CRA applies").
ismsa_fwExpect("L5", "required", "the CRA applies").
ismsa_fwExpect("L6", "undecided", "").

% ismsa_fwState(Home, State, Reason)

ismsa_fwState(Id, "required", Reason) :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryRequirement(Home, "the test CRA library", Reason).

ismsa_fwState(Id, "notNeeded", Reason) :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryNotNeeded(Home, "the test CRA library", Reason).

ismsa_fwState(Id, "undecided", "") :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryUndecided(Home, "the test CRA library").

result(("FAIL test home not found", Id)) :-
    ismsa_fwTestHome(Id, Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

result(("FAIL framework library state", Id, State, Reason)) :-
    ismsa_fwExpect(Id, State, Reason),
    not ismsa_fwState(Id, State, Reason).

result(("FAIL unexpected framework library state", Id, State, Reason)) :-
    ismsa_fwState(Id, State, Reason),
    not ismsa_fwExpect(Id, State, Reason).

% The framework library is a choice library with its title

result(("FAIL framework library is not a choice library")) :-
    not ismsa_choiceLibrary("the test CRA library", "Test CRA library").

% A required library that is not in the home keeps the library choice open

result(("FAIL library choice complete without the framework library")) :-
    ismsa_libraryChoiceComplete(ismsa_l866q2o1).

% The framework library adds nothing to the NIS2 question

result(("FAIL framework library added by another question", Question)) :-
    ismsa_questionAdds(Question, "the test CRA library", _),
    Question != "cra".

% A required library without a rank is created after the libraries that have one: the button
% that adds the libraries gives its parts the order 1000 (ismsa_requiredLibraryPartToAdd/4 in
% ismsa/calculations/homeSteps). This test library has a part and no ismsa_libraryRank fact.

ismsa_frameworkLibrary("cra", "the test library without a rank", "Test library without a rank").

ismsa_installableExtension(
    "ismsa_register_compliance",
    "the test library without a rank",
    "ismsa/templates/testLibraryWithoutRank",
    "Add the test library without a rank",
    "ismsa_test_library-without-rank"
).

result(("FAIL order of a library without a rank", Id)) :-
    ismsa_fwExpect(Id, "required", _),
    ismsa_fwTestHome(Id, Home),
    not ismsa_requiredLibraryPartToAdd(Home, "ismsa/templates/testLibraryWithoutRank", _, 1000).

%
% The question about ISO/IEC 27001 (E20-D22)
%
% The home asks the question only when a module gives it a library, as ismsb does. This file
% declares a test library for it, and sets the answers of three test homes here: L1 answers
% "no", L4 answers "yes", and L6 has no answer. L8 (ismsa_chi8jp44) is set up without the
% question, and has no answer either. tests/home-first-use.lp checks that the question is not
% asked without a library.

ismsa_frameworkLibrary("iso27001", "the test ISO library", "Test ISO library").
ismsa_libraryRank("the test ISO library", 8).

field(ismsa_g04dsanv, "ismsa/fieldTypes/homeIso27001", "no").
field(ismsa_l866q2o1, "ismsa/fieldTypes/homeIso27001", "yes").

ismsa_fwIsoExpect("L1", "notNeeded", "You do not aim for ISO/IEC 27001 certification.").
ismsa_fwIsoExpect("L4", "required", "you aim for ISO/IEC 27001 certification").
ismsa_fwIsoExpect("L6", "undecided", "").

ismsa_fwIsoState(Id, "required", Reason) :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryRequirement(Home, "the test ISO library", Reason).

ismsa_fwIsoState(Id, "notNeeded", Reason) :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryNotNeeded(Home, "the test ISO library", Reason).

ismsa_fwIsoState(Id, "undecided", "") :-
    ismsa_fwTestHome(Id, Home),
    ismsa_libraryUndecided(Home, "the test ISO library").

result(("FAIL ISO library state", Id, State, Reason)) :-
    ismsa_fwIsoExpect(Id, State, Reason),
    not ismsa_fwIsoState(Id, State, Reason).

result(("FAIL unexpected ISO library state", Id, State, Reason)) :-
    ismsa_fwIsoState(Id, State, Reason),
    ismsa_fwIsoExpect(Id, _, _),
    not ismsa_fwIsoExpect(Id, State, Reason).

result(("FAIL no ISO/IEC 27001 question with a library")) :-
    not ismsa_homeQuestion("iso27001", "ismsa/fieldTypes/homeIso27001").

result(("FAIL ISO library added by another question", Question)) :-
    ismsa_questionAdds(Question, "the test ISO library", _),
    Question != "iso27001".

% An answer, also "no", answers the question. A home without an answer has an open question,
% so a home that was set up before the library shows the notice of open steps.

result(("FAIL ISO/IEC 27001 question not done", Home)) :-
    ismsa_homeAnswer(Home, "iso27001", _),
    not ismsa_homeQuestionDone(Home, "iso27001").

result(("FAIL ISO/IEC 27001 question done without an answer")) :-
    ismsa_homeQuestionDone(ismsa_chi8jp44, "iso27001").

result(("FAIL home set up without an answer to the ISO/IEC 27001 question")) :-
    ismsa_homeSetUp(ismsa_chi8jp44).

result(("FAIL no notice of the open ISO/IEC 27001 question")) :-
    not ismsa_homeSetUpNotice(ismsa_chi8jp44).
