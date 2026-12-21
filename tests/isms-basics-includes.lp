%
% Tests for the libraries that the information security management basics library brings, and for
% evidence that another library replaces (ismsa_evidenceReplacedBy/2 in
% ismsa/calculations/centralControls)
%
% Run with: cyberismo calc run tests/isms-basics-includes.lp
% The test passes when the result is empty.
%
% Test home L13 (ismsa_1ku9a2jb) was created on 2026-12-21 from the templates of that version. It
% answers "yes" only to the ISMS question, and it has no libraries. The information security
% management basics library includes the security response and compliance basics library, so the
% home requires both, and the set-up names the reason of the included library.
%
% This file also declares that the information security management basics library replaces the
% annual security review, as ismsb does for the ISO/IEC 27001 library. It is a separate file,
% because the fact changes the planned evidence of the homes of tests/home-libraries.lp.
%

ismsa_evidenceReplacedBy("ismsa_review_management-review",
    "the information security management basics library").

ismsa_l13(ismsa_1ku9a2jb).

result(("FAIL test home L13 not found")) :-
    ismsa_l13(Home),
    not base_projectCardType(Home, "ismsa/cardTypes/moduleHome").

% L13 requires the included library, because of the ISMS answer

result(("FAIL L13 does not require the security response library")) :-
    ismsa_l13(Home),
    not ismsa_libraryRequirement(Home, "the security response and compliance basics library",
        "you want an ISMS in this programme").

result(("FAIL L13 does not name the including library")) :-
    ismsa_l13(Home),
    not ismsa_libraryNeededBy(Home, "the security response and compliance basics library",
        "Information security management basics").

result(("FAIL the library button of ISMS basics does not add the security response controls")) :-
    ismsa_l13(Home),
    not ismsa_libraryButtonPartToAdd(Home, "the information security management basics library",
        "ismsa/templates/securityResponseAndComplianceControls", _, _).

% The replaced evidence is not planned in a home that requires the replacing library (L1), and it
% is still planned in a home that does not (L4).

ismsa_reviewPlanned(Home) :-
    field(Control, "base/fieldTypes/identifier", "ismsa_control_plan-and-review-isms"),
    ismsa_plannedEvidenceInHome(Control, "ismsa_review_management-review", Home).

ismsa_reviewActivity(Home) :-
    field(Control, "base/fieldTypes/identifier", "ismsa_control_plan-and-review-isms"),
    ismsa_closestHome(Control, Home).

result(("FAIL replaced evidence is planned", Home)) :-
    ismsa_reviewActivity(Home),
    ismsa_libraryRequired(Home, "the information security management basics library"),
    ismsa_reviewPlanned(Home).

result(("FAIL evidence that is not replaced is not planned", Home)) :-
    ismsa_reviewActivity(Home),
    not ismsa_libraryRequired(Home, "the information security management basics library"),
    not ismsa_reviewPlanned(Home).

result(("FAIL the test has no home with the replacing library")) :-
    not ismsa_reviewActivity(Home) : ismsa_libraryRequired(Home,
        "the information security management basics library").
