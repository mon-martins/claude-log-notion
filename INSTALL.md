# Installation Guide

## Step 1: Set up Notion

### 1.1 Connect Notion to Claude

1. Go to [claude.ai](https://claude.ai) -> Settings -> Connected Apps
2. Find **Notion** and click Connect
3. Authorize Claude to access your Notion workspace

### 1.2 Run the Notion setup

Open a new conversation in Claude (Web or Desktop) and send this message:

```
I need you to set up a logging system in my Notion. Please create:

1. A page called "Claude Logs" at the workspace root
2. Inside it, create 3 databases:

**Activities** database with columns:
- Name (title), Date (date), Subtype (select: commit, task, bugfix, review, deploy, config, docs, refactor), Project (text), Tags (multi_select: auth, frontend, backend, infra, ci-cd, database, api, docs), Platform (select: claude-code, claude-web, claude-desktop, claude-mobile), Summary (text), Status (select: completed, in-progress, blocked), Duration min (number), Session Start (text), Session End (text), Created (created_time)

**Decisions** database with columns:
- Name (title), Date (date), Subtype (select: meeting, discussion, analysis, architecture), Project (text), Tags (multi_select: auth, frontend, backend, infra, ci-cd, database, api, docs, architecture), Platform (select: claude-code, claude-web, claude-desktop, claude-mobile), Summary (text), Participants (text), Impact (text), Created (created_time)

**Ideas** database with columns:
- Name (title), Date (date), Subtype (select: idea, improvement, investigate, prototype), Project (text), Tags (multi_select: auth, frontend, backend, infra, ci-cd, database, api, docs, architecture, automation), Platform (select: claude-code, claude-web, claude-desktop, claude-mobile), Summary (text), Complexity (select: low, medium, high), Created (created_time)

3. A page called "Conventions & Instructions" inside "Claude Logs"

After creating, tell me the page ID of the Conventions page and the data_source_id of each database.
```

### 1.3 Populate the Conventions page

Once you have the IDs, copy the content of `conventions-template.md` from this repo and paste it into the Conventions page, replacing the placeholder IDs with your actual IDs.

---

## Step 2: Configure Claude Code

### 2.1 Create the MCP config

**Windows (PowerShell):**
```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude"
@'
{
  "mcpServers": {
    "notion": {
      "type": "url",
      "url": "https://mcp.notion.com/mcp"
    }
  }
}
'@ | Set-Content "$env:USERPROFILE\.claude\mcp.json" -Encoding UTF8
```

**macOS / Linux:**
```bash
mkdir -p ~/.claude
cat > ~/.claude/mcp.json << 'EOF'
{
  "mcpServers": {
    "notion": {
      "type": "url",
      "url": "https://mcp.notion.com/mcp"
    }
  }
}
EOF
```

### 2.2 Create the global CLAUDE.md

Copy the content of `claude-md-template.md` from this repo into your global CLAUDE.md file. **Replace `CONVENTIONS_PAGE_ID` with your actual Conventions page ID.**

**Windows:** `notepad "$env:USERPROFILE\.claude\CLAUDE.md"`

**macOS / Linux:** `nano ~/.claude/CLAUDE.md`

### 2.3 Create the PostToolUse hook

Copy `settings.json` from this repo to `~/.claude/settings.json`. **Replace `ACTIVITIES_DATA_SOURCE_ID` with your actual Activities database data source ID.**

The hook uses `node` for cross-platform compatibility — no shell-specific syntax needed.

---

## Step 3: Configure Claude Web / Desktop / Mobile

1. Go to [claude.ai](https://claude.ai) -> Settings -> User Preferences
2. Paste the content of `user-preferences-template.md` from this repo
3. **Replace `CONVENTIONS_PAGE_ID` with your actual Conventions page ID**

---

## Step 4: Verify

1. **Claude Code:** Make a test commit. A log should appear in the Activities database.
2. **Claude Web:** Ask Claude to record a test idea. A log should appear in Ideas.
3. **Any platform:** Ask about your recent activities to test search.

---

## Troubleshooting

### Notion MCP not working in Claude Code
- Verify `~/.claude/mcp.json` exists and contains valid JSON
- Restart Claude Code after creating the config
- Make sure Notion is connected in your Claude account settings

### Logs not being created
- Check that the Conventions page ID is correct in your CLAUDE.md and User Preferences
- Verify the database data_source_ids match your actual databases
- Try asking Claude to fetch the Conventions page via notion-fetch to confirm access

### Hook not triggering
- Verify `~/.claude/settings.json` exists and contains valid JSON
- Make sure `node` is available in your PATH
- The hook matches `Bash(git commit:*)` — it only fires on git commit commands

### Tags not accepted
- Tags must match exactly what is configured in the database schema
- If you need new tags, update the database schema in Notion first
