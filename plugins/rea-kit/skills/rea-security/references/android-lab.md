# Android lab: one set of emulators per app

Keep each app's lab separate from every other project's: root, frida-server, proxy certificates and network
blocks must never leak into another study. Before creating anything, list existing AVDs
(`avdmanager list avd -c`) and running emulators (`adb devices -l`, `adb -s <serial> emu avd name`), record in
CLAUDE.md which belong to other projects, and never start, stop, wipe or change them.

## Two AVDs per app

| AVD | System image | Use |
|---|---|---|
| `<app>-play` | Google Play image (`google_apis_playstore`) | Install from Play the normal way; see how the unmodified app behaves; copy the genuine APK set. Not rootable |
| `<app>-lab` | Google APIs image (`google_apis`, no Play Store) | `adb root` works: Frida, proxy, iptables. All active work happens here |

On Apple Silicon use `arm64-v8a` images. Use an API level the installed Frida supports; check installed images
with `ls ~/Library/Android/sdk/system-images/*/*` before downloading a new one.

```bash
avdmanager create avd -n <app>-play -k "system-images;android-35;google_apis_playstore;arm64-v8a" -d pixel_7
```

```bash
avdmanager create avd -n <app>-lab -k "system-images;android-35;google_apis;arm64-v8a" -d pixel_7
```

Give the lab its own port so serials never collide with other projects' emulators (pick a free even port from
5554 to 5682 and write it in CLAUDE.md):

```bash
emulator -avd <app>-lab -port 5580 -writable-system -no-snapshot-load
```

```bash
adb -s emulator-5580 root
```

## Moving the app across

1. On `<app>-play`, the user signs in to Play (they type the password) and installs the app.
2. `adb -s <play serial> shell pm path <package>`, then `adb pull` every path into `analysis/apk/` (git-ignored).
3. `adb -s emulator-5580 install-multiple analysis/apk/*.apk`.

An app that uses pairip or Play Integrity may refuse to start on the lab AVD. That is Stage 2's job, and needs C8
and C9.

## frida-server

Match the host's Frida version exactly (`frida --version`). Download `frida-server-<version>-android-arm64.xz`
only from Frida's official GitHub releases, unpack it, then:

```bash
adb -s emulator-5580 push frida-server /data/local/tmp/ && adb -s emulator-5580 shell "chmod 755 /data/local/tmp/frida-server && /data/local/tmp/frida-server -D"
```

Rename the binary and change its port if the app looks for Frida by name or default port (C8).

## Blocking one app's network (needed for F3/F4)

```bash
adb -s emulator-5580 shell "iptables -A OUTPUT -m owner --uid-owner \$(stat -c %u /data/data/<package>) -j REJECT"
```

Remove it with the same command using `-D` instead of `-A`. Check that it works before relying on it: with the
block on, the app's requests must fail in the proxy and in logcat. Record every on/off in docs/STATUS.md.

## Proxy and certificate (C6)

Run the proxy on the Mac (mitmproxy or Burp), point the lab at it
(`adb shell settings put global http_proxy <mac ip>:<port>`, and `:0` to clear), and install the proxy's CA as
a system certificate on the writable-system lab. Apps that pin certificates or trust only system CAs need C7.

## Widevine limit

Emulators give Widevine **L3** only. If the app insists on L1 for protected media, it will not play on any
emulator; record that as a finding, and use a rooted physical test phone for that part only if the user has one
and C2 is ticked.

## Clean-up at the end

Delete frida-server and proxy settings from the lab, remove iptables rules, and, once evidence is deleted, offer
to delete the app's AVDs (only with the user's yes).
