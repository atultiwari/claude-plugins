"""rea-kit worker: runs on a worker machine, inside the signed-in desktop session.

Why: programs started over SSH run in a hidden, non-interactive session (Windows) or without access to the
screen (macOS), so they cannot see or drive the original app's window. This worker starts in the user's desktop
session (at sign-in or on demand) and runs jobs that the coordinator drops in its inbox over SSH.

Folders under the bridge directory (REA_BRIDGE, default C:\\rea-bridge on Windows, ~/rea-bridge elsewhere):
  in/       jobs, one JSON file each, written as <id>.job.json (the coordinator uploads then renames)
  out/      results: <id>.done.json always; <id>.json and <id>.log for "run"; <id>.png for "shot";
            heartbeat.json every second
  actions/  the only scripts a job may run (a bare file name like "click_menu.py"); copied by the coordinator
  files/    inputs uploaded by the coordinator
  logs/     worker.log

Jobs:
  {"id": "...", "op": "run", "script": "x.py", "args": ["..."], "timeout": 600}
      runs  <python> actions/x.py --out out/<id>.json <args...>
  {"id": "...", "op": "shot"}            screenshot of the whole desktop to out/<id>.png
  {"id": "...", "op": "ping"}            just writes the done file

Safety: only scripts that exist directly in actions/ run; no shell; job ids and script names are checked;
timeouts are capped. Standard library only (Pillow, if installed, is used for screenshots on Windows).
"""
from __future__ import annotations

import json
import os
import platform
import re
import shutil
import subprocess
import sys
import time
import traceback
from datetime import datetime, timezone
from pathlib import Path

IS_WINDOWS = platform.system() == "Windows"
DEFAULT_BASE = r"C:\rea-bridge" if IS_WINDOWS else str(Path.home() / "rea-bridge")
BASE = Path(os.environ.get("REA_BRIDGE", DEFAULT_BASE))
IN, OUT, ACTIONS, FILES, LOGS = (BASE / d for d in ("in", "out", "actions", "files", "logs"))
LOCK = BASE / "worker.lock"
POLL_SECONDS = 0.5
DEFAULT_TIMEOUT = 600
MAX_TIMEOUT = 3600
SCRIPT_NAME = re.compile(r"^[A-Za-z0-9_]+\.py$")
JOB_ID = re.compile(r"^[A-Za-z0-9._-]{1,80}$")
NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)


def now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def log(message: str) -> None:
    LOGS.mkdir(parents=True, exist_ok=True)
    with open(LOGS / "worker.log", "a", encoding="utf-8") as fh:
        fh.write(f"{now()} {message}\n")


def write_json(path: Path, data: dict) -> None:
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(json.dumps(data, indent=1), encoding="utf-8")
    os.replace(tmp, path)


def validate(job: dict) -> str | None:
    if not isinstance(job.get("id"), str) or not JOB_ID.match(job["id"]):
        return "bad id"
    op = job.get("op")
    if op in ("shot", "ping"):
        return None
    if op != "run":
        return f"unknown op {op!r}"
    script = job.get("script")
    if not isinstance(script, str) or not SCRIPT_NAME.match(script) or not (ACTIONS / script).is_file():
        return f"script not found in {ACTIONS}: {script!r}"
    args = job.get("args", [])
    if not isinstance(args, list) or not all(isinstance(a, str) for a in args):
        return "args must be a list of strings"
    timeout = job.get("timeout", DEFAULT_TIMEOUT)
    if not isinstance(timeout, (int, float)) or not 1 <= timeout <= MAX_TIMEOUT:
        return f"timeout must be 1..{MAX_TIMEOUT} seconds"
    return None


def python_exe() -> str:
    return sys.executable.replace("pythonw.exe", "python.exe")


def run_script(job: dict) -> tuple[int, str | None]:
    cmd = [python_exe(), str(ACTIONS / job["script"]), "--out", str(OUT / f"{job['id']}.json"), *job.get("args", [])]
    with open(OUT / f"{job['id']}.log", "w", encoding="utf-8") as fh:
        try:
            proc = subprocess.run(cmd, stdout=fh, stderr=subprocess.STDOUT, cwd=str(ACTIONS),
                                  timeout=job.get("timeout", DEFAULT_TIMEOUT), creationflags=NO_WINDOW)
            return proc.returncode, None
        except subprocess.TimeoutExpired:
            return -1, "timeout"


