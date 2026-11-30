---
name: rea-machines
description: Spread a study over several machines - a coordinator (laptop, Linux server or VPS) that holds the project and drives worker machines (Windows, macOS, Linux, VMs) that run the original app. Use when a study needs another OS or machine, when adding, checking or releasing a worker, when starting a study on a VPS and deciding which laptops it needs, or when a remote run stalls or a connection drops.
---

# rea-machines: coordinator and workers

Scripts in this skill's `scripts/` folder:
- `rea-remote.sh` (coordinator, macOS/Linux): ping, install, start, status, run, shot, log, fetch, watch.
- `worker.py` (worker): runs jobs in the worker's desktop session; heartbeat; only runs scripts in its
  `actions/` folder.
- `bootstrap-windows.ps1`, `bootstrap-unix.sh`: run **by the worker's owner** on the worker; ask before each
  change.
- `release-windows.ps1`, `release-unix.sh`: undo, when the study no longer needs the machine.
References: `references/networking.md` (same network, Tailscale, reverse SSH tunnel), `references/health.md`
(health checks, stalls, resuming), `references/machines-env.md` (the per-machine settings file).

## Roles

- **Coordinator**: holds the project's git repository, decides, writes requests, compares, commits. Any machine
  with git, Python 3 and SSH can be it, including a VPS. Another machine takes over by cloning the repository:
  all state is in git (docs/STATUS.md, docs/MACHINES.md, cleanroom/).
- **Workers**: only run the original app and capture. A worker never holds the only copy of anything: the
  coordinator copies results back after every case and commits them.
- One capture run per worker at a time. Every capture records its machine.

## Deciding which machines a study needs

From docs/RECON.md: the original's platform decides the worker OS (Windows app: Windows; macOS app: a Mac; iOS:
a Mac with Xcode; Android: any OS with an emulator, or a device; web: no worker, a browser on the coordinator).
A VM is fine when the app runs in one; a physical machine when it needs a GPU, special hardware, or behaves
differently in a VM. Ask the user what machines they have; never assume.

## Adding a worker (tell the user these steps, in this order)

1. Coordinator key: on the coordinator, create one if missing
   (`ssh-keygen -t ed25519 -f ~/.ssh/rea_coordinator -N ""`) and show the user its public line.
2. Choose the connection (references/networking.md): **Tailscale by default** (on the coordinator and every
   worker, same account); a reverse SSH tunnel where Tailscale cannot run; the same network only for quick tests.
   Avoid hopping through a third machine: it is slower and the study stops whenever that machine is off.
3. The user copies the bootstrap script to the worker and runs it themselves:
   - Windows, PowerShell as administrator:
     `powershell -ExecutionPolicy Bypass -File bootstrap-windows.ps1 -CoordinatorKey "<public line>"`
     (Tailscale is the default; or `-Mode Tunnel -VpsHost <host> -VpsUser <user> -TunnelPort 22022`, or `-Mode Lan`).
   - macOS/Linux: `bash bootstrap-unix.sh --key "<public line>"` (Tailscale by default; or `--mode tunnel ...` / `--mode lan`).
   Give the user the exact command with their values filled in. Installing anything (OpenSSH, Python, Tailscale)
   is the owner's choice: the script asks, and the coordinator never installs software on a worker by itself.
4. Describe the machine in the project: `.rea/machines/<name>.env` (with Tailscale: `TS_NAME`, `SSH_USER`, `OS`,
   `KEY`; see references/machines-env.md) and a row in docs/MACHINES.md.
5. `rea-remote.sh <name> ping`, then `install <project actions folder>`, then `start`, then `status`.
6. Windows workers need Windows signed in (the worker drives the desktop). Ask the owner to turn off sleep and
   the screen lock while runs are going, or accept that runs pause.

## Running captures

- Upload action scripts (the project's own small scripts that drive the app and save outputs) with `install`,
  run them with `rea-remote.sh <name> run <script> [args]`, fetch screenshots with `shot`.
- Wrap a request in a runner script on the coordinator that loops over cases, skips cases whose outputs are
  complete, checks disk and settings before each case, and copies results back after each case.
- Start `rea-remote.sh <name> watch 5` in the background for a long run (references/health.md). It prints only
  changes and problems, and runs ALERT_CMD (for example a notification command) when something needs a person.

## Getting the original's files onto the coordinator

Static analysis (REA, Ghidra) needs the original's files on the machine that analyses them; it reads them and
never runs them, so a Linux VPS can analyse a Windows program.
1. Try the installer first: most installers (Inno Setup, NSIS, MSI, self-extracting 7-Zip) unpack without running
   them, with REA's artifact tools or `innoextract`, `7z`, `msiextract`.
2. If that falls short (web installers that download the program, custom or encrypted installers, files created on
   first run, settings written during use), copy the installed program from the worker:
   `rea-remote.sh <name> fetch "C:\Program Files\App"` (or `"/Applications/App.app"`), optionally followed by a
   destination folder (default `analysis/original/<machine>/`). It streams a tar over SSH (Windows 10+ has tar),
   keeps spaces and folder structure, and writes `<name>.fetch.json` (machine, source, time, files, bytes).
   Keep fetched binaries out of git (the project's .gitignore excludes them).
3. Behaviour still comes from running the original on the worker (captures); analysis alone does not show outputs.

## Starting on a VPS

The VPS is the coordinator. It cannot reach laptops behind a home router directly, so the VPS joins the same
Tailscale tailnet as the workers (`sudo tailscale up --accept-dns=false` on a server running other services), or a
worker that cannot run Tailscale keeps a reverse SSH tunnel to the VPS. When the study reaches a stage
that needs a worker, stop at a checkpoint and give the user: which OS is needed and why, the bootstrap command
with values filled in, and what to check afterwards. Resume when `ping` and `status` pass.

## Releasing a worker

When the study no longer needs it: stop the watch loop on the coordinator, then the owner runs the release script
on the worker. It stops the worker and the tunnel and removes their tasks; it asks before removing the key, the
worker folder, the firewall rule or the SSH server, so the machine can stay reachable for later studies. Mark the
machine "released" in docs/MACHINES.md.

## Never

- Never ask for, type or store a password; key-only SSH.
- Never change the worker's system settings except what the owner approves in the bootstrap or release scripts,
  and settings of the original app through its own UI (logged and restored).
- Never run anything on a worker outside the worker's `actions/` folder and the bootstrap/release scripts.
- Never leave a worker running a job unattended without the watch loop.
