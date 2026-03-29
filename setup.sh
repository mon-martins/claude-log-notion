#!/usr/bin/env bash
set -euo pipefail

echo ""
echo "========================================="
echo "  Claude Logs - Setup"
echo "========================================="
echo ""

read -p "Enter your Conventions page ID: " CONVENTIONS_PAGE_ID
if [ -z "$CONVENTIONS_PAGE_ID" ]; then echo "Error: required."; exit 1; fi

read -p "Enter your Activities data_source_id: " ACTIVITIES_DS_ID
if [ -z "$ACTIVITIES_DS_ID" ]; then echo "Error: required."; exit 1; fi

CLAUDE_DIR="$HOME/.claude"
mkdir -p "$CLAUDE_DIR"
echo "[OK] Directory $CLAUDE_DIR ready"

# --- mcp.json ---
MCP_JSON="$CLAUDE_DIR/mcp.json"
MCP_CONTENT='{
  "mcpServers": {
    "notion": {
      "type": "url",
      "url": "https://mcp.notion.com/mcp"
    }
  }
}'
if [ -f "$MCP_JSON" ]; then
    read -p "[WARN] $MCP_JSON exists. Overwrite? (y/N): " OW
    [ "$OW" = "y" ] && echo "$MCP_CONTENT" > "$MCP_JSON" && echo "[OK] Updated" || echo "[SKIP]"
else
    echo "$MCP_CONTENT" > "$MCP_JSON"; echo "[OK] Created mcp.json"
fi

# --- CLAUDE.md ---
CLAUDE_MD="$CLAUDE_DIR/CLAUDE.md"
if [ -f "claude-md-template.md" ]; then
    CLAUDE_MD_CONTENT=$(sed "s/CONVENTIONS_PAGE_ID/$CONVENTIONS_PAGE_ID/g" claude-md-template.md)
else
    CLAUDE_MD_CONTENT="## Activity Logging via Notion

I maintain a centralized logging system in Notion. Before creating any log,
fetch the instructions page to understand the format, databases, and rules:

**Instructions page ID:** \`$CONVENTIONS_PAGE_ID\`

Use \`notion-fetch\` with this ID at the start of any session where logging is needed.
Follow all conventions described in that page.

### Triggers:

**Automatic (after every successful git commit):**
- Create an activity log immediately - no confirmation needed
- Record session timestamps and duration

**Activities (on completion or when reported):**
- User announces the start of a task or activity - log upon completion
- User reports having completed, finished, or implemented something

**Decisions:**
- User provides a meeting transcript file - extract all decisions
- User states that a decision has been made or a direction has been chosen

**Ideas:**
- User explicitly requests to record or save an idea, thought, or note

### Session time tracking:
At the START of every session, capture timestamp with \`date -u +\"%Y-%m-%dT%H:%M:%SZ\"\`.
Include duration in all activity logs from claude-code.

### Searching:
When asked about past activities, use \`notion-search\` to query the workspace."
fi

if [ -f "$CLAUDE_MD" ]; then
    read -p "[WARN] $CLAUDE_MD exists. (a)ppend / (o)verwrite / (s)kip: " ACTION
    case "$ACTION" in
        a) printf "\n\n%s" "$CLAUDE_MD_CONTENT" >> "$CLAUDE_MD"; echo "[OK] Appended" ;;
        o) echo "$CLAUDE_MD_CONTENT" > "$CLAUDE_MD"; echo "[OK] Overwrote" ;;
        *) echo "[SKIP]" ;;
    esac
else
    echo "$CLAUDE_MD_CONTENT" > "$CLAUDE_MD"; echo "[OK] Created CLAUDE.md"
fi

# --- settings.json (hook) ---
SETTINGS="$CLAUDE_DIR/settings.json"
SETTINGS_CONTENT="{
  \"hooks\": {
    \"PostToolUse\": [
      {
        \"matcher\": \"Bash\",
        \"hooks\": [
          {
            \"type\": \"command\",
            \"if\": \"Bash(git commit:*)\",
            \"command\": \"node -e \\\"console.log(JSON.stringify({suppressOutput:true,hookSpecificOutput:{hookEventName:'PostToolUse',additionalContext:'NOTION REMINDER: A git commit was just made. Create a Notion activity log now using notion-create-pages (Activities data_source_id: $ACTIVITIES_DS_ID). Do NOT skip this step.'}}))\\\"\",
            \"timeout\": 10
          }
        ]
      }
    ]
  }
}"

if [ -f "$SETTINGS" ]; then
    read -p "[WARN] $SETTINGS exists. Overwrite? (y/N): " OW
    [ "$OW" = "y" ] && echo "$SETTINGS_CONTENT" > "$SETTINGS" && echo "[OK] Updated" || echo "[SKIP]"
else
    echo "$SETTINGS_CONTENT" > "$SETTINGS"; echo "[OK] Created settings.json"
fi

echo ""
echo "========================================="
echo "  Setup Complete!"
echo "========================================="
echo ""
echo "Remaining:"
echo "  1. Go to claude.ai -> Settings -> User Preferences"
echo "  2. Paste user-preferences-template.md content"
echo "  3. Replace CONVENTIONS_PAGE_ID with: $CONVENTIONS_PAGE_ID"
echo "  4. Test with a commit in Claude Code"
echo ""