def take_shot(job: dict) -> tuple[int, str | None]:
    target = OUT / f"{job['id']}.png"
    system = platform.system()
    if system == "Darwin":
        code = subprocess.run(["screencapture", "-x", str(target)]).returncode
        return code, None if code == 0 else "screencapture failed (Screen Recording permission?)"
    if system == "Linux":
        for tool in (["grim", str(target)], ["import", "-window", "root", str(target)]):
            if shutil.which(tool[0]):
                code = subprocess.run(tool).returncode
                return code, None if code == 0 else f"{tool[0]} failed"
        return 4, "no screenshot tool (install grim or ImageMagick)"
    from PIL import ImageGrab                     # Windows; a missing Pillow only fails screenshots
    ImageGrab.grab(all_screens=True).save(target)
    return 0, None


def handle(path: Path) -> None:
    running = path.with_suffix(".running")
    try:
        os.replace(path, running)                 # claim it; a second worker would lose this race
    except OSError:
        return
    started, job = now(), {}
    try:
        job = json.loads(running.read_text(encoding="utf-8"))
        error = validate(job)
        if error:
            code = 2
        elif job["op"] == "ping":
            code, error = 0, None
        else:
            code, error = (take_shot if job["op"] == "shot" else run_script)(job)
    except Exception as exc:                      # report every failure rather than dying
        code, error = 3, f"{type(exc).__name__}: {exc}"
        log(traceback.format_exc())
    job_id = job.get("id") if isinstance(job.get("id"), str) and JOB_ID.match(job.get("id", "")) \
        else path.name.removesuffix(".job.json")
    write_json(OUT / f"{job_id}.done.json", {"id": job_id, "op": job.get("op"), "exit_code": code,
                                            "started": started, "finished": now(), "error": error})
    log(f"job {job_id} op={job.get('op')} script={job.get('script')} exit={code} error={error}")
    running.unlink(missing_ok=True)


def pid_alive(pid: int) -> bool:
    if IS_WINDOWS:
        out = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/NH"], capture_output=True, text=True,
                             creationflags=NO_WINDOW).stdout
        return str(pid) in out
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def single_instance() -> bool:
    """One worker per machine: the lock holds the pid; a stale lock (dead pid) is taken over."""
    if LOCK.exists():
        try:
            pid = int(LOCK.read_text().strip())
            if pid != os.getpid() and pid_alive(pid):
                return False
        except (ValueError, OSError):
            pass
    LOCK.write_text(str(os.getpid()))
    return True


def heartbeat() -> dict:
    free_gb = round(shutil.disk_usage(BASE).free / 1e9, 1)
    return {"time": now(), "pid": os.getpid(), "host": platform.node(), "os": platform.system(),
            "session": os.environ.get("SESSIONNAME") or os.environ.get("XDG_SESSION_TYPE"), "free_gb": free_gb,
            "queued": len(list(IN.glob("*.job.json")))}


def main() -> None:
    for d in (IN, OUT, ACTIONS, FILES, LOGS):
        d.mkdir(parents=True, exist_ok=True)
    if not single_instance():
        log("another worker is running; exiting")
        return
    log(f"worker started pid={os.getpid()} python={sys.executable}")
    beat_at = 0.0
    while True:
        if time.monotonic() - beat_at >= 1:
            try:                                   # a reader holding the file open can block the replace on
                write_json(OUT / "heartbeat.json", heartbeat())   # Windows: skip that beat instead of dying
            except OSError as exc:
                log(f"heartbeat skipped: {type(exc).__name__}: {exc}")
            beat_at = time.monotonic()
        try:
            for job in sorted(IN.glob("*.job.json")):
                handle(job)
        except Exception:                         # never let the loop die; the coordinator retries
            log(traceback.format_exc())
        time.sleep(POLL_SECONDS)


if __name__ == "__main__":
    main()
