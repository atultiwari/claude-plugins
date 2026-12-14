# Claude Code plugins

A small Claude Code plugin marketplace.

| Plugin | What it does |
|---|---|
| [rea-kit](plugins/rea-kit/README.md) | Study an app with REA (reverse engineering), rebuild some or all of it, verify the rebuild against the original, fix the original's proven errors, and run the work across several machines. |
| board | Reports Claude Code sessions, features, phases and blockers to a self-hosted Claude Board. Its source repo is private, so it installs only on the owner's machines. |

## Starter prompts

Ready-to-paste prompts for starting and steering work: [PROMPTS.md](PROMPTS.md).

## Install

Full guide for macOS, Windows, a VPS, the terminal and the Claude desktop app: [INSTALL.md](INSTALL.md).

Quick start:

In Claude Code:

```
/plugin marketplace add atultiwari/claude-plugins
/plugin install rea-kit@atultiwari
```

Or from a terminal:

```bash
claude plugin marketplace add atultiwari/claude-plugins
```

```bash
claude plugin install rea-kit@atultiwari
```

Update later with `claude plugin marketplace update atultiwari` and `claude plugin update rea-kit@atultiwari`.

## Licence

MIT, see [LICENSE](LICENSE).
