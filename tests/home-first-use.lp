% Run with: cyberismo calc run tests/home-first-use.lp
% The test passes when "results" is empty and "error" is null. Each result is one failure.
%
% Tests of the first use of the home (E10 P1 to P4): the set-up steps and the switch of the views
% of the home card, the registers in the tree, the areas of work and the next steps of the
% dashboard, the recommended answers, and the button that adds the libraries. The rules are in
% ismsa/calculations/homeSteps, ismsa/calculations/libraryChoice, and
% ismsa/calculations/extensions.
%
% The fixtures are the test homes of tests/home-libraries.lp, under "Test content" > "ISMS home
% library tests", and three more homes:
%
% - Test home L9 (ismsa_test_lib_home-9) was created on 2026-11-26 from the templates of that
%   version. It answers "yes" to NIS2, and "no" to the CRA and AI. The questions about the work
%   are not answered, so they get the recommended answers. It has an owner and a scope
%   description, but no libraries. So only the last set-up step is left.
%
% - Test homes L11 (ismsa_b9ndxx9h) and L12 (ismsa_j2whjt1j) were created on 2026-12-02 from the
%   templates of that version, for the button that adds the libraries. Both answer "yes" to AI
%   and to the asset risks, and "no" to the other questions. L11 has no libraries. L12 has only
%   the asset and risk registers.
%
% The other homes used here:
%
% - L1 has a title, a scope description, an owner, all answers, and all libraries, with the
%   Improvements list. It is set up.
% - L6 has a title and an owner, but no scope description, no answers, and no libraries.
% - L7 has all libraries of its time, but no scope description and no Improvements list.
% - L8 answers "no" to NIS2 and the CRA, so no question has a recommended answer.
% - L5 has a library, but no scope description, one open question, and two library parts that
%   are not added.

ismsa_fuHome("L1", ismsa_g04dsanv).
ismsa_fuHome("L5", ismsa_qu1v00mj).
ismsa_fuHome("L6", ismsa_ny30dov7).
ismsa_fuHome("L7", ismsa_tunfxhm0).
ismsa_fuHome("L8", ismsa_chi8jp44).
ismsa_fuHome("L9", ismsa_cgk8g484).

result(("FAIL fixture missing", Id)) :-
    ismsa_fuHome(Id, Home),
    not ismsa_newHome(Home).

%
% Set-up steps and the view of the home card (E10-D14)
%

ismsa_fuExpectSetUp("L1").
ismsa_fuExpectSetUp("L8").

result(("FAIL home should be set up", Id)) :-
    ismsa_fuExpectSetUp(Id),
    ismsa_fuHome(Id, Home),
    not ismsa_homeSetUp(Home).

result(("FAIL home should not be set up", Id)) :-
    ismsa_fuHome(Id, Home),
    not ismsa_fuExpectSetUp(Id),
    ismsa_homeSetUp(Home).

% The view of the home card (2026-11-29). A home without content shows the set-up. A home that
% is set up or has a library shows the dashboard, and it does not go back to the set-up: its
% open set-up steps show as a notice above the dashboard.
%
% ismsa_fuExpectView(HomeId, View): setUp, dashboard, or notice (the dashboard with the notice)

ismsa_fuExpectView("L1", dashboard).
ismsa_fuExpectView("L8", dashboard).
ismsa_fuExpectView("L5", notice).
ismsa_fuExpectView("L7", notice).
ismsa_fuExpectView("L6", setUp).
ismsa_fuExpectView("L9", setUp).
ismsa_fuExpectView("L11", setUp).
ismsa_fuExpectView("L12", notice).

ismsa_fuView(Home, dashboard) :-
    ismsa_fuHome(_, Home),
    ismsa_homeDashboardView(Home),
    not ismsa_homeSetUpNotice(Home).

ismsa_fuView(Home, notice) :-
    ismsa_fuHome(_, Home),
    ismsa_homeDashboardView(Home),
    ismsa_homeSetUpNotice(Home).

ismsa_fuView(Home, setUp) :-
    ismsa_fuHome(_, Home),
    not ismsa_homeDashboardView(Home),
    not ismsa_homeSetUpNotice(Home).

result(("FAIL view of the home card", Id, Expected)) :-
    ismsa_fuExpectView(Id, Expected),
    ismsa_fuHome(Id, Home),
    not ismsa_fuView(Home, Expected).

