# Evidence and reporting

## Masking secrets

Every secret (API key, token, password hash, signing key, cloud credential, session cookie) is shown as its first
4 and last 4 characters with `…` between: `AIza…k9Qz`. Secrets shorter than 12 characters: first 2 and last 2.
This applies in chat, notes, commit messages, screenshots (redact) and reports. The full value is kept, if at
all, only in `evidence/secrets.txt` (git-ignored), and deleted with the rest of the evidence.

## docs/EVIDENCE.md

One row per item held:

| ID | File (under evidence/) | What it proves | Finding | SHA-256 | Taken | Method | Delete by | Deleted |
|---|---|---|---|---|---|---|---|---|

- Protected media: only the amount checklist G6 allows. Never played beyond confirming it works, never copied
  out of `evidence/`, never in a cloud-synced folder.
- Personal data of real users: avoid. If unavoidable (checklist I2), one redacted screenshot, logged here.
- When the owner confirms a finding, set "Delete by" from G9 or J4. When deleted, fill "Deleted" with the date and
  the command used, and tell the owner.

## docs/FINDINGS.md (working list)

Per finding: ID, title, status (suspected, confirmed, reported, fixed), checklist items used, evidence IDs.

## The report: docs/REPORT_FOR_<OWNER>.md

Addressed to the owner's security contact (A1.4, K1). Plain words; the owner's management reads the summary.

1. **Summary**: what was tested, when, on which versions; the three to five most important findings in one line
   each; overall view.
2. **Scope and method**: the checklist items used (a table), devices and AVDs, tools with versions (REA, jadx,
   apktool, Ghidra, Frida, proxy), test accounts (IDs only).
3. **Findings**, most severe first. For each:
   - title; severity (CVSS 4.0 vector and score, or the owner's scale);
   - affected app version, hosts or endpoints;
   - what is wrong, in two or three sentences;
   - steps to reproduce, numbered, from a clean lab;
   - tools used;
   - proof: evidence IDs with SHA-256, screen recordings; no media files and no unmasked secrets in the report;
   - impact, in the owner's business terms (lost revenue, data exposure);
   - fix, with the simplest effective change first.
4. **How piracy happens in the wild** (when in scope): methods seen in public channels, matched to findings.
5. **What held up**: protections that worked, so the owner keeps them.
6. **Evidence held and deletion dates** (from docs/EVIDENCE.md).
7. **Disclosure**: what was agreed under K4 and K5.

Send through the channel in K1. Never publish or share the report, findings or tools beyond the owner without
their written consent (K4, K7).
