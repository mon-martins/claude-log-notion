## Activity Logging via Notion

I maintain a centralized logging system in Notion. Before creating any log,
fetch the instructions page to understand the format, databases, and rules:

**Instructions page ID:** `CONVENTIONS_PAGE_ID`

Use `notion-fetch` with this ID at the start of any session where logging is needed.
Follow all conventions described in that page.

### Triggers:

**Automatic (after every successful git commit):**
- Create an activity log immediately — no confirmation needed
- Record session timestamps and duration

**Activities (on completion or when reported):**
- User announces the start of a task or activity — log upon completion
- User reports having completed, finished, or implemented something

**Decisions:**
- User provides a meeting transcript file — extract all decisions
- User states that a decision has been made or a direction has been chosen

**Ideas:**
- User explicitly requests to record or save an idea, thought, or note

### Session time tracking:
At the START of every session, capture timestamp with `date -u +"%Y-%m-%dT%H:%M:%SZ"`.
Include duration in all activity logs from claude-code.

### Searching:
When asked about past activities, decisions, or ideas, use `notion-search` to query the workspace.

### Notion MCP config (~/.claude/mcp.json):
```json
{
  "mcpServers": {
    "notion": {
      "type": "url",
      "url": "https://mcp.notion.com/mcp"
    }
  }
}
```
