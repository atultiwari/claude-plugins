# Connecting a coordinator to workers

Default: **Tailscale**. It works on any network, connects directly (peer to peer) when both machines are on the
same network, needs no machine in between and no open ports. Use the reverse tunnel when Tailscale is not
possible on a machine, and the plain same-network setup only for quick tests.

## Tailscale (default)
A free private network (WireGuard) between your devices. Works behind home routers, on any network, without
opening ports.
1. The owner installs Tailscale on the worker and the coordinator (the bootstrap offers to on Windows) and signs
   in to both with the same account.
2. The worker's Tailscale address (`tailscale ip -4`, 100.x.y.z) or MagicDNS name goes in the coordinator's SSH
   config. On a VPS: `curl -fsSL https://tailscale.com/install.sh | sh` then `sudo tailscale up` (the owner runs
   these and signs in).
3. Optional: Tailscale ACLs so only the coordinator may reach the workers' port 22.

4. On a server whose DNS must stay untouched (for example one running Docker apps), start Tailscale with
   `--accept-dns=false`. Machine names then do not resolve through the system's DNS; set `TS_NAME=<name>` in the
   machine's `.env` and the coordinator asks Tailscale for the address (`tailscale ip -4 <name>`).
5. On a server, turn off key expiry for its machine in the Tailscale admin console so it stays on the tailnet.

## Same network (quick tests)
The worker's SSH server (port 22) is reachable on the local network. Windows: the bootstrap opens port 22 for
Private networks only, so the network must be marked Private. Use the worker's local address or name in the
coordinator's SSH config. Simple, but only works while both are on that network.

## Reverse SSH tunnel
No extra software. The worker keeps an outgoing SSH connection to the VPS and forwards a port on the VPS's
loopback back to its own SSH server. The VPS then reaches the worker at `127.0.0.1:<port>`.
- The bootstrap creates a tunnel key on the worker and prints one line for the VPS's
  `~<vps-user>/.ssh/authorized_keys`, restricted so that key can only open that one forward:
  `restrict,port-forwarding,permitlisten="127.0.0.1:22022",command="/bin/false" ssh-ed25519 AAAA...`
- Use a dedicated VPS user with no other rights. Keep `GatewayPorts no` in the VPS's sshd_config so the forward
  stays on loopback.
- The tunnel restarts itself (a loop with keepalives) and starts at sign-in. One port per worker (22022, 22023,
  ...).
- Coordinator SSH config on the VPS:
  ```
  Host win-worker
    HostName 127.0.0.1
    Port 22022
    User <worker user>
    IdentityFile ~/.ssh/rea_coordinator
  ```
- More fragile than Tailscale across sleep and network changes; the watch loop notices and the tunnel
  reconnects within ~30 s once the worker is back.

## Tested
Tailscale: a VPS coordinator (on the tailnet with `--accept-dns=false`) reached a Windows 11 PC and two Macs by
Tailscale name (`TS_NAME`): bootstrap, ping, install, start, status and jobs.
The reverse tunnel was tested from an Ubuntu VPS (OpenSSH 9.6) to a Windows 11 PC and two Macs at once (ports 22031-22033): install, start, status, jobs with uploaded files, screenshots, and automatic reconnection about 15 s after the tunnel was cut.

## Both
Set up Tailscale and the tunnel (two `.env` files, e.g. `win-ts` and `win-tun`, for the same worker). If one
path fails, `rea-remote.sh win-tun ping` tells whether the other works.
