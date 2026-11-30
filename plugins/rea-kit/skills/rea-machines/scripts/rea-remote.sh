#!/usr/bin/env bash
# rea-kit coordinator: drive one worker machine over SSH. Runs on macOS or Linux (a laptop, a server, a VPS).
#
#   rea-remote.sh <machine> ping                 SSH works (key only, no password)
#   rea-remote.sh <machine> install [actions_dir] copy worker.py and the project's action scripts to the worker
#   rea-remote.sh <machine> start                start the worker if it is not running (prints alive / started)
#   rea-remote.sh <machine> status               heartbeat age, free disk, queued jobs (exit 1 if stale)
#   rea-remote.sh <machine> run <script> [args]  run actions/<script> on the worker's desktop; print its JSON.
#                                                An argument "@<local file>" is uploaded to files/ first.
#   rea-remote.sh <machine> shot <name>          desktop screenshot -> $REA_SHOTS/<machine>/<name>.png
#   rea-remote.sh <machine> log [n]              last n lines of the worker log
#   rea-remote.sh <machine> fetch <path> [dest]  copy a file or folder from the worker (e.g. "C:\Program Files\App")
#                                                into dest (default analysis/original/<machine>), with a manifest
#   rea-remote.sh <machine> watch [minutes]      health loop: heartbeat, disk, progress; restarts a dead worker
#
# Machines are described in .rea/machines/<machine>.env in the project (see references/machines-env.md):
#   HOST=<ssh alias or user@host> (or TS_NAME=<Tailscale machine name> SSH_USER=<user>)  OS=windows|unix
#   [PORT=22] [BRIDGE=C:\rea-bridge | rea-bridge]
#   [KEY=<private key file>] [PROGRESS_DIR=<local folder whose newest file shows progress>]
#   [ALERT_CMD=<command run with a message>]
# Every SSH call has keepalives and a hard timeout, so a dropped link fails fast instead of hanging.
set -euo pipefail