result(("FAIL home has no expected view", Id)) :-
    ismsa_fuHome(Id, _),
    not ismsa_fuExpectView(Id, _).

% ismsa_fuExpectNext(HomeId, Step): the next set-up step. Step 2 is the scope description.

ismsa_fuExpectNext("L6", 2).
ismsa_fuExpectNext("L7", 2).
ismsa_fuExpectNext("L9", 5).

result(("FAIL next set-up step", Id, Expected, Actual)) :-
    ismsa_fuExpectNext(Id, Expected),
    ismsa_fuHome(Id, Home),
    ismsa_homeSetUpStepNext(Home, Actual),
    Actual != Expected.

result(("FAIL no next set-up step", Id)) :-
    ismsa_fuExpectNext(Id, _),
    ismsa_fuHome(Id, Home),
    not ismsa_homeSetUpStepNext(Home, _).

result(("FAIL a set-up home has a next set-up step", Id)) :-
    ismsa_fuExpectSetUp(Id),
    ismsa_fuHome(Id, Home),
    ismsa_homeSetUpStepNext(Home, _).

% L9: the title, the scope description, and the owner are set, and the questions are answered
% with the recommended answers. The libraries are missing, so the home is not set up.

ismsa_fuExpectStep("L9", 1, done).
ismsa_fuExpectStep("L9", 2, done).
ismsa_fuExpectStep("L9", 3, done).
ismsa_fuExpectStep("L9", 4, done).
ismsa_fuExpectStep("L9", 5, open).

result(("FAIL set-up step should be done", Id, N)) :-
    ismsa_fuExpectStep(Id, N, done),
    ismsa_fuHome(Id, Home),
    not ismsa_homeSetUpStepDone(Home, N).

result(("FAIL set-up step should not be done", Id, N)) :-
    ismsa_fuExpectStep(Id, N, open),
    ismsa_fuHome(Id, Home),
    ismsa_homeSetUpStepDone(Home, N).

%
% The registers in the tree (E10-D16)
%

% Hidden while the home card shows the set-up, so until the set-up is done or a library is added

ismsa_fuExpectHidden("L6").
ismsa_fuExpectHidden("L9").
ismsa_fuExpectHidden("L11").

result(("FAIL register should be hidden", Id, Card)) :-
    ismsa_fuExpectHidden(Id),
    ismsa_fuHome(Id, Home),
    parent(Card, Home),
    not hiddenInTreeView(Card).

result(("FAIL register should be in the tree", Id, Card)) :-
    ismsa_fuHome(Id, Home),
    not ismsa_fuExpectHidden(Id),
    parent(Card, Home),
    hiddenInTreeView(Card).

result(("FAIL home card should be in the tree", Id)) :-
    ismsa_fuHome(Id, Home),
    hiddenInTreeView(Home).

% An empty register of a new home shows no percentage (E13 B10). The incident register of L7 has
% no incidents.

result(("FAIL empty register has a percentage", Card, Value)) :-
    ismsa_fuHome("L7", Home),
    parent(Card, Home),
    field(Card, "base/fieldTypes/identifier", "ismsa_register_incidents"),
    field(Card, "progress", Value).

result(("FAIL incident register of L7 missing")) :-
    ismsa_fuHome("L7", Home),
    not ismsa_fuIncidentRegister(Home).

ismsa_fuIncidentRegister(Home) :-
    parent(Card, Home),
    field(Card, "base/fieldTypes/identifier", "ismsa_register_incidents").

%
% Dashboard (E10-D15)
%

% L1 has the controls of the five areas, and no AI controls (E20-D18).

ismsa_fuExpectArea("L1", "foundation").
ismsa_fuExpectArea("L1", "evaluation").
ismsa_fuExpectArea("L1", "assets").
ismsa_fuExpectArea("L1", "risks").
ismsa_fuExpectArea("L1", "operations").

result(("FAIL area missing", Id, Area)) :-
    ismsa_fuExpectArea(Id, Area),
    ismsa_fuHome(Id, Home),
    not ismsa_homeAreaProgress(Home, Area, _).

result(("FAIL unexpected area", Id, Area)) :-
    ismsa_fuHome(Id, Home),
    Id = "L1",
    ismsa_homeAreaProgress(Home, Area, _),
    not ismsa_fuExpectArea(Id, Area).

