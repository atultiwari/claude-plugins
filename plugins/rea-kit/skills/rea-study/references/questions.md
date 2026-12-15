# Guided questions

Ask in this order, skipping what the user already said. Say why a question matters when it is not obvious.

## Round 1: the target
1. Platform of the original: web app or website | Android | iOS | Windows | macOS | Electron/desktop web |
   game (Unity, Unreal, Godot). For mobile and games, the framework if known ("don't know" is fine).
2. What you have of it: live URL | installer or package (APK/AAB/IPA/EXE/MSI/DMG/app bundle) | a device,
   emulator or VM where it is installed | several. Then the paths or URLs as free text.
3. Your right to study it: it's mine | the owner, developer or decision maker gave an informal OK (full
   permission for the study; see `../rea-security/references/owner-ok.md`) | its licence allows analysis or re-implementation
   | interoperability | the owner's signed, itemised checklist (security audits: see `rea-security`). If none
   applies, stop (see SKILL.md).
4. Source code for this study: none, do not look for it | available but must not be used | may be used after the
   study, to compare. Also note the domain; for health care, Round 8 applies.

## Round 2: goal and scope
5. Goal: rebuild a working version | **learn how it does one thing and build my own product around it**
   (a "capability study": e.g. study how a GUI speech-to-text app transcribes, then build your own CLI tool with
   batch processing and other ideas of your own; only the studied capability comes from the original) |
   document how it works (no rebuild) | port to another platform | audit it (accuracy, privacy, security; no
   rebuild). A security audit with active testing goes to the `rea-security` skill.
   For a capability study, also ask as free text: the capability to study, and a short description of the user's
   own product (its form, e.g. CLI, library, service, app; and the features that are the user's own idea).
6. Scope: the whole app | selected features (pick them after the feature census in Stage 2) | one or a few
   features added to an existing project (ask for its path; this is "into-existing" mode).
7. Target platform of the rebuild: same as the original | another OS (e.g. a Windows original rebuilt for
   macOS, or the reverse) | cross-platform (several OSes from one code base) | not an app (CLI, library or
   service) — and which OSes. When it differs from the original's, the study maps every platform-specific
   behaviour (see "Porting" in placeholders.md).
7b. Stack for the rebuild: same framework family as the original (decided after reconnaissance) | a stack the
   user names | one suited to the target platforms | the existing project's stack (into-existing).
8. Where the rebuild may go: local only | private repository | deploy (where) — and whether anything may be
   published publicly (default: no).

## Round 3: the original's mistakes (fidelity policy)
Explain: during a study you usually find places where the original is wrong (a bug, a wrong formula, outdated
data or library, a missing case). The policy decides what the rebuild does there.
9. Fidelity policy:
   - **faithful**: reproduce the original exactly, mistakes included; record each one.
   - **two modes** (recommended for rebuilds people will compare with the original): a "match the original"
     mode that reproduces it, and a "corrected" mode that fixes proven errors; choose which is the default.
   - **corrected**: fix proven errors; record what the original does.
   In every policy, a difference is called an error of the original only when proven by experiment, and every
   difference is recorded in `docs/DIFFERENCES.md`.
10. Should the rebuild show users a page listing the original's errors it fixes? yes | no | decide later.

## Round 4: verification depth
Explain: verification runs test cases on the original and the rebuild and compares outputs. It is the slowest
part and the one that makes a rebuild trustworthy.
11. Depth: **staged** (recommended: each batch of features is verified before the next) | **full** (every
    feature on every case before it counts as done) | **sampled** (a few cases per feature) | **later** (build
    first; verify in a later phase) | **none** (documentation or prototype only). It can be changed any time
    with `rea-verify`.
12. Matching: exact (every output compared, tolerances justified) | functional (same behaviour, looks may
    differ) | visual (screenshot comparison within a threshold).

## Round 5: interfaces and future work
13. Interfaces for the rebuild, built alongside the first features (recommended both): a command-line interface
    with JSON output | an MCP server so AI agents can call it | both | neither.
14. Beyond the original: after the study, write a roadmap of improvements (corrected errors, outdated parts,
    missing features, AI features)? yes (recommended) | no.

## Round 6: running the original, machines and safety
15. Where the original runs for observation: a browser | this computer | a VM | an emulator or device | another
    computer. Names of VMs, emulators or devices, and any that must never be touched.
16. Machines: this computer only | this computer plus workers (other laptops, VMs) | a remote coordinator (a
    VPS or server) with workers. For workers: their OS and how they will be reached — Tailscale (recommended:
    any network, direct, no machine in between) | reverse SSH tunnel (where Tailscale cannot run) | same network
    (quick tests). `rea-machines` sets them up.
17. Accounts: none | a test account the user signs in to themselves | not sure yet. Never ask for a password.
18. Writes on the original (forms, purchases, messages, uploads): never | only to a test backend the user names
    | ask each time. Default: never.
19. Source maps, debug symbols, unobfuscated builds, if found: report and ask | allowed | never use.

## Round 7: naming and version control
20. Project name (short folder name) and where to create it (new mode).
21. Git is on by default; ask only if the user suggests otherwise.
22. GitHub: none | private (recommended) | public (warn: it shows the study of someone else's app; needs the
    owner's OK). Repository name and account if several.
22b. Where tests and builds run: **locally only** (recommended: on this machine and the user's own machines; a
    `scripts/check.sh` and a git pre-push hook run it; no GitHub Actions or other hosted CI, so no CI minutes are
    used) | GitHub Actions allowed | both (local checks always, hosted CI too).

## Round 8: health care only
23. Kind: audit | rescue or modernise legacy software | interoperability (device or file format) | method
    study.
24. Patient data: synthetic only (recommended) | an approved de-identified dataset (name, approval reference) |
    not sure (synthetic until decided).
25. Ethics approval: not needed (software only) | approved (committee, reference) | will apply.
26. Intended use: education or research only (recommended) | decision support confirmed by a clinician | not
    sure. Software that diagnoses or treats may be a regulated medical device.
27. Publication: research question, target journal, protocol registration; for audits the disclosure window
    (default: report to the vendor, wait 90 days) and whether apps are named or coded (default: coded).
