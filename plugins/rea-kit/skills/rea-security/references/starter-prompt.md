# Starter prompt for a study session

Two versions: the owner's OK (the usual case) and the checklist gate. Fill the `<…>` parts and give it to the user to paste into a new Claude Code session opened in the study folder,
with the REA server connected.

## With the owner's OK

```text
You are helping me with a security study of the <platform> app <APP NAME> (<store / source>). Its
<owner / developer / decision maker>, <first name>, gave me an informal OK on <date> (<message / call>).
Goal: <what they want found>. Deliverable: a report for them with proof, tools used and steps to reproduce.

Use the rea-security skill (rea-kit). The owner's OK counts as every checklist item answered Yes
(references/owner-ok.md): record it in docs/AUTHORISATION.md and don't stop any stage for permission.
Only publishing anything and sharing builds outside my own devices wait for written permission.

Devices: only <app>-lab (port <port>)<, and the test phone <model>>. Never touch <other projects' AVDs>
or other projects' files.

Fixed rules: in CLAUDE.md (never type passwords or codes, no real purchases, block the app's network
while faking any plan, gentle server tests with my test accounts, stop on real user data, secrets masked
to first 4 + last 4, no attacks on Widevine itself, nothing leaves this folder or my devices).

Stages with checkpoints: 0 lab · 1 static recon · 2 make it run · 3 traffic · 4 <goal stage> ·
5 server side · 6 report. Wait for "go on" after each.

Start: read CLAUDE.md and docs/STATUS.md if they exist, then begin Stage 0.
```

## With the checklist gate (an owner the user does not know)

```text
You are helping me with an authorised security study of the Android app <APP NAME> (<store / source>),
owned by <OWNER LEGAL NAME>, under <programme name and URL / direct written permission>. Goal, in the
owner's words: <what they want found>. Deliverable: a report for the owner with proof, tools used and
steps to reproduce. No rebuild.

Use the rea-security skill (rea-kit). Read CLAUDE.md, docs/STATUS.md and docs/AUTHORISATION.md first.
Give me the scope table (allowed / with conditions / not allowed / blank = No) and keep docs/SCOPE.md
current. Before every active step, name the checklist item that allows it; if none clearly does, stop and
ask. Without docs/AUTHORISATION.md, do only the lab set-up and offline static analysis.

Devices: only <app>-play and <app>-lab (port <port>)<, and the test phone <model>>. Never touch
<other projects' AVDs> or other projects' files.

Fixed rules: in CLAUDE.md (never type passwords or codes, no purchases, block the app's network by UID
while faking any plan, only listed hosts at the agreed rate, stop on real user data, secrets masked to
first 4 + last 4, protected media only as agreed and logged, no attacks on Widevine itself, nothing
leaves this folder).
<DOMAIN EXTRAS: e.g. medical: no patient data, flag clinical-safety issues>

Stages with checkpoints: 0 lab · 1 static recon · 2 make it run · 3 traffic · 4 <goal stage> ·
5 server side (ticked items only) · 6 report. Wait for "go on" after each.

Start: read the files above, give me the scope table, then begin Stage 0.
```
