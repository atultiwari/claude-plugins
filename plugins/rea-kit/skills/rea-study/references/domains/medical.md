## Medical and health projects

This project touches health care, so these rules come on top of the rules above. Where they conflict, the
stricter rule wins. The answers behind them are in docs/ANSWERS.md (round 5).

### Kind of project: {{MED_KIND}}

- **Audit** (accuracy, privacy, security or usability of existing software): measure how it behaves from the
  outside; nothing is cloned. Stage 3 builds the test set and the reference answers, Stage 4 builds the test
  harness (not a rebuild), Stage 5 runs it and scores each app, Stage 6 writes the results.
- **Rescue or modernise** (legacy, discontinued or Flash-era software, with the rights holder's OK): rebuild
  faithfully first, verify, and only then add new features, each one marked as new in docs/LEDGER.md.
- **Interoperability** (an analyser's or device's export format, a legacy system's interface): only the
  format and protocol are studied; the vendor's code is never copied.
- **Method study** (REA itself as the subject): record time, cost, tool calls and match rates at every
  checkpoint, so the numbers can go into the paper.

### Patient data

Data rule: **{{MED_DATA_RULE}}**
- Never put real patient data in this folder, git, fixtures, screenshots, prompts or logs unless the rule
  above names an approved de-identified dataset. Even then, keep it outside git (add its folder to
  .gitignore) and record only its name, version and approval reference.
- Test cases use synthetic patients (invented names, ages, IDs and dates). Mark synthetic records as such.
- Never sign in to a real clinical system with a real user's account, and never open real patient records,
  even read-only.

### Ethics and consent

Ethics status: **{{MED_ETHICS_RULE}}**
- Anything involving people (users, students, staff, patients) — surveys, usability sessions, before/after
  studies, pilots in a clinic — waits until the approval reference is recorded in docs/ANSWERS.md.
- Software-only work (audits on test accounts, rebuilds with synthetic data) can start now.

### Clinical safety and regulation

Intended use: **{{MED_INTENDED_USE}}**
- Every screen and report of the rebuild carries that statement. Anything that suggests a diagnosis, a dose
  or a treatment is decision support: a clinician must confirm it, and the UI says so.
- Software that diagnoses or treats can be a regulated medical device (Software as a Medical Device: CDSCO in
  India, FDA in the US, MDR in the EU). Do not describe or deploy the rebuild for clinical use without the
  user's explicit decision and the right approvals.
- Every formula, reference range, cut-off, drug dose or score is taken from a cited primary source (the
  original paper, guideline or label) and recorded in docs/REFERENCES.md with the exact version. Never from
  memory. Tests compare against these values.
- Keep docs/HAZARDS.md: each way the software could harm a patient (wrong number, wrong unit, wrong patient,
  missing alert, stale data), its severity, and the test or design that controls it.
- AI features: the output is a draft. Show the inputs it used, never auto-sign or auto-send, and log what the
  clinician accepted or changed (that log is study data).

### Audits of other people's software

- Test only with test accounts and synthetic data, through normal use of the app.
- Privacy and security audits observe what the app does with its own traffic and storage on our test
  device. No exploiting, no bypassing authentication, no accessing other users' data, no load testing. This
  replaces the general "no probing for security issues" line only to this extent.
- Responsible disclosure: {{MED_DISCLOSURE_RULE}} Findings that put patients at risk are reported to the
  vendor before any publication, and the dates are logged in docs/DISCLOSURE.md.
- Name apps in publications only as the user decides; otherwise use codes (App A, App B).

### Publication track

Plan: **{{MED_PUBLICATION}}**
- docs/PUBLICATION.md holds the research question, outcome measures, the reporting guideline and its
  checklist, the target journal and the protocol registration (if any). It is drafted at Stage 2 and updated
  at every checkpoint.
- Reporting guidelines to choose from: DECIDE-AI (early clinical evaluation of AI), iCHECK-DH (digital health
  interventions), STARD (diagnostic accuracy), TRIPOD+AI (prediction models), CONSORT-AI (trials),
  CHERRIES (online surveys). Pick before the data is collected.
- Outcomes are fixed before measuring (for example accuracy against references, error rate, turnaround
  time, completeness of reports, time saved). Do not change them after seeing the results; if they must
  change, record why.
- Keep everything reproducible: the case set, fixtures, scripts and versions of each app tested are the data
  availability statement. Record app versions and test dates with every capture.
- Stage 6 also writes docs/MANUSCRIPT-METHODS.md: methods and results in journal style, with the role of AI
  tools stated plainly (journals require this). The user and co-authors write and own the paper.
