# The scope gate

With the owner's informal OK (`owner-ok.md`), none of this applies: `docs/SCOPE.md` is one line, "Owner's OK:
all items Yes, except publishing, sharing builds outside the user's own devices, and other use of the clean
copy". The rest of this file is for the checklist gate.

## docs/SCOPE.md

Built from `docs/AUTHORISATION.md` at the start of the study, and rebuilt whenever the owner sends a new answer.
One row per checklist item:

| Item | Activity (short) | Owner's answer | Conditions | Source (email date) |
|---|---|---|---|---|
| C3 | Frida hooking on test devices | Yes | emulators and Pixel 6 only | 2026-12-20 |
| G4 | Attack Widevine itself | No | | 2026-12-20 |
| E9 | Automated scanners | (blank) = No | | |

Under the table: the in-scope hosts (E1), the out-of-scope hosts (E3), the agreed rate (E8), the identifying
header (A3.1), the test window (A2.4), the urgent contact (A1.4, name only) and the deletion deadlines (G9, J4).

## Which item each kind of action needs

| Action | Needs |
|---|---|
| Copy the APK set off a test device, unpack, decompile (any framework) | B1 to B6 |
| Run on emulator / rooted phone | C1 / C2 |
| Frida, any hook | C3 |
| Read memory or local storage | C4 / C5 |
| Proxy the app's traffic / bypass pinning | C6 / C7 |
| Get past root, emulator, debugger or Frida detection | C8 |
| Get past Play Integrity, licence checks, pairip | C9 |
| Get past screenshot blocking, record the screen | C10 |
| Patch and re-sign the APK | D1, D2 |
| Any request to the owner's servers sent by hand or script | E4 plus the host in E1 |
| Two-account authorisation tests | E6 |
| Rate-limit tests, scanners | E8, E9 |
| Fake a paid plan locally | F3 and F4 (network blocked) |
| Send a made-up receipt to the server | F5 |
| Find how protected content reaches the device | G1, G2 |
| Download protected content as proof | G5 to G9 |
| Look at piracy channels / run piracy tools in a VM | G10 / G11 |
| Check that a found secret works | J2 |
| Publish anything about the study | K4 |
| Rebuild any feature | L3 (and then `rea-study`, separate folder) |

Ordinary use of the app on the lab AVD with the researcher's own test account (sign in, browse, play free
content) needs only C1 or C2.

## When the answer is unclear

"Anything needed", "full access", "go ahead" and similar wording count as unclear for items marked ★ in the
checklist (A4, C7, E, F3, G5 to G9, H5, H6). Write the exact question to the owner in docs/STATUS.md under
"Open questions to the owner" and carry on with work that is clearly allowed.
