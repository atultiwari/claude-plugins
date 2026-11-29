Allowed: the app bundle or IPA you may study (Mach-O binaries, frameworks, Info.plist, asset catalogs,
storyboards/nibs, bundled JS or Dart), the running app's screens and accessibility tree in the Simulator or on a
test device, and its network traffic during normal use. Encrypted App Store binaries are not decrypted.

REA tools that fit: inspect_macho, get_objc_classes, get_objc_protocols, analyze_swift_types, demangle_swift,
inspect_plist, inspect_asset_catalog, decode_interface_builder, inspect_keyed_archive, project_apple_application_graph,
decompile/procedure tools; inspect_dart_aot (Flutter), analyze_web_bundle (React Native), inspect_il2cpp_metadata (Unity).

Observer: the iOS Simulator (attach, launch, screenshot, tap, text) or REA's capture_native_ui_scenario /
observe_native_ui; capture text from the accessibility hierarchy, not screenshots, where possible.

iOS safety: never sign in with a real Apple ID or account; no purchases; don't reset the Simulator or device
without asking.
