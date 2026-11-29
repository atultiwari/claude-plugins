Allowed: everything the site sends to a browser and everything visible when using it — HTML, CSS,
JavaScript bundles, images, fonts, JSON and other served files; network traffic (requests, responses,
headers); the DOM and accessibility tree; screenshots; console messages; public documentation of the
libraries the bundles use.

REA tools that fit: inspect_web_page, analyze_web_bundle, export_web_scripts, trace_web_module_imports,
trace_javascript_semantics, observe_web_execution, observe_web_session, capture_browser_scenario,
inspect_web_network_capture, inspect_web_event_listeners, compare_web_screenshots, compare_web_captures,
recover_javascript_sources (only within the debug-aid rule).

Observer: a browser session driven by automation (the built-in browser pane, Claude in Chrome or Playwright).
Capture page text and DOM per route at fixed viewports (for example 390x844, 768x1024, 1440x900), network
responses as JSON, and interaction scripts (click X: Y shows). Hash routes (#section) and history routes are
both features.

Web safety: never submit forms, log in, register, pay, upload or post; read how a form works from the bundle
and HTML and stop before submit. Netlify Forms, serverless functions and third-party APIs count as writes.