die() { echo "rea-remote: $*" >&2; exit 1; }
[[ $# -ge 2 ]] || die "usage: rea-remote.sh <machine> ping|install|start|status|run|shot|log|fetch|watch"
MACHINE="$1"; CMD="$2"; shift 2
ENV_FILE="${REA_MACHINES_DIR:-.rea/machines}/$MACHINE.env"
[[ -f "$ENV_FILE" ]] || die "no $ENV_FILE (describe the machine first; see the rea-machines skill)"
# shellcheck disable=SC1090
source "$ENV_FILE"
if [[ -n "${TS_NAME:-}" ]]; then   # Tailscale: resolve the name with tailscale itself (works without MagicDNS)
  TS_BIN="$(command -v tailscale || true)"
  for c in /opt/homebrew/bin/tailscale /usr/local/bin/tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale; do
    [[ -z "$TS_BIN" && -x "$c" ]] && TS_BIN="$c"
  done
  TS_IP="$("$TS_BIN" ip -4 "$TS_NAME" 2>/dev/null | head -1 || true)"
  [[ -n "$TS_IP" ]] || die "Tailscale cannot find '$TS_NAME' (is Tailscale up here and on the worker?)"
  HOST="${SSH_USER:+$SSH_USER@}$TS_IP"
fi
: "${HOST:?HOST (or TS_NAME) missing in $ENV_FILE}" "${OS:?OS missing in $ENV_FILE}"
PORT="${PORT:-22}"
HERE="$(cd "$(dirname "$0")" && pwd)"
SHOTS="${REA_SHOTS:-cleanroom/shots}"
COMMON_OPTS=(-o BatchMode=yes -o ConnectTimeout=8 -o ServerAliveInterval=5 -o ServerAliveCountMax=3
             -o StrictHostKeyChecking=accept-new)
[[ -n "${KEY:-}" ]] && COMMON_OPTS+=(-i "${KEY/#\~/$HOME}" -o IdentitiesOnly=yes)
SSH_OPTS=(-p "$PORT" "${COMMON_OPTS[@]}")
SCP_OPTS=(-P "$PORT" "${COMMON_OPTS[@]}")
TIMEOUT_BIN="$(command -v timeout || command -v gtimeout || true)"
limit() { local s="$1"; shift; if [[ -n "$TIMEOUT_BIN" ]]; then "$TIMEOUT_BIN" "$s" "$@"; else "$@"; fi; }
rsh() { limit 90 ssh "${SSH_OPTS[@]}" "$HOST" "$@"; }
put() { limit 180 scp -q "${SCP_OPTS[@]}" "$@"; }

if [[ "$OS" == windows ]]; then
  B="${BRIDGE:-C:\\rea-bridge}"; BS="${B//\\//}"            # cmd form and scp form
  rpath() { echo "$B\\${1//\//\\}"; }
  rcat() { rsh "type \"$(rpath "$1")\"" 2>/dev/null | tr -d '\r'; }
  rmv() { rsh "move /y \"$(rpath "$1")\" \"$(rpath "$2")\" >nul"; }
  rmkdirs() { rsh "for %d in (in out actions files logs) do @if not exist \"$B\\%d\" mkdir \"$B\\%d\""; }
  rdest() { echo "$HOST:$BS/$1"; }
else
  B="${BRIDGE:-rea-bridge}"
  rcat() { rsh "cat '$B/$1'" 2>/dev/null; }
  rmv() { rsh "mv -f '$B/$1' '$B/$2'"; }
  rmkdirs() { rsh "mkdir -p '$B'/in '$B'/out '$B'/actions '$B'/files '$B'/logs"; }
  rdest() { echo "$HOST:$B/$1"; }
  remote_abs() { [[ "$B" == /* ]] && echo "$B" || echo "$(rsh 'printf %s "$HOME"')/$B"; }   # jobs run in actions/
fi

new_id() { echo "$(date +%Y%m%d-%H%M%S)-$$-$RANDOM"; }
json_get() { python3 -c "import json,sys;d=json.load(sys.stdin);print(d.get('$1',''))"; }

heartbeat_age() {  # seconds since the last heartbeat, or 999999
  rcat out/heartbeat.json | python3 -c '
import json,sys,datetime as d
try:
    t=d.datetime.fromisoformat(json.load(sys.stdin)["time"]); print(int((d.datetime.now(d.timezone.utc)-t).total_seconds()))
except Exception: print(999999)'
}

cmd_ping() { rsh "echo ok"; }

cmd_install() {
  local actions="${1:-}"
  rmkdirs
  put "$HERE/worker.py" "$(rdest worker.py)"
  if [[ -n "$actions" ]]; then
    [[ -d "$actions" ]] || die "no folder $actions"
    put "$actions"/*.py "$(rdest actions/)"
  fi
  echo "installed worker.py${actions:+ and the scripts in $actions}"
}

cmd_start() {
  if [[ "$(heartbeat_age)" -lt 10 ]]; then echo alive; return; fi
  if [[ "$OS" == windows ]]; then
    rsh 'schtasks /run /tn "REA worker"' >/dev/null || die "could not run the 'REA worker' task (is Windows signed in?)"
  elif rsh 'test "$(uname)" = Darwin'; then
    rsh 'launchctl kickstart -k gui/$(id -u)/dev.rea-kit.worker' || die "could not start the LaunchAgent"
  else
    rsh 'systemctl --user restart rea-worker.service' || die "could not start rea-worker.service"
  fi
  sleep 5
  [[ "$(heartbeat_age)" -lt 10 ]] && echo started || die "worker did not start; see: rea-remote.sh $MACHINE log"
}

cmd_status() {
  local hb; hb="$(rcat out/heartbeat.json || true)"
  [[ -n "$hb" ]] || { echo "no heartbeat (worker never ran?)"; return 1; }
  local age; age="$(heartbeat_age)"
  echo "$hb" | python3 -c "import json,sys;d=json.load(sys.stdin);print(f\"heartbeat {$age}s ago  host={d.get('host')}  free={d.get('free_gb')} GB  queued={d.get('queued')}\")"
  [[ "$age" -lt 30 ]]
}

submit() {  # submit <id> <json>: upload under a temporary name, then rename, so the worker never sees half a file
  local id="$1" tmp; tmp="$(mktemp)"; printf '%s' "$2" > "$tmp"
  put "$tmp" "$(rdest "in/$id.job.tmp")"; rm -f "$tmp"
  rmv "in/$id.job.tmp" "in/$id.job.json"
}

wait_done() {  # wait_done <id> <timeout_s>
  local id="$1" deadline=$(( $(date +%s) + $2 + 30 )) done=""
  while [[ $(date +%s) -lt $deadline ]]; do
    done="$(rcat "out/$id.done.json" || true)"
    [[ -n "$done" ]] && { echo "$done"; return 0; }
    sleep 2
  done
  die "no result for job $id; worker alive? (rea-remote.sh $MACHINE status)"
}

cmd_run() {
  [[ $# -ge 1 ]] || die "run <script> [args...]"
  local script="$1"; shift
  local args=() a
  for a in "$@"; do
    if [[ "$a" == @* ]]; then
      local f="${a#@}"; [[ -f "$f" ]] || die "no file $f"
      put "$f" "$(rdest "files/$(basename "$f")")"
      if [[ "$OS" == windows ]]; then args+=("$B\\files\\$(basename "$f")"); else args+=("$(remote_abs)/files/$(basename "$f")"); fi
    else args+=("$a"); fi
  done
  local id; id="$(new_id)"
  local job; job="$(python3 -c 'import json,sys;print(json.dumps({"id":sys.argv[1],"op":"run","script":sys.argv[2],"args":sys.argv[3:],"timeout":int(__import__("os").environ.get("REA_TIMEOUT","600"))}))' "$id" "$script" ${args[@]+"${args[@]}"})"
  submit "$id" "$job"
  local done; done="$(wait_done "$id" "${REA_TIMEOUT:-600}")"
  rcat "out/$id.json" || true
  local code; code="$(echo "$done" | json_get exit_code)"
  [[ "$code" == 0 ]] || { echo "$done" >&2; rcat "out/$id.log" | tail -20 >&2; exit 1; }
}

cmd_shot() {
  [[ $# -ge 1 ]] || die "shot <name>"
  local id; id="$(new_id)"
  submit "$id" "{\"id\":\"$id\",\"op\":\"shot\"}"
  wait_done "$id" 60 >/dev/null
  mkdir -p "$SHOTS/$MACHINE"
  limit 180 scp -q "${SCP_OPTS[@]}" "$(rdest "out/$id.png")" "$SHOTS/$MACHINE/$1.png"
  echo "$SHOTS/$MACHINE/$1.png"
}

cmd_fetch() {  # stream a tar of the remote path over SSH; works for files and folders, spaces included
  [[ $# -ge 1 ]] || die "fetch <remote path> [local dest]"
  local src="$1" dest="${2:-analysis/original/$MACHINE}" parent name
  src="${src%[\\/]}"                                           # drop a trailing slash
  if [[ "$OS" == windows ]]; then
    src="${src//\//\\}"; parent="${src%\\*}"; name="${src##*\\}"
    [[ "$parent" == *: ]] && parent="$parent\\"                 # C:\App -> parent C:\
    rsh "if not exist \"$src\" exit 3" || die "no such path on $MACHINE: $src"
  else
    parent="$(dirname "$src")"; name="$(basename "$src")"
    rsh "test -e \"$src\"" || die "no such path on $MACHINE: $src"
  fi
  mkdir -p "$dest"
  local t0; t0=$(date +%s)
  # Windows 10+ ships tar.exe (bsdtar), so the same stream works on every worker OS.
  if ! limit "${REA_FETCH_TIMEOUT:-3600}" ssh "${SSH_OPTS[@]}" "$HOST" "tar -cf - -C \"$parent\" \"$name\"" \
       | tar -xf - -C "$dest"; then
    die "fetch failed (connection, permissions or a locked file); partial copy in $dest/$name"
  fi
  local files bytes
  files=$(find "$dest/$name" -type f | wc -l | tr -d ' ')
  bytes=$(du -sk "$dest/$name" | awk '{print $1*1024}')
  python3 - "$dest/$name.fetch.json" "$MACHINE" "$src" "$files" "$bytes" "$(( $(date +%s) - t0 ))" <<'PY'
import json, sys, datetime
out, machine, src, files, size, secs = sys.argv[1:]
json.dump({"machine": machine, "source": src, "fetched": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
           "files": int(files), "bytes": int(size), "seconds": int(secs)}, open(out, "w"), indent=1)
PY
  echo "fetched $src -> $dest/$name ($files files, $(( bytes / 1048576 )) MB); manifest $dest/$name.fetch.json"
}

cmd_log() { rcat logs/worker.log | tail -n "${1:-40}"; }

alert() {
  echo "ALERT $(date '+%F %T') $MACHINE: $*"
  [[ -n "${ALERT_CMD:-}" ]] && $ALERT_CMD "$MACHINE: $*" || true
}

cmd_watch() {  # health loop; prints only changes and problems
  local every=$(( ${1:-5} * 60 )) last_state="" stall_min="${STALL_MINUTES:-30}"
  while true; do
    local state="ok"
    if ! cmd_ping >/dev/null 2>&1; then
      state="unreachable"
    else
      local age; age="$(heartbeat_age)"
      if [[ "$age" -ge 30 ]]; then
        state="worker-dead"
        cmd_start >/dev/null 2>&1 && state="worker-restarted"
      fi
      local free; free="$(rcat out/heartbeat.json | json_get free_gb 2>/dev/null || echo "")"
      if [[ -n "$free" ]] && python3 -c "import sys;sys.exit(0 if float('$free')<5 else 1)"; then state="low-disk-worker(${free}GB)"; fi
    fi
    local lfree; lfree="$(df -Pk . | awk 'NR==2{printf "%.1f", $4/1048576}')"
    python3 -c "import sys;sys.exit(0 if float('$lfree')<5 else 1)" && state="$state low-disk-coordinator(${lfree}GB)"
    if [[ -n "${PROGRESS_DIR:-}" && -d "$PROGRESS_DIR" ]]; then
      local newest; newest="$(find "$PROGRESS_DIR" -type f -mmin "-$stall_min" | head -1)"
      [[ -z "$newest" ]] && state="$state no-progress-${stall_min}min"
    fi
    if [[ "$state" != "$last_state" ]]; then
      if [[ "$state" == ok ]]; then echo "$(date '+%F %T') $MACHINE: ok"; else alert "$state"; fi
      last_state="$state"
    fi
    sleep "$every"
  done
}

case "$CMD" in
  ping) cmd_ping ;;
  install) cmd_install "$@" ;;
  start|heal) cmd_start ;;
  status) cmd_status ;;
  run) cmd_run "$@" ;;
  shot) cmd_shot "$@" ;;
  log) cmd_log "$@" ;;
  fetch) cmd_fetch "$@" ;;
  watch) cmd_watch "$@" ;;
  *) die "unknown command $CMD" ;;
esac
