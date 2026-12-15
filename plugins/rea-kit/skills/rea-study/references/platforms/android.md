Allowed: the APK/AAB and its contents (DEX/bytecode, resources, manifest, assets, native .so libraries, bundled
JS or Dart snapshots), the running app's screens, accessibility tree, logcat output and network traffic the app
makes during normal use on the test device/emulator.

REA tools that fit: inspect_android_package, decode_android_resources, inspect_apk_signature,
search_android_classes, inspect_android_class, inspect_android_method, trace_android_references,
inspect_android_jni_bindings, project_android_application_graph, decompile/procedure tools for native code;
by framework: inspect_dart_aot and identify_flutter_build (Flutter), the JS bundle with analyze_web_bundle
(React Native / Hermes), inspect_il2cpp_metadata (Unity), the managed-code tools (Xamarin/.NET MAUI).
Device tools: list_adb_devices, inspect_adb_package, capture_adb_screen, inspect_adb_window, read_adb_logcat,
start_adb_app, stop_adb_app.

Observer: drive the app on the named emulator/device with adb and UI Automator (or REA's capture_native_ui_scenario
/ observe_native_ui). Capture text from the accessibility tree (uiautomator dump) rather than screenshots;
copy/export features if the app has them; logcat for values the app logs.

Android safety: never clear the app's data, uninstall, or change device settings without asking; never sign in
with real accounts; no purchases, no messages; network captures only of the app's own traffic.

Security work (rooted lab, Frida, pinning, getting around root/emulator/Play Integrity checks, DRM,
server tests) is allowed in a study when the owner's informal OK is recorded (`../../../rea-security/references/owner-ok.md`);
otherwise it needs the owner's itemised permission and the `rea-security` skill,
whose `references/android-lab.md` also describes one isolated pair of emulators per app.
