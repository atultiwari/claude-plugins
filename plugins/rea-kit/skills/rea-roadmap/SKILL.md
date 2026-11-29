---
name: rea-roadmap
description: After studying or rebuilding an app, write a roadmap of what could go beyond the original - its proven errors to correct, outdated data and libraries, licence problems, missing features seen in similar apps, and useful AI features. Use when the user asks what to improve, add or modernise after a study, or wants a plan for the rebuild's future.
---

# rea-roadmap: beyond the original

Write `docs/ROADMAP.md` in the project. Base every item on evidence from the study (docs/DIFFERENCES.md,
docs/CENSUS.md, docs/RECON.md, docs/REPORT.md), not on general ideas. Nothing on the roadmap is built until the
faithful features it touches are verified (see `rea-verify`), and each item says what would prove it done.

## Sections

1. **Finish the study.** Features still unverified or verified at a lower depth; open questions.
2. **Corrections.** Proven errors of the original (groups newer data, rule, slip in DIFFERENCES.md) not yet
   corrected, and whether each should be a default or an option.
3. **Outdated parts.** Data, tables, libraries or algorithms the original uses that have newer, better sources;
   for each: the newer source, its licence, the size of the change on the case set, and how to switch safely
   (behind a setting, with the old behaviour kept for comparison).
4. **Licences.** Components of the rebuild whose licence limits how it can be shipped (for example a copyleft
   library in a closed web service), and licence-free alternatives to evaluate before writing your own.
5. **Missing features.** From the census of similar apps: public material only (websites, manuals, feature
   lists, demos) and black-box comparison on the project's case set. Reverse engineering another app is a
   separate decision for the user: it needs their right to study that app (licence, terms, legal advice) and a
   clean-room split, as in `rea-study`.
6. **AI features.** Only where they help the user of this kind of app. Rule: the AI never computes results the
   rebuild computes; it calls the rebuild's CLI or MCP tools (see `rea-interfaces`), explains, navigates and
   writes in plain language, and names the input or rule behind each statement. Good candidates:
   - "Explain this value": how a shown number was calculated, step by step, from the project's own notes.
   - "Ask about this record/document/chart": plain-language questions answered from computed values.
   - "Find it for me": a request in words opens the right screen.
   - Assisted search: the user describes a goal, the rebuild searches, the AI explains the result.
   - The rebuild as an MCP server for outside assistants.
   For each: data sent to the AI provider and the consent needed, cost and rate limits, and how answers are
   tested against the rebuild's own values.
7. **Decision log.** Date, decision, who decided.

End with a suggested order and ask the user which item comes first.
