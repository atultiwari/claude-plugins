# Starter prompts

Copy a prompt into a new Claude Code chat (terminal or the desktop app's Code tab) and replace the `<...>` parts.
Plugins must be installed first: see [INSTALL.md](INSTALL.md). The plugin's skills start by themselves from plain
words; naming the skill ("use rea-study") also works.

## rea-kit

Start the chat in the folder where the new project should be created (its parent folder). Claude asks short setup
questions and shows a summary before it creates anything. Then open the new project folder in its own chat and
paste the prompt from its `START_HERE.md`.

### Start a study

**Whole app**
```
Set up a study of <app name> with rea-kit. I have <the installer at /path/to/setup.exe | the website https://... |
the app installed on my Windows laptop>. It's <mine | the owner gave consent | its licence allows it>.
I want a working rebuild.
```

**Only some features**
```
Set up a study of <app> with rea-kit, but only for <feature A> and <feature B>. Rebuild just those.
```

**One capability, then my own product**
```
Study how <app> does <capability, e.g. speech-to-text>. I don't want a clone: I want my own <CLI tool | library |
web service> for <capability>, with <my own ideas, e.g. batch processing of a folder, JSON output, a watch mode>.
```

**Add a feature to my existing project**
```
Study how <app> does <feature> and add it to my project at <path>, following my project's structure and stack.
```

**Rebuild for another OS**
```
Set up a study of <Windows app> with rea-kit and rebuild it for <macOS | Linux | Windows, macOS and Linux>.
```

**Document or audit only**
```
Set up a rea-kit study of <app> to document how it works (no rebuild).
```
```
Set up a rea-kit audit of <app> for <accuracy | privacy | security>. No rebuild.
```

**Authorised security study (rea-security)**
```
The owner/developer of <app> gave me an informal OK. Set up a rea-security study of it in <folder>.
Their goal: <in their words>. Devices: <emulator only | also my rooted <phone>>.
```
```
I want permission to security-test <app> by <owner>. Use rea-security to make the permission checklist with
suggested answers for this app, and compare it with their programme page <URL>. Don't start any testing.
```
```
Set up a rea-security study of <app> in <folder>. The owner's goal: <in their words>. Devices: <emulator only |
also my rooted <phone>>. Testing waits for the signed checklist (owner I don't know).
```

**Adopt a study that started without the kit**
```
Adopt the study in <folder> into rea-kit. Keep my files; add only what's missing.
```

### Inside a study (in the project's own chat)

**First message** (from the project's START_HERE.md)
```
Read CLAUDE.md and docs/STATUS.md first and follow them exactly. Start Stage 1 (reconnaissance) and stop at its
checkpoint.
```

**Carry on, or resume on another machine after `git pull`**
```
Continue this project. Read CLAUDE.md and docs/STATUS.md and carry on from the next step.
```

**Steer at a checkpoint**
```
Go on.
```
```
Do <feature> first, then <feature>.
```
```
You missed the <screen/menu> at <where>. Add it to the census.
```

**Status**
```
Where does the project stand? What is running, on which machine, and what is next?
```

### Verification

```
Verify <features | the next batch> against the original, <staged | full | sampled 3 cases each>.
```
```
Change the verification depth to <later | sampled>; we'll deepen it after the first release.
```
```
Resume the verification where it stopped.
```
```
This project was rebuilt earlier without checking. Take stock of what exists and verify it, sampled first.
```

### The original's mistakes

```
List every difference from the original we've found, grouped, with proof and correction status.
```
```
Use two modes: "match the original" and a corrected mode as the default. Add a page that lists the fixes.
```

### CLI and MCP

```
Add the CLI (JSON output) and the MCP server now, and make every new feature add its command and tool.
```
```
Register the rebuild's MCP server with Claude Code and call one tool to check it works.
```

### Machines

```
Which machines does this study need? We have <this Mac, a Mac mini, a Windows laptop, a VPS>.
```
```
Add my Windows laptop as a worker over Tailscale (or <a reverse SSH tunnel to my VPS | the same network>).
Give me the exact command to run on it.
```
```
Check all workers: are they alive, how much disk is free, is a run stalled?
```
```
Copy the installed program from the Windows worker (C:\Program Files\<App>) to the coordinator for analysis.
```
```
Release the Windows laptop: we don't need it for this study any more.
```

**Starting on a VPS (coordinator)**
```
I'm on my VPS. Set up a study of <app> with rea-kit; this VPS is the coordinator. When you need a Windows or macOS
machine, tell me which and give me the bootstrap command.
```

### After the study

```
Write the roadmap: what could we add or modernise beyond the original, including AI features?
```
```
Write the final report: what was found, built and verified, and what couldn't be done.
```

### Tests

Studies ask where tests run; "locally only" is the default answer. To say it up front:
```
Tests run locally only: never on GitHub (no GitHub Actions, no workflow files). Use scripts/check.sh and a pre-push hook.
```

## Tips

- One chat per project folder; a new chat resumes from `docs/STATUS.md`.
- "Go on" always means the next step written in `docs/STATUS.md`.
- Long runs report only starts, problems and the end; ask for status any time.
- Never paste passwords into a chat; when something needs a password, Claude asks you to type it yourself.