result(("FAIL area value out of range", Id, Area, Value)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeAreaProgress(Home, Area, Value),
    not 0 <= Value <= 100.

% Each tile opens a control of its area, in the same home.

result(("FAIL tile has no control", Id, Area)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeAreaProgress(Home, Area, _),
    not ismsa_fuAreaControl(Home, Area).

ismsa_fuAreaControl(Home, Area) :-
    ismsa_homeAreaControl(Home, Area, Control),
    ismsa_closestHome(Control, Home),
    base_projectCardType(Control, "ismsa/cardTypes/internalControl").

result(("FAIL tile has two controls", Id, Area)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeAreaControl(Home, Area, C1),
    ismsa_homeAreaControl(Home, Area, C2),
    C1 < C2.

% The next steps are numbered 1, 2, 3, ... without gaps, and each one is an open step. The access
% rights review of L1 is OK, so it is not a next step.

result(("FAIL next steps have a gap", Id, Index)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeNextStep(Home, Index, _, _),
    Index > 1,
    not ismsa_fuNextIndex(Home, Index - 1).

ismsa_fuNextIndex(Home, Index) :-
    ismsa_homeNextStep(Home, Index, _, _).

result(("FAIL next step is done", Id, Group, Ordinal)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeNextStep(Home, _, Group, Ordinal),
    ismsa_homeStepDone(Home, Group, Ordinal).

result(("FAIL L1 has no first next step")) :-
    ismsa_fuHome("L1", Home),
    not ismsa_homeNextStep(Home, 1, _, _).

result(("FAIL done step is a next step", "L1", "operations", 4)) :-
    ismsa_fuHome("L1", Home),
    ismsa_homeNextStep(Home, _, "operations", 4).

result(("FAIL access rights review of L1 should be done")) :-
    ismsa_fuHome("L1", Home),
    not ismsa_homeStepDone(Home, "operations", 4).

% The NIS2 tile: L7 has the NIS2 basics library, and L6 does not.

result(("FAIL NIS2 tile missing", "L7")) :-
    ismsa_fuHome("L7", Home),
    not ismsa_homeNis2Progress(Home, _).

result(("FAIL unexpected NIS2 tile", "L6")) :-
    ismsa_fuHome("L6", Home),
    ismsa_homeNis2Progress(Home, _).

% The NIS2 tile comes from the fact table of requirement tiles (E9-D12).

result(("FAIL NIS2 requirement tile missing", "L7")) :-
    ismsa_fuHome("L7", Home),
    not ismsa_homeRequirementsProgress(Home, "ismsa_register_nis2", _).

result(("FAIL requirement tile without a register", Id)) :-
    ismsa_homeRequirementsProgress(Home, Id, _),
    not ismsa_homeRequirementsRegister(Home, Id, _).

result(("FAIL requirement tile without a label", Id)) :-
    ismsa_homeRequirementsProgress(_, Id, _),
    not ismsa_homeRequirementsTile(Id, _, _).

% The groups of steps (E9-D11). Other modules add groups between the groups of ismsa, so the
% keys of the steps must not collide: each group has its own rank, and each ordinal is below 100.

result(("FAIL two step groups have the same rank", G1, G2)) :-
    ismsa_homeStepGroup(G1, Rank, _),
    ismsa_homeStepGroup(G2, Rank, _),
    G1 < G2.

result(("FAIL step ordinal out of range", Group, Ordinal)) :-
    ismsa_homeStep(Group, Ordinal, _, _),
    not 1 <= Ordinal <= 99.

result(("FAIL step group without a rank", Group)) :-
    ismsa_homeStep(Group, _, _, _),
    not ismsa_homeStepGroup(Group, _, _).

result(("FAIL step group without an area", Group)) :-
    ismsa_homeStepGroup(Group, _, _),
    not ismsa_homeStepGroupArea(Group, _).

result(("FAIL two steps have the same key", K)) :-
    ismsa_homeStepKey(G1, O1, K),
    ismsa_homeStepKey(G2, O2, K),
    (G1, O1) < (G2, O2).

%
% Recommended answers (E10-D17)
%

% L9 answers "yes" to NIS2. NIS2 recommends the four questions about the work. The ISMS includes
% the asset risks and the shared work, so these questions have no default and show "Yes, included
% in the ISMS".

ismsa_fuExpectDefault("L9", "fullIsms").
ismsa_fuExpectDefault("L9", "ownServices").

result(("FAIL recommended answer missing", Id, Question)) :-
    ismsa_fuExpectDefault(Id, Question),
    ismsa_fuHome(Id, Home),
    not ismsa_homeAnswer(Home, Question, "yes").

result(("FAIL answer should be the default", Id, Question)) :-
    ismsa_fuExpectDefault(Id, Question),
    ismsa_fuHome(Id, Home),
    not ismsa_answerIsDefault(Home, Question).

result(("FAIL unexpected default", Id, Question)) :-
    ismsa_fuHome(Id, Home),
    ismsa_answerIsDefault(Home, Question),
    not ismsa_fuExpectDefault(Id, Question).

result(("FAIL asset risks should be included", "L9")) :-
    ismsa_fuHome("L9", Home),
    not ismsa_questionIncluded(Home, "assetRisks", _).

result(("FAIL shared work should be included", "L9")) :-
    ismsa_fuHome("L9", Home),
    not ismsa_questionIncluded(Home, "centralWork", "the ISMS").

result(("FAIL included question has an answer", "L9")) :-
    ismsa_fuHome("L9", Home),
    ismsa_homeAnswer(Home, "assetRisks", _).

% The default answers add the libraries to the list of the libraries that the home needs.

ismsa_fuExpectRequired("L9", "the security response and compliance basics library").
ismsa_fuExpectRequired("L9", "the information security management basics library").
ismsa_fuExpectRequired("L9", "the asset and risk management library").
ismsa_fuExpectRequired("L9", "the security operations basics library").
ismsa_fuExpectRequired("L9", "the NIS2 basics library").

result(("FAIL library should be required", Id, Library)) :-
    ismsa_fuExpectRequired(Id, Library),
    ismsa_fuHome(Id, Home),
    not ismsa_libraryRequired(Home, Library).

result(("FAIL library should not be required", Id, Library)) :-
    ismsa_fuHome(Id, Home),
    Id = "L9",
    ismsa_libraryRequired(Home, Library),
    not ismsa_fuExpectRequired(Id, Library).

% A stored answer is an override and wins over the recommendation. L1 and L7 answer all questions
% themselves, so they have no default answers (checked above), and their answers stay.

result(("FAIL stored answer lost", Id, Question)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeQuestion(Question, Field),
    fieldOverride(Home, Field, Value),
    not ismsa_homeAnswer(Home, Question, Value).

%
% The button that adds the libraries (the action macro in ismsa/reports/homeSetUp)
%
% One click adds every missing part of every library that the answers need. The button runs
% its logic program three times, and each run creates the cards that
% ismsa_requiredLibraryPartToAdd/4 gives. The third run creates nothing. It is there for the
% ranks of the registers (tests/home-register-order.lp). The second run is solved after the cards of the first
% run are created. A test sees a home only as it is now, so it checks one run. L12 is the state
% of L11 after the first run, for the register "AI tools". The app test of the pull request
% covers all runs of one click.
%
% ismsa_fuExpectAdd(HomeId, Template, IdentifierOfTheTarget)
%

% L9 needs five libraries and has none. Each of the ten parts has its extension point in the
% home, so the first run adds them all: the controls go to the control register, the registers to the
% home card, and the NIS2 requirements to the compliance register. The security roles wait for the
% second run, because the first run adds their list.

ismsa_fuExpectAdd("L9", "ismsa/templates/securityResponseAndComplianceControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L9", "ismsa/templates/informationSecurityManagementControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L9", "ismsa/templates/informationSecurityManagementRegisters", "ismsa_home").
ismsa_fuExpectAdd("L9", "ismsa/templates/improvementActivity", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L9", "ismsa/templates/assetAndRiskManagementControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L9", "ismsa/templates/assetAndRiskRegisters", "ismsa_home").
ismsa_fuExpectAdd("L9", "ismsa/templates/ownControlList", "ismsa_home").
ismsa_fuExpectAdd("L9", "ismsa/templates/securityOperations", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L9", "ismsa/templates/securityRoleList", "ismsa_home").
ismsa_fuExpectAdd("L9", "ismsa/templates/nis2Requirements", "ismsa_register_compliance").

% L5 has the asset and risk management controls. The click adds only the three parts
% that are missing.

ismsa_fuExpectAdd("L5", "ismsa/templates/assetAndRiskRegisters", "ismsa_home").
ismsa_fuExpectAdd("L5", "ismsa/templates/ownControlList", "ismsa_home").
ismsa_fuExpectAdd("L5", "ismsa/templates/nis2Requirements", "ismsa_register_compliance").

% L11 (ismsa_b9ndxx9h, made on 2026-12-02) answers "yes" to AI and to the asset risks, and has no
% library. The register "AI tools" goes under the supporting assets, which the asset and risk
% registers bring. So the first run does not add the register.

ismsa_fuExpectAdd("L11", "ismsa/templates/assetAndRiskManagementControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L11", "ismsa/templates/assetAndRiskRegisters", "ismsa_home").
ismsa_fuExpectAdd("L11", "ismsa/templates/ownControlList", "ismsa_home").
ismsa_fuExpectAdd("L11", "ismsa/templates/aiUseControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L11", "ismsa/templates/aiActRequirements", "ismsa_register_compliance").

% L12 (ismsa_j2whjt1j, made on 2026-12-02) has the same answers as L11, and it has the asset and
% risk registers. It is the state of L11 after the first run, for the register "AI tools": the
% second run puts the register under the supporting assets. The asset and risk registers are
% not added again.

ismsa_fuExpectAdd("L12", "ismsa/templates/assetAndRiskManagementControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L12", "ismsa/templates/ownControlList", "ismsa_home").
ismsa_fuExpectAdd("L12", "ismsa/templates/aiUseControls", "ismsa_register_central-controls").
ismsa_fuExpectAdd("L12", "ismsa/templates/aiActRequirements", "ismsa_register_compliance").
ismsa_fuExpectAdd("L12", "ismsa/templates/aiToolRegister", "ismsa_register_supporting-assets").

ismsa_fuHome("L11", ismsa_b9ndxx9h).
ismsa_fuHome("L12", ismsa_j2whjt1j).

% L7 has the activity "Handle nonconformities and improvements", but not the Improvements list
% that the activity plans as evidence, as a programme that got the activity from the button of the
% library in version 1.17.0 (E20-D30). The button creates the list on the home card.

ismsa_fuExpectAdd("L7", "ismsa/templates/improvementList", "ismsa_home").

% The homes with expectations get exactly the expected parts. The other homes get no parts: L1
% and L8 have all their libraries, so a second click creates nothing, and L6 has no answers.

ismsa_fuAdd(Id, Template, Point) :-
    ismsa_fuHome(Id, Home),
    ismsa_requiredLibraryPartToAdd(Home, Template, Target, _),
    field(Target, "base/fieldTypes/identifier", Point).

result(("FAIL part is not added", Id, Template, Point)) :-
    ismsa_fuExpectAdd(Id, Template, Point),
    not ismsa_fuAdd(Id, Template, Point).

result(("FAIL part should not be added", Id, Template, Point)) :-
    ismsa_fuAdd(Id, Template, Point),
    not ismsa_fuExpectAdd(Id, Template, Point).

% The target of a part is a card of the same home.

result(("FAIL part goes outside the home", Id, Template, Target)) :-
    ismsa_fuHome(Id, Home),
    ismsa_requiredLibraryPartToAdd(Home, Template, Target, _),
    Target != Home,
    not ismsa_closestHome(Target, Home).

% A part has one target.

result(("FAIL part has two targets", Id, Template)) :-
    ismsa_fuHome(Id, Home),
    ismsa_requiredLibraryPartToAdd(Home, Template, T1, _),
    ismsa_requiredLibraryPartToAdd(Home, Template, T2, _),
    T1 < T2.

% No home, also outside the fixtures of this test, gets a part that it already has, or a part
% of a library that its answers do not need. Otherwise a second click would make copies.

result(("FAIL a part in the home would be added again", Home, Template)) :-
    ismsa_requiredLibraryPartToAdd(Home, Template, _, _),
    ismsa_libraryPartInstalled(Home, Template).

result(("FAIL a part in the home would be added again by the button of the library", Home, Template)) :-
    ismsa_libraryButtonPartToAdd(Home, _, Template, _, _),
    ismsa_libraryPartInstalled(Home, Template).

result(("FAIL part of a library that is not chosen", Home, Template)) :-
    ismsa_requiredLibraryPartToAdd(Home, Template, _, _),
    ismsa_installableExtension(_, Library, Template, _, _),
    not ismsa_libraryRequired(Home, Library).

% The parts under the same parent are created in the order of the libraries
% (ismsa_libraryRank/2).

result(("FAIL order of a part", Id, Template, Order)) :-
    ismsa_fuHome(Id, Home),
    ismsa_requiredLibraryPartToAdd(Home, Template, _, Order),
    ismsa_installableExtension(_, Library, Template, _, _),
    not ismsa_libraryRank(Library, Order).

% The button of one library in the section "Libraries" (ismsa/reports/installLibraries) uses
% ismsa_libraryPartToAdd/4 without the answers. L6 has no answers and no libraries, so each part
% that has its extension point in the home can be added with the button of its library: 12
% parts. The register "AI tools" is not one of them, because L6 has no asset register yet.

result(("FAIL parts of the library buttons of L6", Actual)) :-
    ismsa_fuHome("L6", Home),
    Actual = #count { T : ismsa_libraryPartToAdd(Home, _, T, _) },
    Actual != 12.

result(("FAIL the AI tools register of L6 without an asset register")) :-
    ismsa_fuHome("L6", Home),
    ismsa_libraryPartToAdd(Home, _, "ismsa/templates/aiToolRegister", _).

% The button of a library also adds the libraries that the library includes
% (ismsa_libraryButtonPartToAdd/5). AI use basics includes asset and risk management. In L11,
% the button of AI use basics adds the parts of both libraries. In L12, which has the asset and
% risk registers, it also adds the register "AI tools". The button of asset and risk management
% adds only its own parts.
%
% ismsa_fuExpectButton(HomeId, Library, Template)

ismsa_fuExpectButton("L11", "the AI use basics library", "ismsa/templates/aiUseControls").
ismsa_fuExpectButton("L11", "the AI use basics library", "ismsa/templates/aiActRequirements").
ismsa_fuExpectButton("L11", "the AI use basics library", "ismsa/templates/assetAndRiskManagementControls").
ismsa_fuExpectButton("L11", "the AI use basics library", "ismsa/templates/ownControlList").
ismsa_fuExpectButton("L11", "the AI use basics library", "ismsa/templates/assetAndRiskRegisters").
ismsa_fuExpectButton("L11", "the asset and risk management library", "ismsa/templates/assetAndRiskManagementControls").
ismsa_fuExpectButton("L11", "the asset and risk management library", "ismsa/templates/ownControlList").
ismsa_fuExpectButton("L11", "the asset and risk management library", "ismsa/templates/assetAndRiskRegisters").

ismsa_fuExpectButton("L12", "the AI use basics library", "ismsa/templates/aiUseControls").
ismsa_fuExpectButton("L12", "the AI use basics library", "ismsa/templates/aiActRequirements").
ismsa_fuExpectButton("L12", "the AI use basics library", "ismsa/templates/aiToolRegister").
ismsa_fuExpectButton("L12", "the AI use basics library", "ismsa/templates/assetAndRiskManagementControls").
ismsa_fuExpectButton("L12", "the AI use basics library", "ismsa/templates/ownControlList").
ismsa_fuExpectButton("L12", "the asset and risk management library", "ismsa/templates/assetAndRiskManagementControls").
ismsa_fuExpectButton("L12", "the asset and risk management library", "ismsa/templates/ownControlList").

ismsa_fuButton(Id, Library, Template) :-
    ismsa_fuHome(Id, Home),
    ismsa_libraryButtonPartToAdd(Home, Library, Template, _, _).

result(("FAIL library button does not add a part", Id, Library, Template)) :-
    ismsa_fuExpectButton(Id, Library, Template),
    not ismsa_fuButton(Id, Library, Template).

result(("FAIL library button adds a part", Id, Library, Template)) :-
    ismsa_fuExpectButton(Id, Library, _),
    ismsa_fuButton(Id, Library, Template),
    not ismsa_fuExpectButton(Id, Library, Template).

% A part keeps the order of its own library, also in the button of a library that includes it.

result(("FAIL order of a button part", Home, Library, Template, Order)) :-
    ismsa_libraryButtonPartToAdd(Home, Library, Template, _, Order),
    ismsa_installableExtension(_, PartLibrary, Template, _, _),
    ismsa_libraryRank(PartLibrary, Rank),
    Order != Rank.

%
% The answers that the set-up shows (ismsa_homeShownAnswer/3)
%
% L1 and L7 answer "yes" to the ISMS, and they also store an answer to the asset risks. The ISMS
% includes the asset risks, so the set-up shows "included in the ISMS" and not the stored answer.
% L8 answers "yes" to AI and "no" to the ISMS and to the asset risks. AI use basics includes the
% asset risks, so the set-up shows "included in AI use basics". No home shows two answers to
% one question.
%

result(("FAIL two shown answers", Home, Question, A1, A2)) :-
    ismsa_homeShownAnswer(Home, Question, A1),
    ismsa_homeShownAnswer(Home, Question, A2),
    A1 < A2.

ismsa_fuExpectShown("L1", "assetRisks", "included in the ISMS").
ismsa_fuExpectShown("L7", "assetRisks", "included in the ISMS").
ismsa_fuExpectShown("L1", "fullIsms", "yes").
ismsa_fuExpectShown("L8", "assetRisks", "included in AI use basics").
ismsa_fuExpectShown("L8", "aiUse", "yes").

result(("FAIL shown answer", Id, Question, Text)) :-
    ismsa_fuExpectShown(Id, Question, Text),
    ismsa_fuHome(Id, Home),
    not ismsa_homeShownAnswer(Home, Question, Text).

% The fixtures have the case that the rule is for: a stored answer to an included question.

result(("FAIL fixture without a stored answer to an included question")) :-
    not ismsa_fuStoredAndIncluded.

ismsa_fuStoredAndIncluded :-
    ismsa_fuHome("L1", Home),
    ismsa_homeAnswer(Home, "assetRisks", _),
    ismsa_questionIncluded(Home, "assetRisks", _).

% The question about ISO/IEC 27001 shows only when a module gives it a library (E20-D22). No
% module of this project gives one, so the home asks seven questions, and L1 and L8 stay set up.
% tests/framework-library.lp tests the question with a library.

result(("FAIL ISO/IEC 27001 question without a library")) :-
    ismsa_homeQuestion("iso27001", _).

result(("FAIL ISO/IEC 27001 question in the set-up without a library", Id)) :-
    ismsa_fuHome(Id, Home),
    ismsa_homeQuestionDone(Home, "iso27001").

%
% The default title of the governance programme (E16-D11)
%
% Step 1 of the set-up is done when the programme has a name. The old default title
% "ISMS home for (scope)" and the new one "Untitled governance programme" both mean "not
% named". The fixtures are facts: three new homes that differ only in the title.
%

ismsa_fuTitleHome("ismsa_test_fu_title_new", "Untitled governance programme", "not named").
ismsa_fuTitleHome("ismsa_test_fu_title_old", "ISMS home for (scope)", "not named").
ismsa_fuTitleHome("ismsa_test_fu_title_named", "Governance programme of Example Ltd", "named").

projectCard(Home) :- ismsa_fuTitleHome(Home, _, _).
card(Home) :- ismsa_fuTitleHome(Home, _, _).
field(Home, "cardType", "ismsa/cardTypes/moduleHome") :- ismsa_fuTitleHome(Home, _, _).
field(Home, "base/fieldTypes/identifier", "ismsa_home") :- ismsa_fuTitleHome(Home, _, _).
field(Home, "title", Title) :- ismsa_fuTitleHome(Home, Title, _).

result(("FAIL step 1 is done for a programme that is not named", Title)) :-
    ismsa_fuTitleHome(Home, Title, "not named"),
    ismsa_homeSetUpStepDone(Home, 1).

result(("FAIL no denial of Content ready for a programme that is not named", Title)) :-
    ismsa_fuTitleHome(Home, Title, "not named"),
    not transitionDenied(Home, "Content ready", "Name the governance programme").

result(("FAIL step 1 is not done for a named programme", Title)) :-
    ismsa_fuTitleHome(Home, Title, "named"),
    not ismsa_homeSetUpStepDone(Home, 1).

result(("FAIL denial of Content ready for a named programme", Title)) :-
    ismsa_fuTitleHome(Home, Title, "named"),
    transitionDenied(Home, "Content ready", "Name the governance programme").
