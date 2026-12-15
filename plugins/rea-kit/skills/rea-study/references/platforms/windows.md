Allowed: the installed program's files you may study (EXE/DLL, resources, help files, data files), its windows
and their text, its own copy/export output, and files it writes during normal use in the test VM.

REA tools that fit: binary_overview, inspect_pe_imports, inspect_pe_resources, inspect_pe_load_config,
inspect_pe_certificates, list_strings, search_strings, decompile and procedure_* tools, read_function_instructions
(where the decompiler loses values), inspect_managed_artifact and the managed-code tools for .NET.
Read stack tables and initialisers from the assembly, not by eye.

Observer: a separate observer session drives the program in the named VM (UI Automation or window messages,
the program's own Copy/Export). It checks the inputs echoed by the program for every case, logs every setting
change, restores it, and closes without saving. The main session never drives the VM directly.

Windows safety: never modify the installation or its registry settings except through the program's own UI
(logged and restored); ask before installing anything in the VM or touching snapshots.

With the owner's informal OK (`../../../rea-security/references/owner-ok.md`): debugging, hooking (Frida,
x64dbg), patching the program, and getting past licence or anti-tamper checks to run and observe it are allowed
on the project's own machines and VMs. Sharing patched builds or the rebuild outside them waits for written
permission.
