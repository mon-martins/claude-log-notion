# Claude Logs

Centralized logging system for recording activities, decisions, and ideas from interactions with Claude across all platforms (Code, Web, Desktop, Mobile).

## What it does

- **Activities** — Automatic logging of commits, completed tasks, bug fixes, deploys
- **Decisions** — Extracts decisions from meeting transcripts and discussions
- **Ideas** — Captures ideas, improvements, and topics to investigate
- **Time tracking** — Records session duration for Claude Code activities
- **Cross-platform search** — Query your logs from any Claude interface

## Architecture

```
+---------------+     +---------------+     +---------------+
| Claude Code   |     | Claude Web    |     |Claude Mobile  |
|  (auto-log)   |     |  (on demand)  |     |  (on demand)  |
+-------+-------+     +-------+-------+     +-------+-------+
        |                      |                     |
        +----------+-----------+---------------------+
                   |
             Notion MCP
                   |
       +-----------+-----------+
       |   Claude Logs         |
       |   +-- Activities DB   |
       |   +-- Decisions DB    |
       |   +-- Ideas DB        |
       |   +-- Conventions pg  |
       +-----------------------+
```

## Prerequisites

- A [Notion](https://notion.so) account (free tier works)
- [Claude](https://claude.ai) account with Notion MCP connector enabled
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed (for auto-logging)

## Quick Install

### Windows (PowerShell)
```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1
```

### macOS / Linux
```bash
bash setup.sh
```

### Manual Install
See [INSTALL.md](INSTALL.md) for step-by-step instructions.

## How it works

1. **Notion databases** store all logs with structured metadata (tags, dates, projects)
2. **Conventions page** in Notion is the single source of truth for format and rules
3. **Claude Code** reads `~/.claude/CLAUDE.md` and auto-logs commits and activities
4. **Claude Web/Desktop/Mobile** reads User Preferences and logs on demand
5. All platforms fetch instructions from Notion before creating logs

## Usage

### Automatic (Claude Code)
Just use Claude Code normally. After every commit, a log is created automatically.

### On demand (any platform)
- **Report a completed activity** -> logs it in Activities
- **Request to record an idea** -> logs it in Ideas
- **Upload a meeting transcript** -> extracts and logs all decisions
- **Announce a decision** -> logs it in Decisions

### Searching
Ask Claude about past activities, decisions, or ideas in natural language. It will search your Notion databases and return relevant results.

## Customization

All logging rules live in the **Conventions & Instructions** page in Notion. Edit it to:
- Add new subtypes or tags
- Change the page body templates
- Modify triggers
- Adjust language rules

No need to update local files — all platforms read from Notion.

## License

MIT
