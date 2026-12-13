# Android playbooks

Each playbook says what to look for, where, and what counts as proof. Every one needs the checklist items in
brackets; check `docs/SCOPE.md` first. Prefer REA tools for finding code (search_android_classes,
inspect_android_method, trace_android_references, inspect_android_jni_bindings, the Hermes and Dart tools) and
Frida for runtime, in memory, before patching files.

## Identify the framework first (B)

Native Kotlin/Java, React Native (Hermes bytecode in `assets/index.android.bundle`), Flutter (`libapp.so`),
Unity (`libil2cpp.so` + metadata), Xamarin/MAUI, or a WebView shell. Protections and hooks differ for each:
in React Native and Flutter, much of the logic is in JS or Dart, not Java.

## Will not start on the lab (C8, C9)

- Look for: root checks (su paths, Magisk, test-keys, writable /system), emulator checks (`ro.kernel.qemu`,
  `ro.hardware` goldfish/ranchu, build fingerprint, sensors, telephony), debugger and Frida checks (ports, thread
  names, `/proc/self/maps`), Play Integrity / SafetyNet calls, pairip (`com.pairip` classes, `libpairipcore.so`),
  commercial protectors (Promon, Appdome, DexGuard, Talsec).
- Approach: find the decision point (the method whose result makes the app close or warn) and change its result
  in memory; for pairip, the licence-check entry and the native integrity check. Patch the APK only if in-memory
  fails and D1/D2 are ticked.
- Proof: the app running on the lab, the hook script, and the exact decision points. The finding is the
  weakness of the check (client-side only, single point, no server verification), not the bypass itself.

## Certificate pinning (C6, C7)

- Look for: OkHttp `CertificatePinner`, network security config `pin-set`, custom `TrustManager`, native
  pinning in Flutter (BoringSSL inside `libflutter.so`), React Native modules.
- Proof: the app's traffic visible in the proxy; which pinning layers existed.

## Paid plan and entitlement (F3, F4; F5 for server tests)

- Look for: where the app decides "is paid" (a flag in a profile response, a local cache, a Play Billing
  purchase check, RevenueCat or similar SDK state), and whether paid content is fetched with a server check.
- Approach: with the app's network **blocked** (F4), force the "paid" decision in memory and see what unlocks
  offline: that shows what is shipped in the app or cached. Then, with the network on and **no** fake state, test
  whether the server hands paid content to a free account (E7). Never send a faked entitlement to a server
  unless F5 is ticked.
- Proof: which content is protected only by the client flag versus by the server.

## Content protection and DRM (G1 to G9, G13)

- Map the pipeline: content list API, the request that returns a stream URL or a key or licence, the player
  (ExoPlayer/Media3, a vendor SDK), DRM scheme (Widevine level requested, ClearKey, AES-128 HLS, custom
  encryption), offline download store and how it is encrypted, watermarking.
- Questions to answer: Is the stream URL signed, short-lived and tied to the account and device? Is the HLS key
  fetched with authentication, and can it be reused? Does the app accept L3? Are offline files encrypted with a
  key held only in hardware-backed storage? Does screen recording show content (FLAG_SECURE, C10)? Does the
  watermark identify the account and survive re-encoding?
- Never attack the Widevine CDM, keybox or device keys (G4 is No by default).
- Proof: the minimum allowed download (G6) with its SHA-256 in docs/EVIDENCE.md, plus a short screen recording;
  never the full library.

## Piracy in the wild (G10 to G12)

- Look at public channels and sites only to learn the methods and tools they claim to use; match each claim to
  what Stages 2 to 4 found. Run piracy tools only in an isolated VM if G11 is ticked. Never download pirated
  copies of the owner's content or pay pirates (G12).

## Secrets in the app (B, J)

- Look in resources, `BuildConfig`, native strings, the JS bundle, Dart snapshot, Firebase config, and traffic.
- Report masked (first 4 and last 4). One read-only check that it works, only if J2 is ticked. Typical findings:
  over-privileged cloud keys, writable storage buckets, admin API tokens, signing keys.

## Server side (E)

- Only listed hosts, agreed rate, agreed header, own test accounts. Typical findings: missing server-side plan
  checks, IDOR between accounts, tokens that do not expire or survive logout, device limits enforced only in the
  app, rate limits missing on login or OTP endpoints (test at low volume and stop).
