# .rea/machines/<name>.env

One file per worker in the project (not secret: no passwords or private keys in it).

Tailscale (recommended): name the machine as Tailscale shows it; the script asks Tailscale for its address, so it
works even where MagicDNS is off (for example a server started with `--accept-dns=false`).
```
TS_NAME=win-laptop           # the machine's name in `tailscale status`
SSH_USER=alice               # the worker's user name
OS=windows
KEY=~/.ssh/rea_coordinator
```

Otherwise (same network, or a reverse tunnel):
```
HOST=win-worker              # SSH config alias or user@host
OS=windows                   # windows | unix
PORT=22                      # 22022 etc. for a reverse tunnel reached on the VPS's loopback
KEY=~/.ssh/rea_coordinator   # optional; the coordinator's private key for this worker
BRIDGE=C:\\rea-bridge         # optional; default C:\rea-bridge (Windows) or ~/rea-bridge
PROGRESS_DIR=cleanroom/fixtures/settings   # optional; newest file = progress, for stall alerts
STALL_MINUTES=30             # optional
ALERT_CMD="ntfy publish my-topic"          # optional; gets the message as its last argument
```

Run the coordinator from the project folder: `<skill>/scripts/rea-remote.sh <name> status`.
`REA_MACHINES_DIR` changes the folder; `REA_SHOTS` changes where screenshots go; `REA_TIMEOUT` (seconds) changes a
job's time limit.
