# Health checks, stalls and resuming

What goes wrong on long remote runs, and the guard for each:

| Problem | Guard |
|---|---|
| Worker process dies silently | heartbeat every second; `watch` restarts it via `start`; alert if that fails |
| Link drops (Wi-Fi, sleep, VPS restart) | SSH keepalives and hard timeouts (fail in ~15 s, never hang); runners retry a failed step; `watch` reports "unreachable" and "ok" again |
| Machine asleep or signed out | alert asks the owner to wake it or sign in; runs pause, nothing is lost |
| Disk full (coordinator or worker) | free space in the heartbeat; `watch` alerts below 5 GB; runners check before each case and pause |
| A run stalls without an error | `PROGRESS_DIR` + `STALL_MINUTES`: alert when no new output file appears |
| The original app crashes on a case | the case's files are incomplete; the runner records the crash, restarts the app, retries once; a second crash is a finding |
| The original's settings drift | settings compared with the baseline before and after every case; a difference stops the run |

## Resuming
- Every case writes its own files; a case is complete when its last file exists.
- Runners skip complete cases, so a rerun continues where it stopped, on the same or another worker.
- The coordinator commits captures per request; docs/STATUS.md "Running now" says which request runs where.

## Reporting
Long runs report only case starts, problems and the end. The `watch` loop prints only changes. Use ALERT_CMD
for a phone notification (for example `ntfy publish <topic>` or a mail command) when a person is needed.
