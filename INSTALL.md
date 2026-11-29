# Installing the plugins

The marketplace is the GitHub repository `atultiwari/claude-plugins`; its name inside Claude Code is
`atultiwari`, so a plugin's id is `<plugin>@atultiwari` (for example `rea-kit@atultiwari`). The repository is
public: no GitHub sign-in is needed.

A plugin installed at **user scope** in the terminal, the Claude desktop app (Code tab) or the VS Code extension
is available in the other two on the same computer: they share `~/.claude`. Each computer installs separately.

## 1. Install Claude Code (once per computer)

| Computer | Command |
|---|---|
| macOS, Linux, VPS, WSL | `curl -fsSL https://claude.ai/install.sh \| bash` |
| macOS with Homebrew | `brew install --cask claude-code` |
| Windows (PowerShell) | `irm https://claude.ai/install.ps1 \| iex` |
| Windows (WinGet) | `winget install Anthropic.ClaudeCode` |

Check with `claude --version`; `claude doctor` diagnoses problems. On Windows, Git for Windows is recommended
(it gives Claude a Bash shell). The desktop app is downloaded from claude.ai/download and includes Claude Code in
its **Code** tab.

## 2. Add the marketplace and install a plugin

### Terminal (macOS, Windows, Linux, VPS)

```bash
claude plugin marketplace add atultiwari/claude-plugins
```

```bash
claude plugin install rea-kit@atultiwari
```

The default scope is user (all your projects on this computer). For one project only, run it inside the
project with `--scope project` (shared with everyone who clones it, via `.claude/settings.json`) or `--scope
local` (only you).

### Inside a Claude Code session (terminal)

```
/plugin marketplace add atultiwari/claude-plugins
/plugin install rea-kit@atultiwari
/reload-plugins
```

No restart is needed: `/reload-plugins` loads it into the open session, or start a new session.

### Claude desktop app (macOS and Windows, Code tab)

1. Add the marketplace once from a terminal on that computer (the desktop app lists plugins from marketplaces
   you have added; it has no documented button to add a marketplace):
   `claude plugin marketplace add atultiwari/claude-plugins`
2. In a Code session, click **+** next to the prompt box, then **Add plugins** (or **Plugins > Browse
   plugins** / **Manage plugins**), pick **rea-kit**, choose the scope and install.
3. If it does not appear, quit and reopen the desktop app.

A plugin you already installed in the terminal at user scope is available in the desktop app's local Code
sessions without doing this again. Not in WSL sessions, and not in cloud sessions.

### Windows notes

- Run the commands in PowerShell or Windows Terminal (not WSL) for the desktop app and native Claude Code.
- If you use Claude Code inside WSL, install the plugin inside WSL too: WSL has its own `~/.claude`.
- The desktop app does not read PowerShell profiles; if it cannot find `claude` or `git`, set PATH in the
  Windows user environment variables and restart the app.

### A VPS or other headless server (over SSH)

```bash
curl -fsSL https://claude.ai/install.sh | bash
export CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1          # no GitHub SSH key on the server: use HTTPS
claude plugin marketplace add atultiwari/claude-plugins
claude plugin install rea-kit@atultiwari
```

Sign in by running `claude` once and following its prompt (or set an API key as described in the Claude Code
authentication docs). For long jobs, run Claude Code inside `tmux` so a dropped SSH connection does not stop it.

## 3. Updates

Third-party marketplaces do not update automatically unless you turn it on (in `/plugin` > Marketplaces).

```bash
claude plugin marketplace update atultiwari
```

```bash
claude plugin update rea-kit@atultiwari
```

## 4. Other commands

```bash
claude plugin list                                   # what is installed
claude plugin disable rea-kit@atultiwari             # keep it, turn it off
claude plugin enable rea-kit@atultiwari
claude plugin uninstall rea-kit@atultiwari
claude plugin marketplace remove atultiwari          # also removes its plugins
```

Inside a session, `/plugin` opens the same controls (Installed tab: enable, disable, update, uninstall).

## 5. Give a project the plugin automatically

Run once inside the project and commit `.claude/settings.json`:

```bash
claude plugin marketplace add atultiwari/claude-plugins --scope project
claude plugin install rea-kit@atultiwari --scope project
```

Whoever clones the project is offered the marketplace when they trust the folder, and runs
`claude plugin install rea-kit@atultiwari --scope project` once on their computer.

## 6. Where things are on disk

`~/.claude/plugins/` (Windows: `%USERPROFILE%\.claude\plugins\`): `marketplaces/atultiwari/` is the marketplace
clone, `cache/atultiwari/rea-kit/<version>/` the installed plugin.

## After installing rea-kit

- Connect the REA MCP server in Claude Code (rea-kit uses it for the analysis).
- Start with a plain request, for example: "Set up a study of <app> with rea-kit."
- Worker machines (Windows laptops, other Macs, VMs) do not need Claude Code or the plugin: the `rea-machines`
  skill gives you a bootstrap script to run on them.
