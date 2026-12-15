---
name: rea-study
description: Set up a reverse-engineering study of an app with REA, as a new project folder with rules, stages and status files. Use when someone wants to study, clone, document, port or audit an app (web, Android, iOS, Windows, macOS, Electron, game), rebuild only some of its features, bring one feature into an existing project, learn how it does one thing to build their own different product around it, rebuild it for another OS or cross-platform, or adopt a study that was started without this kit.
---

# rea-study: set up a study

This skill only sets the project up. It does not study the target in this session.

Files in this skill's folder (paths relative to this SKILL.md):
- `references/questions.md`: the guided questions, in rounds.
- `references/placeholders.md`: how each answer fills the templates.
- `references/templates/`: `CLAUDE.md.tmpl`, `STATUS.md.tmpl`, `START_HERE.md.tmpl`, `ANSWERS.md.tmpl`,
  `DIFFERENCES.md.tmpl`, `MACHINES.md.tmpl`.
- `references/platforms/*.md`: one module per platform (allowed evidence, REA tools, how the original is driven).
- `references/domains/medical.md`: extra rules for health-care software.

## 1. Pick the mode

Read the user's message and choose one, asking only if it is unclear. Separately, the rebuild's target
platform may differ from the original's (a Windows app rebuilt for macOS, or cross-platform); the questions cover it.

- **new**: a new project folder for a study of the target (whole app or selected features).
- **into-existing**: study one or a few features of the target and add them to a project the user already has.
  The study files go in a `rea/` folder inside that project, and the work happens on a new branch.
- **capability**: the user wants to learn how the target does one thing (for example how a GUI app transcribes
  speech) and build their own, different product around it (for example a CLI with batch processing). Only that
  capability is studied and verified; the rest is the user's design. Use the new or into-existing layout.
- **adopt**: a study already exists without this kit (its own notes, captures, code). Read what is there, map it
  onto the kit's layout (status, answers, differences register, machines), and write only the missing files.
  Never move or rewrite the user's existing files without asking.

## 2. Ask the questions

Follow `references/questions.md`. Use the AskUserQuestion tool, at most 4 questions per call, with sensible
options (the user can always type "Other"). Skip anything the user's message already answers. Rounds that do not
apply (for example the rebuild rounds for an audit) are skipped. Never ask for a password or a key.

If the goal is a security audit with active testing (hooking, patching, getting around protections, DRM,
server tests) and the deliverable is a report to the owner, use the `rea-security` skill instead: it adds the
security stages (and, for an owner the user does not know, the itemised checklist).

The owner's informal OK: when the user says the app's owner, developer or decision maker gave an informal OK,
follow `../rea-security/references/owner-ok.md`. It is full permission for the study, including running the
original on rooted or patched devices, hooking, modding and getting past licence or anti-tamper checks to
observe it. Do not ask for the checklist. Only publishing, sharing builds outside the user's own devices, and
any other use of the clean copy wait for written permission (a signed contract and checklist).

If the user has no right to study the target (none of: their own software, the owner's consent, a licence that
allows it, interoperability where the law allows), stop and explain that the kit is only for software they may
study.

## 3. Confirm

Show a compact summary, one line per answer, and wait for the user to confirm or correct it. Create nothing
before that.

## 4. Create the project

1. Folder layout (new mode; for into-existing, the same under `<project>/rea/`):
   `docs/`, `cleanroom/fixtures/`, `cleanroom/requests/`, `cleanroom/shots/`, `analysis/`, and `app/` when
   rebuilding.
2. `CLAUDE.md` from `references/templates/CLAUDE.md.tmpl`: fill every `{{PLACEHOLDER}}` as
   `references/placeholders.md` says; insert the platform module and, for health care, the medical module;
   delete sections that do not apply and say which in the summary. No `{{` may remain: search to check.
   For into-existing mode, write the rules to `rea/RULES.md` and add one line to the project's existing
   `CLAUDE.md` pointing to it, instead of replacing it.
3. `docs/STATUS.md`, `START_HERE.md`, `docs/ANSWERS.md`, `docs/DIFFERENCES.md` and, when more than one machine
   is planned, `docs/MACHINES.md`, from their templates.
4. Health care only: short starter files `docs/PUBLICATION.md`, `docs/HAZARDS.md` (hazard, severity, control,
   test), `docs/REFERENCES.md` and, for audits, `docs/DISCLOSURE.md`.
5. Git, unless the user said no: `git init -b main` (new mode) or a new branch `rea/<feature>` (into-existing),
   a `.gitignore` that keeps out the original's binaries and installers (`*.apk *.aab *.ipa *.exe *.msi *.dmg
   *.app/`), large raw captures unless the user wants them tracked, `.env*`, dependency and build folders, and
   for health care any patient data. First commit: `chore: project set up with rea-kit`, ending with the
   attribution line the session asks for. When the rebuild uses a pending/main scheme, also create `pending`.
6. Local checks (every project): `scripts/check.sh` that runs the project's lint, type checks and tests (a stub
   that prints "no checks yet" and exits 0 until the stack is chosen, then filled in Stage 1), and a git pre-push
   hook in `.githooks/pre-push` that runs it, enabled with `git config core.hooksPath .githooks`. When tests run
   locally only (Q22b), never create `.github/workflows/` or any other hosted-CI configuration, and say so in the
   summary.
7. GitHub only if the user chose it (that answer is the go-ahead for that one repository): check
   `gh auth status`; if gh is missing or signed out, give the user the command and skip. Otherwise
   `gh repo create <owner>/<name> --private|--public --source . --remote origin --push`. Never change an existing
   repository's visibility; if the name is taken, ask. Recommend private: a public repository shows the study of
   someone else's app.

## 5. Hand over

Tell the user where the folder is and what each file is for, the git and GitHub state, and the next step: open a
new Claude Code session in the folder (with REA connected) and paste the prompt from `START_HERE.md`. After each
checkpoint they answer in plain words; "go on" means the next step in `docs/STATUS.md`.

If machines beyond this one are planned, mention the `rea-machines` skill for adding them when the study needs
them. If verification was set to later or sampled, mention `rea-verify` for deepening it.
