#!/usr/bin/env bash
# rea-kit: make this Mac or Linux machine a worker that a coordinator can drive over SSH.
# Run it yourself in a terminal (it uses sudo only where it says so). It asks before every change.
#
#   bash bootstrap-unix.sh --key "ssh-ed25519 AAAA... coordinator" [--mode tailscale|tunnel|lan]  (default tailscale)
#        [--vps-host vps.example.com] [--vps-user rea] [--tunnel-port 22022] [--at-login]
#
# Undo with release-unix.sh.
set -euo pipefail
KEY=""; MODE=tailscale; VPS_HOST=""; VPS_USER=rea; TPORT=22022; AT_LOGIN=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --key) KEY="$2"; shift 2 ;;
    --mode) MODE="$2"; shift 2 ;;
    --vps-host) VPS_HOST="$2"; shift 2 ;;
    --vps-user) VPS_USER="$2"; shift 2 ;;
    --tunnel-port) TPORT="$2"; shift 2 ;;
    --at-login) AT_LOGIN=1; shift ;;
    *) echo "unknown option $1" >&2; exit 2 ;;
  esac
done
[[ "$KEY" =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-[^ ]+)\ [A-Za-z0-9+/=]+ ]] || { echo "--key must be one public key line" >&2; exit 2; }
[[ "$MODE" =~ ^(lan|tailscale|tunnel)$ ]] || { echo "--mode lan|tailscale|tunnel" >&2; exit 2; }
[[ "$MODE" != tunnel || -n "$VPS_HOST" ]] || { echo "tunnel mode needs --vps-host" >&2; exit 2; }
BRIDGE="$HOME/rea-bridge"; OS="$(uname)"
ask() { read -r -p "$1 [y/N] " a; [[ "$a" =~ ^(y|yes)$ ]]; }
step() { printf '\n== %s\n' "$1"; }

step "1. SSH server"
if [[ "$OS" == Darwin ]]; then
  if nc -z -G 2 localhost 22 2>/dev/null; then echo "Remote Login (SSH) is already on."
  elif ask "Turn on Remote Login (SSH) for this Mac? (sudo asks for your password in your own terminal)"; then
    sudo systemsetup -setremotelogin on
  else exit 1; fi
else
  if ! systemctl is-active --quiet ssh && ! systemctl is-active --quiet sshd; then
    if ask "Install/enable the OpenSSH server (needs sudo)?"; then
      command -v apt-get >/dev/null && sudo apt-get install -y openssh-server
      sudo systemctl enable --now ssh 2>/dev/null || sudo systemctl enable --now sshd
    else exit 1; fi
  fi
fi

step "2. The coordinator's key"
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"; touch "$HOME/.ssh/authorized_keys"; chmod 600 "$HOME/.ssh/authorized_keys"
KEY_BODY="$(echo "$KEY" | awk '{print $2}')"     # compare the key itself, not its comment
if grep -qF "$KEY_BODY" "$HOME/.ssh/authorized_keys"; then echo "The coordinator's key is already allowed."
else
  if ask "Allow the coordinator's key to sign in as $USER?"; then
    cp "$HOME/.ssh/authorized_keys" "$HOME/.ssh/authorized_keys.rea-backup"; echo "$KEY" >> "$HOME/.ssh/authorized_keys"
  else exit 1; fi
fi

step "3. Python"
command -v python3 >/dev/null || { echo "Install Python 3 (python.org, or your package manager), then run this again."; exit 1; }
echo "python: $(command -v python3)"

step "4. Worker folder and service"
mkdir -p "$BRIDGE"/{in,out,actions,files,logs}
if [[ "$OS" == Darwin ]]; then
  PL="$HOME/Library/LaunchAgents/dev.rea-kit.worker.plist"
  mkdir -p "$(dirname "$PL")"
  cat > "$PL" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>dev.rea-kit.worker</string>
  <key>ProgramArguments</key><array><string>$(command -v python3)</string><string>$BRIDGE/worker.py</string></array>
  <key>RunAtLoad</key><$([[ $AT_LOGIN == 1 ]] && echo true || echo false)/>
  <key>StandardErrorPath</key><string>$BRIDGE/logs/launchd.err</string>
