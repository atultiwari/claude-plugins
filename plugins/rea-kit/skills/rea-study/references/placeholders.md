# Filling the templates

Fill each `{{NAME}}` from the answers (question numbers from questions.md). Write full sentences where a rule is
expected. After filling, search the written files for `{{`; none may remain.

| Placeholder | From | How to fill |
|---|---|---|
| PROJECT_NAME, PROJECT_PATH | Q20 | Folder name; absolute path |
| TARGET_NAME | Q2 | The app's name, or its URL for a website |
| PLATFORM, FRAMEWORK_NOTE | Q1 | FRAMEWORK_NOTE like ", Flutter", or empty |
| ARTIFACTS | Q2 | Every path, URL or device given |
| RIGHT_TO_STUDY, CONSENT_LINE | Q3 | CONSENT_LINE: one sentence, e.g. "The developer, Dr. X, gave an informal OK on <date>: full permission for the study; only publishing, sharing builds outside the user's devices and other use of the clean copy wait for written permission." |
| SOURCE_CODE_RULE, SOURCE_LINE | Q4 | e.g. "Not available; do not look for it or ask for it." |
| GOAL_SHORT, GOAL_LONG | Q5 | SHORT without an article ("black-box rebuild", "capability study"); LONG one or two sentences (for a capability study: the capability and the user's product) |
| SCOPE_RULE | Q6 | "The whole app." / "Selected features, chosen after the census." / "Features X, Y added to <project> on branch rea/<name>." |
| SCOPE_CHECKPOINT | Q6 | For selected features: "At this checkpoint the user picks the features to build; mark the rest out of scope in LEDGER.md." Otherwise empty |
| TARGET_PLATFORM_RULE | Q7 | e.g. "Windows, as the original." / "macOS (the original is Windows-only)." / "Windows, macOS and Linux from one code base." / "A command-line tool for macOS and Linux." |
| PORTING_RULE | Q7 | Empty when the target platform is the original's. Otherwise a "## Porting" section: "The rebuild targets <platforms>, the original <platform>. In Stage 1 list every platform-specific behaviour of the original (file locations, settings storage such as the registry, fonts and text rendering, display scaling, keyboard shortcuts, line endings, paths, case sensitivity, locale and time zone handling, native libraries, installers) in docs/PORTING.md with the equivalent on each target. Verification compares outputs (data, text, files), not pixels, across platforms; record each unavoidable platform difference in DIFFERENCES.md as a convention." |
| CAPABILITY_RULE | Q5 | Empty unless the goal is a capability study. Then a "## Capability study" section: "Only <capability> is studied from the original; the product is the user's own design: <user's description>. Stage 2's census covers the capability and what it depends on (inputs, settings, data, libraries, algorithms), not the whole app. The original's UI is not copied. Verification compares the capability's outputs on the same inputs (e.g. same audio files in, same text out); the user's own features have ordinary tests and are marked 'own design' in LEDGER.md." |
| STACK_RULE | Q7b | e.g. "same framework family as the original, decided after reconnaissance" |
| PUBLISH_RULE, BRANCH_RULE | Q8 | BRANCH_RULE e.g. "Work on branch `pending`; only verified features go to `main`." or empty |
| FIDELITY_RULE | Q9 | e.g. "two modes: 'Match the original' reproduces it exactly; 'Corrected' (the default) fixes proven errors." |
| CORRECTED_MODE_NOTE | Q9 | Two modes: " in the corrected mode; the matching mode keeps the original's result". Faithful: " only if the user later asks; by default it is reproduced". Corrected: empty |
| FIXES_PAGE_RULE | Q10 | Yes: "The rebuild has a page listing every error it corrects, generated from DIFFERENCES.md." No or later: empty |
| VERIFY_DEPTH | Q11 | staged / full / sampled (N cases per feature) / later / none, with one sentence of what it means |
| MATCHING_RULE | Q12 | e.g. "exact: text and data equal; tolerances only where measured and explained" |
| INTERFACES_SHORT | Q13 | "CLI and MCP server" / "CLI" / "MCP server" / "none" |
| INTERFACES_STAGE | Q13 | With interfaces: "Before the first batch, add the interface layer with the `rea-interfaces` skill: one core function per feature, called by the UI, the CLI (JSON out) and the MCP server. Each new feature adds its CLI command and MCP tool in the same commit; comparison tests call the CLI." Without: "Not part of this project." |
| ROADMAP_RULE | Q14 | Yes: "Then write docs/ROADMAP.md with the `rea-roadmap` skill." No: empty |
| BUILD_STAGE | Q5, Q6 | Rebuild: "Set up app/ with a check script. Build a few features at a time, each through the core function, recording where each behaviour was learned. Checkpoint after each batch. New features beyond the original only after the faithful ones are verified, marked as new in LEDGER.md." Document only: "Not part of this project (documentation only)." Audit: "Build a test harness in harness/ that runs the case set on each app and records results with app versions; no rebuild." Into-existing: the rebuild text, plus "inside the existing project's structure and conventions." Capability study: "Build the capability first as a core library matching the original on the case set, then the user's product around it (form, features) in batches; own-design features are tested on their own and marked 'own design' in LEDGER.md." |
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
| TESTING_RULE | Q22b | Locally only: "Under no circumstances run tests or builds on GitHub: no GitHub Actions or other hosted CI, and never add `.github/workflows` files. All tests, checks and builds run locally on the project's machines through `scripts/check.sh`; a git pre-push hook runs it, so nothing untested is pushed. GitHub only stores the code." GitHub Actions allowed: "Hosted CI may run the same `scripts/check.sh`; still run it locally before every push." Both: "Run `scripts/check.sh` locally before every push (pre-push hook); hosted CI runs it too." |
| TESTING_SHORT | Q22b | "locally only (no GitHub CI)" / "GitHub Actions allowed" / "locally and on GitHub Actions" |
| ANSWERS_LIST | all | Each question and the answer, one line each |
| DATE | today | YYYY-MM-DD |
| END_NOTE | Q4 | e.g. "That is the moment to compare with the source yourself." or empty |
