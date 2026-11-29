#!/usr/bin/env bash
# rea-kit: release this Mac or Linux machine after a study. Stops the worker and the tunnel and removes their
# services; asks before removing the coordinator's key or the worker folder.
set -uo pipefail
BRIDGE="$HOME/rea-bridge"
ask() { read -r -p "$1 [y/N] " a; [[ "$a" =~ ^(y|yes)$ ]]; }
if [[ "$(uname)" == Darwin ]]; then
  for l in worker tunnel; do
    launchctl bootout "gui/$(id -u)/dev.rea-kit.$l" 2>/dev/null && echo "stopped $l"
    rm -f "$HOME/Library/LaunchAgents/dev.rea-kit.$l.plist"
  done
else
  for u in rea-worker rea-tunnel; do
    systemctl --user disable --now "$u.service" 2>/dev/null && echo "stopped $u"
    rm -f "$HOME/.config/systemd/user/$u.service"
  done
  systemctl --user daemon-reload
fi
pkill -f "$BRIDGE/worker.py" 2>/dev/null; pkill -f "$BRIDGE/tunnel" 2>/dev/null
rm -f "$BRIDGE/worker.lock"
if ask "Remove the coordinator's key from ~/.ssh/authorized_keys? (you choose the line)"; then
  nl -ba "$HOME/.ssh/authorized_keys"
  read -r -p "Line number to delete: " n
  [[ "$n" =~ ^[0-9]+$ ]] && sed -i.bak "${n}d" "$HOME/.ssh/authorized_keys" && echo "removed line $n (backup .bak)"
fi
ask "Delete $BRIDGE (captures already copied to the coordinator)?" && rm -rf "$BRIDGE"
echo "Released. Remote Login / the SSH server is left as it was; turn it off in system settings if you wish."
