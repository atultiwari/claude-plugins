Allowed: the installed app's files you may study (app.asar or app folder, main/renderer JS bundles, preload
scripts, native modules, resources), its windows, DevTools-visible DOM in the test environment, and network
traffic during normal use.

REA tools that fit: inspect_desktop_application, inspect_electron_fuses, inspect_electron_page,
list_electron_targets, capture_electron_scenario, analyze_javascript_application, analyze_web_bundle,
trace_web_module_imports, observe_javascript_runtime, plus the native tools for .node modules.

Observer: drive the app's windows through its renderer (capture_electron_scenario) or Accessibility; capture
DOM text and IPC/network messages rather than screenshots.

Electron safety: as for web apps — no sign-in with real accounts, no writes to the app's backend; don't change
the app's stored data or settings except through its UI (logged and restored).
