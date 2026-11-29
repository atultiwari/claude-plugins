# Filling the templates

Fill each `{{NAME}}` from the answers (question numbers from questions.md). Write full sentences where a rule is
expected. After filling, search the written files for `{{`; none may remain.

| Placeholder | From | How to fill |
|---|---|---|
| PROJECT_NAME, PROJECT_PATH | Q20 | Folder name; absolute path |
| TARGET_NAME | Q2 | The app's name, or its URL for a website |
| PLATFORM, FRAMEWORK_NOTE | Q1 | FRAMEWORK_NOTE like ", Flutter", or empty |
| ARTIFACTS | Q2 | Every path, URL or device given |
| RIGHT_TO_STUDY, CONSENT_LINE | Q3 | CONSENT_LINE: one sentence, e.g. "The owner has given consent." |
| SOURCE_CODE_RULE, SOURCE_LINE | Q4 | e.g. "Not available; do not look for it or ask for it." |
| GOAL_SHORT, GOAL_LONG | Q5 | SHORT without an article ("black-box rebuild"); LONG one or two sentences |
| SCOPE_RULE | Q6 | "The whole app." / "Selected features, chosen after the census." / "Features X, Y added to <project> on branch rea/<name>." |
| SCOPE_CHECKPOINT | Q6 | For selected features: "At this checkpoint the user picks the features to build; mark the rest out of scope in LEDGER.md." Otherwise empty |
| STACK_RULE | Q7 | e.g. "same framework family as the original, decided after reconnaissance" |
| PUBLISH_RULE, BRANCH_RULE | Q8 | BRANCH_RULE e.g. "Work on branch `pending`; only verified features go to `main`." or empty |
| FIDELITY_RULE | Q9 | e.g. "two modes: 'Match the original' reproduces it exactly; 'Corrected' (the default) fixes proven errors." |
| CORRECTED_MODE_NOTE | Q9 | Two modes: " in the corrected mode; the matching mode keeps the original's result". Faithful: " only if the user later asks; by default it is reproduced". Corrected: empty |
| FIXES_PAGE_RULE | Q10 | Yes: "The rebuild has a page listing every error it corrects, generated from DIFFERENCES.md." No or later: empty |
| VERIFY_DEPTH | Q11 | staged / full / sampled (N cases per feature) / later / none, with one sentence of what it means |
| MATCHING_RULE | Q12 | e.g. "exact: text and data equal; tolerances only where measured and explained" |
| INTERFACES_SHORT | Q13 | "CLI and MCP server" / "CLI" / "MCP server" / "none" |
| INTERFACES_STAGE | Q13 | With interfaces: "Before the first batch, add the interface layer with the `rea-interfaces` skill: one core function per feature, called by the UI, the CLI (JSON out) and the MCP server. Each new feature adds its CLI command and MCP tool in the same commit; comparison tests call the CLI." Without: "Not part of this project." |
| ROADMAP_RULE | Q14 | Yes: "Then write docs/ROADMAP.md with the `rea-roadmap` skill." No: empty |
| BUILD_STAGE | Q5, Q6 | Rebuild: "Set up app/ with a check script. Build a few features at a time, each through the core function, recording where each behaviour was learned. Checkpoint after each batch. New features beyond the original only after the faithful ones are verified, marked as new in LEDGER.md." Document only: "Not part of this project (documentation only)." Audit: "Build a test harness in harness/ that runs the case set on each app and records results with app versions; no rebuild." Into-existing: the rebuild text, plus "inside the existing project's structure and conventions." |
| CASES_NOTE | Q1, Q5 | Inputs that hit edge conditions (boundaries, time zones, empty and very long values, unusual locales) for apps; routes x viewports for websites |
| ENVIRONMENT, PROTECTED, ENV_READY_NOTE | Q15 | ENV_READY_NOTE e.g. " and the VM 'Win-Test' is running" |
| OBSERVER_NOTE | Q15 | VMs, devices, other computers: "A separate observer session drives the original; the main session never drives it directly. One capture run at a time per machine." Web or this computer: "Captures may be made in this session." |
| MACHINES_RULE | Q16 | One machine: empty. Several: "Machines are listed in docs/MACHINES.md. The coordinator holds the repository; workers run the original. Add or release workers with the `rea-machines` skill." |
| MACHINES_ROWS | Q16 | One table row per machine: name, role, OS, reached via, runs, notes |
| ACCOUNTS_RULE | Q17 | |
| WRITES_RULE | Q18 | "never" / "only to <test backend>" / "ask each time" |
| DEBUG_AIDS_RULE | Q19 | "report and ask" / "allowed" / "never use" |
| ASSETS_RULE | Q3, Q8 | Reuse of the original's text and images only with the right to; otherwise "Do not reuse the original's assets; use placeholders." |
| PLATFORM_MODULE | Q1 | Text of the matching platforms/*.md. Where it lists tools by framework, keep only this framework's line (all when unknown) |
| DOMAIN_MODULE | Q4 | Text of domains/medical.md with its MED_* filled, for health care; otherwise remove the line |
| MED_KIND, MED_DATA_RULE, MED_ETHICS_RULE, MED_INTENDED_USE, MED_DISCLOSURE_RULE, MED_PUBLICATION | Q23-Q27 | See domains/medical.md |
| DOMAIN_STATUS | Q23-Q27 | Health care: "- Ethics: …; data: …; publication plan in docs/PUBLICATION.md." Otherwise remove the line |
| ANSWERS_LIST | all | Each question and the answer, one line each |
| DATE | today | YYYY-MM-DD |
| END_NOTE | Q4 | e.g. "That is the moment to compare with the source yourself." or empty |
