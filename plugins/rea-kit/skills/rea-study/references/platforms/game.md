Allowed: the game build you may study (Unity: global-metadata.dat, IL2CPP binary or managed assemblies, asset
bundles; Unreal: pak files you may open, executables; Godot: .pck and scripts), screen output and logs during
normal play in the test environment.

REA tools that fit: inspect_il2cpp_metadata, inspect_managed_artifact and the managed-code tools (Unity Mono),
binary_overview and decompile tools for native builds, list_strings/search_strings, inspect_gpu_code_objects
for shaders, inspect_model_artifact for data files.

Observer: play-through scripts in the named environment, recording screens, logs and any exported data; for
rules (scoring, physics constants, drop tables) extract the values from the build and confirm them by play.

Game safety: never touch online multiplayer, accounts, purchases or anti-cheat; offline/single-player only; no
cheating against other players. Do not bypass DRM or anti-tamper, unless the owner's informal OK is recorded
(`../../../rea-security/references/owner-ok.md`), and then only on the project's own devices. Reuse of art, music and levels needs the
owner's permission and is never published without it.
