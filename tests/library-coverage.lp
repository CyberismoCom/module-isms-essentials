% Run with: cyberismo calc run tests/library-coverage.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% Tests for the texts of the libraries in a programme (ismsa/calculations/homeLibraries and
% ismsa/calculations/libraryChoice):
%
% - the text "Does not cover" of a library when the programme has the library of a framework
%   (ismsa_homeLibraryNotCovered, E20 I5)
% - the reasons of a library that is added only because other libraries include it
%   (ismsa_libraryNeededBy, E20 I6)
%
% This file declares a library for ISO/IEC 27001 as ismsb does. It is a separate file, because the
% library changes the library choice of the test homes of tests/home-libraries.lp. Test home L4
% (ismsa_l866q2o1) has the library, and L1 (ismsa_g04dsanv) does not.

ismsa_frameworkLibrary("iso27001", "the test ISO library", "Test ISO library").
ismsa_libraryAdded(ismsa_l866q2o1, "the test ISO library").

ismsa_lcHome(ismsa_l866q2o1; ismsa_g04dsanv; ismsa_chi8jp44; ismsa_b9ndxx9h).

result(("FAIL test home not found", Home)) :-
    ismsa_lcHome(Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

% Each library has one text "Does not cover" in each programme

result(("FAIL library has no text Does not cover", Home, Library)) :-
    ismsa_lcHome(Home),
    ismsa_libraryCoverage(Library, _, _),
    not ismsa_homeLibraryNotCovered(Home, Library, _).

result(("FAIL library has more than one text Does not cover", Home, Library)) :-
    ismsa_lcHome(Home),
    ismsa_libraryCoverage(Library, _, _),
    #count { Text : ismsa_homeLibraryNotCovered(Home, Library, Text) } > 1.

% A programme with the ISO library gets the text of the framework. Another programme keeps the
% text that asks to add the library.

result(("FAIL text without the framework library", Library)) :-
    ismsa_libraryCoverageWithFramework(Library, "iso27001", Text),
    not ismsa_homeLibraryNotCovered(ismsa_l866q2o1, Library, Text).

result(("FAIL text with the framework library in a programme without it", Library)) :-
    ismsa_libraryCoverageWithFramework(Library, "iso27001", Text),
    ismsa_homeLibraryNotCovered(ismsa_g04dsanv, Library, Text).

result("FAIL the text of a programme with the library asks to add it") :-
    ismsa_homeLibraryNotCovered(ismsa_l866q2o1, "the information security management basics library", Text),
    ismsa_libraryCoverage("the information security management basics library", _, Text).

result("FAIL no text with the framework library") :-
    not ismsa_libraryCoverageWithFramework(_, "iso27001", _).

% The reason "needed by" (step 5 of the guided set-up). L8 (ismsa_chi8jp44) answers "yes" only to
% the AI question, so the asset and risk management library is needed by AI use basics. L11
% (ismsa_b9ndxx9h) also answers "yes" to the question about the asset risks, so the library has no
% such reason.

ismsa_lcExpectNeededBy(ismsa_chi8jp44, "the asset and risk management library", "AI use basics").

% Two libraries that include the same library each give a reason. The test ISO library includes the
% asset and risk management library, as the ISO/IEC 27001 library of ismsb does. The test home
% ismsa_lcTwoIncluders answers "yes" to ISO/IEC 27001 and to the AI question only, so the asset
% and risk management library is needed by both libraries.

ismsa_libraryIncludes("the test ISO library", "the asset and risk management library").
ismsa_homeAnswer(ismsa_lcTwoIncluders, "iso27001", "yes").
ismsa_homeAnswer(ismsa_lcTwoIncluders, "aiUse", "yes").

ismsa_lcExpectNeededBy(ismsa_lcTwoIncluders, "the asset and risk management library", "AI use basics").
ismsa_lcExpectNeededBy(ismsa_lcTwoIncluders, "the asset and risk management library", "Test ISO library").

result(("FAIL library has no reason needed by", Home, Library, Title)) :-
    ismsa_lcExpectNeededBy(Home, Library, Title),
    not ismsa_libraryNeededBy(Home, Library, Title).

ismsa_lcNeededByHome(Home) :- ismsa_lcHome(Home).
ismsa_lcNeededByHome(ismsa_lcTwoIncluders).

result(("FAIL unexpected reason needed by", Home, Library, Title)) :-
    ismsa_lcNeededByHome(Home),
    ismsa_libraryNeededBy(Home, Library, Title),
    not ismsa_lcExpectNeededBy(Home, Library, Title).
