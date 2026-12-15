# rea-kit

Study an app with REA (reverse engineering for agents), rebuild some or all of it, check the rebuild against the
original, fix the original's proven errors, and spread the work over several machines.

Needs the REA MCP server connected in Claude Code for the analysis itself. The kit adds the method around it:
questions that set scope and consent, a project layout that survives many sessions and machines, a verification
loop, a fidelity policy for the original's mistakes, a CLI and MCP interface for the rebuild, and remote workers.

## Skills

| Skill | Use it to |
|---|---|
| `rea-study` | Start a study: a whole app, a few features, one feature into an existing project, or a capability study (learn how the original does one thing, then build your own product around it). The rebuild can target another OS or be cross-platform. Also adopts a project that was started without the kit. |
| `rea-verify` | Capture the original's behaviour on test cases and compare the rebuild with it. Depth chosen per project: full, staged, sampled, later or none. |
| `rea-interfaces` | Give the rebuild a command-line interface and an MCP server from the first features, so agents and tests can call it directly. |
| `rea-machines` | Add or release worker machines (Windows, macOS, Linux, VMs) driven from a coordinator (a Mac, a Linux box or a VPS), over the same network, Tailscale or a reverse SSH tunnel; health checks and progress reports. |
| `rea-security` | Run an authorised security study of a mobile app (pentest, bug bounty, "how do people bypass it"): an informal OK from an owner you know counts as full permission (itemised checklist only for owners you don't know), a per-app emulator lab, Frida, traffic, protections, paid plans, DRM, server tests, masked secrets, evidence handling and the report to the owner. |
| `rea-roadmap` | After the study, list what could go beyond the original: corrected errors, outdated data or libraries, missing features, AI features. |

Say what you want in plain words ("study this app", "add my Windows laptop as a worker", "verify the parsing
features", "what could we add beyond the original?") and Claude picks the skill.

## How a study runs

1. `rea-study` asks short questions in rounds (target, right to study, goal and scope, fidelity policy,
   verification depth, interfaces, machines, safety, naming, where tests run: locally by default, no GitHub CI) and creates a project folder with `CLAUDE.md`
   (rules and stages), `docs/STATUS.md` (where things stand) and `docs/ANSWERS.md` (scope and consent).
2. You open a session in that folder and paste the first prompt from `START_HERE.md`.
3. Work goes in stages with checkpoints. After each one Claude updates `docs/STATUS.md` and stops; you answer in
   plain words, and "go on" means the next step in `STATUS.md`.
4. All state lives in the project's git repository, so another machine or a new session can pick it up.

## Scope and safety

Only for software you may study: your own, with the owner's consent, under a licence that allows it, or for
interoperability where the law allows. The kit never copies the original's code, never bypasses DRM or licence
checks, never types or stores passwords, and never writes to live systems unless you name a test backend.
The exception is work for an app's owner: with the owner's informal OK (the usual case: an owner or developer
you know), rooting, hooking, modding and getting past protections are allowed on your own test devices, for
both studies and `rea-security`; only publishing, sharing builds outside your devices and other use of the
clean copy wait for written permission. For owners you don't know, `rea-security` uses the signed checklist.
Worker scripts are run by the machine's owner, ask before each install step, and can be removed with one script.

## Install

See [INSTALL.md](../../INSTALL.md) at the repository root (macOS, Windows, VPS; terminal and desktop app).

## Starter prompts

See [PROMPTS.md](../../PROMPTS.md) at the repository root.
