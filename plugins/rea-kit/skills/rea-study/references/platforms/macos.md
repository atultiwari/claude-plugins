Allowed: the .app bundle you may study (Mach-O binaries, frameworks, Info.plist, nibs/storyboards, assets,
bundled scripts), its windows and accessibility tree, its own copy/export output, and files it writes during
normal use.

REA tools that fit: inspect_macho, get_objc_classes, analyze_swift_types, demangle_swift, inspect_plist,
decode_interface_builder, inspect_asset_catalog, inspect_desktop_application, decompile/procedure tools,
capture_native_ui_scenario, observe_native_ui, trace_native_ui_action.

Observer: drive the app through Accessibility (or REA's native UI capture) in a separate observer session;
prefer the app's Copy/Export and the accessibility tree to screenshots.

macOS safety: never change system settings or grant permissions without asking; don't sign in with real
accounts; close without saving.