</dict></plist>
EOF
  launchctl bootout "gui/$(id -u)/dev.rea-kit.worker" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$PL"
  echo "LaunchAgent dev.rea-kit.worker loaded. For screenshots and clicks, allow Python in System Settings >"
  echo "Privacy & Security > Screen Recording and Accessibility when macOS asks."
else
  UD="$HOME/.config/systemd/user"; mkdir -p "$UD"
  cat > "$UD/rea-worker.service" <<EOF
[Unit]
Description=rea-kit worker
[Service]
ExecStart=$(command -v python3) $BRIDGE/worker.py
Restart=on-failure
[Install]
WantedBy=graphical-session.target
EOF
  systemctl --user daemon-reload
  [[ $AT_LOGIN == 1 ]] && systemctl --user enable rea-worker.service
  echo "systemd user unit rea-worker.service installed."
fi

if [[ "$MODE" == tailscale ]]; then
  step "5. Tailscale"
  TS="$(command -v tailscale || true)"
  for c in /opt/homebrew/bin/tailscale /usr/local/bin/tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale; do
    [[ -z "$TS" && -x "$c" ]] && TS="$c"
  done
  if [[ -n "$TS" ]]; then echo "Tailscale address of this machine: $("$TS" ip -4 2>/dev/null | head -1)"
  else echo "Install Tailscale from https://tailscale.com/download and sign in with the coordinator's account."; fi
fi

if [[ "$MODE" == tunnel ]]; then
  step "5. Reverse SSH tunnel to $VPS_HOST"
  TK="$BRIDGE/tunnel_key"
  [[ -f "$TK" ]] || ssh-keygen -t ed25519 -N "" -C "rea-tunnel-$(hostname)" -f "$TK" >/dev/null
  cat > "$BRIDGE/tunnel.sh" <<EOF
#!/usr/bin/env bash
while true; do
  ssh -N -i "$TK" -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes \\
      -o StrictHostKeyChecking=accept-new -R 127.0.0.1:$TPORT:localhost:22 $VPS_USER@$VPS_HOST
  sleep 15
done
EOF
  chmod +x "$BRIDGE/tunnel.sh"
  if [[ "$OS" == Darwin ]]; then
    TP="$HOME/Library/LaunchAgents/dev.rea-kit.tunnel.plist"
    cat > "$TP" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>dev.rea-kit.tunnel</string>
  <key>ProgramArguments</key><array><string>$BRIDGE/tunnel.sh</string></array>
  <key>RunAtLoad</key><true/><key>KeepAlive</key><true/>
</dict></plist>
EOF
    echo "Load it after the VPS accepts the key: launchctl bootstrap gui/$(id -u) $TP"
  else
    cat > "$UD/rea-tunnel.service" <<EOF
[Unit]
Description=rea-kit reverse SSH tunnel
[Service]
ExecStart=$BRIDGE/tunnel.sh
Restart=always
[Install]
WantedBy=default.target
EOF
    systemctl --user daemon-reload
    echo "Start it after the VPS accepts the key: systemctl --user enable --now rea-tunnel.service"
  fi
  echo "Add this line to ~$VPS_USER/.ssh/authorized_keys on the VPS (it may only open the tunnel):"
  echo "restrict,port-forwarding,permitlisten=\"127.0.0.1:$TPORT\",command=\"/bin/false\" $(cat "$TK.pub")"
fi

step "Done"
echo "user: $USER   host: $(hostname)"
echo "On the coordinator: put HOST/OS=unix/PORT in .rea/machines/<name>.env, then: rea-remote.sh <name> ping"
