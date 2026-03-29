**This is the single source of truth for all Claude logging instructions.** All Claude platforms (Code, Web, Desktop, Mobile) must read this page before creating any log.

## Database IDs

| Database | Data Source ID |
| --- | --- |
| Activities | `ACTIVITIES_DATA_SOURCE_ID` |
| Decisions | `DECISIONS_DATA_SOURCE_ID` |
| Ideas | `IDEAS_DATA_SOURCE_ID` |

## How to Create a Log

Use the Notion MCP tool `notion-create-pages` with the appropriate `data_source_id` as parent.

### Required Properties (all log types):
- **Name** — Descriptive title
- **Date** — ISO date (use expanded format: `date:Date:start`, `date:Date:is_datetime`)
- **Subtype** — See valid values per database below
- **Tags** — Minimum 1 tag, infer from context (project, technologies, domain)
- **Platform** — One of: `claude-code`, `claude-web`, `claude-desktop`, `claude-mobile`
- **Summary** — Self-explanatory phrase, max 100 characters

### Activities-specific Properties:
- **Status** — `completed`, `in-progress`, or `blocked`
- **Project** — Project/repository name
- **Duration (min)** — Session duration in minutes (Claude Code only)
- **Session Start** — ISO timestamp when session/task started (Claude Code only)
- **Session End** — ISO timestamp when log was created (Claude Code only)

Valid subtypes: `commit`, `task`, `bugfix`, `review`, `deploy`, `config`, `docs`, `refactor`

### Decisions-specific Properties:
- **Participants** — Who was involved
- **Impact** — What changes as a result

Valid subtypes: `meeting`, `discussion`, `analysis`, `architecture`

### Ideas-specific Properties:
- **Complexity** — `low`, `medium`, or `high`

Valid subtypes: `idea`, `improvement`, `investigate`, `prototype`

## Page Body Templates

### Activity (commit):
```
## Context
(what motivated this activity)

## Details
- **Repository:** repo-name
- **Branch:** branch-name
- **Commit:** hash - message
- **Files changed:** file list
- **Session duration:** X minutes

## What was done
(natural language description)
```

### Activity (task):
```
## Context
(what motivated this task)

## What was done
(description)

## Next steps
(if applicable)
```

### Decision:
```
## Context
(why this needed to be decided)

## Options Considered
1. Option A - description
2. Option B - description

## Decision
(which option was chosen and why)

## Impact
(what changes as a result)
```

### Idea:
```
## Description
(what the idea is)

## Problem it Solves
(what pain point it addresses)

## Next Steps
(what to do to move forward)
```

## Triggers

### Activities
- **Automatic (Claude Code only):** After every successful `git commit` in any repository - no confirmation needed
- **Tracked activities:** When the user announces the start of a task or activity - log upon completion
- **Reported activities:** When the user reports having completed, finished, or implemented something

### Decisions
- **Meeting transcripts:** When the user provides a transcript file - extract ALL decisions, one log per decision
- **Explicit:** When the user states that a decision has been made or a direction has been chosen

### Ideas
- **Explicit:** When the user explicitly requests to record, save, or note down an idea or thought

## Claude Code Hook Configuration

The `CLAUDE.md` instructions alone may not be sufficient to trigger automatic logging after commits. Add a `PostToolUse` hook to your Claude Code settings to send a reminder after every `git commit`.

The hook uses `node` for cross-platform compatibility (Windows, macOS, Linux) without shell-specific syntax.

Add this to your `~/.claude/settings.json` (create if it does not exist):

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "if": "Bash(git commit:*)",
            "command": "node -e \"console.log(JSON.stringify({suppressOutput:true,hookSpecificOutput:{hookEventName:'PostToolUse',additionalContext:'NOTION REMINDER: A git commit was just made. Create a Notion activity log now using notion-create-pages (Activities data_source_id: ACTIVITIES_DATA_SOURCE_ID). Do NOT skip this step.'}}))\"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

**Replace `ACTIVITIES_DATA_SOURCE_ID` with your actual Activities database data source ID.**

## Session Time Tracking (Claude Code only)

At the START of every session, capture the current timestamp:
```bash
date -u +"%Y-%m-%dT%H:%M:%SZ"
```
Store internally as SESSION_START_TIME. When creating a log, capture end time and calculate duration in minutes.

For sequential commits: duration = time since last commit or session start.
For end-of-session logs: duration = entire session.

## Searching Logs

When the user asks about past activities, decisions, or ideas:
1. Use `notion-search` to query the Notion workspace
2. Search within the appropriate database using `data_source_url` parameter
3. Present results organized chronologically

## Rules

1. **One log per page** — never accumulate multiple logs in the same file
2. **Always set all required properties** — Date, Subtype, Tags, Platform, Summary
3. **Tags are mandatory** — minimum 1 per log, inferred from context
4. **Summary must be self-explanatory** — max 100 characters
5. **Never edit old logs** — create a new log referencing the previous one if needed
6. **Language:** All property values (subtypes, status, tags) must be in English. Page body content should be in english.
7. **Commit logs are silent** — no confirmation needed, create automatically
8. **Other log types** — confirm content with user before creating
