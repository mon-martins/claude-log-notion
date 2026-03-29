<#
.SYNOPSIS
    Claude Logs - Setup Script for Windows
.DESCRIPTION
    Configures Claude Code to use Notion as a logging backend.
    Creates ~/.claude/mcp.json and ~/.claude/CLAUDE.md with user-provided IDs.
.USAGE
    powershell -ExecutionPolicy Bypass -File setup.ps1
#>

$ErrorActionPreference = "Stop"

Write-Host "`n=========================================" -ForegroundColor Cyan
Write-Host "  Claude Logs - Setup" -ForegroundColor Cyan
Write-Host "=========================================`n" -ForegroundColor Cyan

$conventionsPageId = Read-Host "Enter your Conventions page ID"
if ([string]::IsNullOrWhiteSpace($conventionsPageId)) {
    Write-Host "Error: Conventions page ID is required." -ForegroundColor Red; exit 1
}

$activitiesDataSourceId = Read-Host "Enter your Activities data_source_id"
if ([string]::IsNullOrWhiteSpace($activitiesDataSourceId)) {
    Write-Host "Error: Activities data_source_id is required." -ForegroundColor Red; exit 1
}

$claudeDir = Join-Path $env:USERPROFILE ".claude"
if (-not (Test-Path $claudeDir)) {
    New-Item -ItemType Directory -Path $claudeDir -Force | Out-Null
}
Write-Host "[OK] Directory $claudeDir ready" -ForegroundColor Green

# --- mcp.json ---
$mcpJsonPath = Join-Path $claudeDir "mcp.json"
$mcpJsonContent = @'
{
  "mcpServers": {
    "notion": {
      "type": "url",
      "url": "https://mcp.notion.com/mcp"
    }
  }
}
'@

if (Test-Path $mcpJsonPath) {
    $overwrite = Read-Host "[WARN] $mcpJsonPath exists. Overwrite? (y/N)"
    if ($overwrite -eq "y") { Set-Content -Path $mcpJsonPath -Value $mcpJsonContent -Encoding UTF8; Write-Host "[OK] Updated mcp.json" -ForegroundColor Green }
    else { Write-Host "[SKIP] Keeping existing mcp.json" -ForegroundColor Yellow }
} else {
    Set-Content -Path $mcpJsonPath -Value $mcpJsonContent -Encoding UTF8; Write-Host "[OK] Created mcp.json" -ForegroundColor Green
}

# --- CLAUDE.md ---
$claudeMdPath = Join-Path $claudeDir "CLAUDE.md"
$claudeMdContent = (Get-Content -Raw "claude-md-template.md" -ErrorAction SilentlyContinue)
if (-not $claudeMdContent) {
    $claudeMdContent = @"
## Activity Logging via Notion

I maintain a centralized logging system in Notion. Before creating any log,
fetch the instructions page to understand the format, databases, and rules:

**Instructions page ID:** ``$conventionsPageId``

Use ``notion-fetch`` with this ID at the start of any session where logging is needed.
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
At the START of every session, capture timestamp with ``date -u +"%Y-%m-%dT%H:%M:%SZ"``.
Include duration in all activity logs from claude-code.

### Searching:
When asked about past activities, use ``notion-search`` to query the workspace.
"@
} else {
    $claudeMdContent = $claudeMdContent -replace 'CONVENTIONS_PAGE_ID', $conventionsPageId
}

if (Test-Path $claudeMdPath) {
    $action = Read-Host "[WARN] $claudeMdPath exists. (a)ppend / (o)verwrite / (s)kip"
    switch ($action) {
        "a" { Add-Content -Path $claudeMdPath -Value "`n`n$claudeMdContent" -Encoding UTF8; Write-Host "[OK] Appended" -ForegroundColor Green }
        "o" { Set-Content -Path $claudeMdPath -Value $claudeMdContent -Encoding UTF8; Write-Host "[OK] Overwrote" -ForegroundColor Green }
        default { Write-Host "[SKIP] Keeping existing CLAUDE.md" -ForegroundColor Yellow }
    }
} else {
    Set-Content -Path $claudeMdPath -Value $claudeMdContent -Encoding UTF8; Write-Host "[OK] Created CLAUDE.md" -ForegroundColor Green
}

# --- settings.json (hook) ---
$settingsPath = Join-Path $claudeDir "settings.json"
$settingsContent = @"
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "if": "Bash(git commit:*)",
            "command": "node -e \`"console.log(JSON.stringify({suppressOutput:true,hookSpecificOutput:{hookEventName:'PostToolUse',additionalContext:'NOTION REMINDER: A git commit was just made. Create a Notion activity log now using notion-create-pages (Activities data_source_id: $activitiesDataSourceId). Do NOT skip this step.'}}))\`"",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
"@

if (Test-Path $settingsPath) {
    $overwrite = Read-Host "[WARN] $settingsPath exists. Overwrite? (y/N)"
    if ($overwrite -eq "y") { Set-Content -Path $settingsPath -Value $settingsContent -Encoding UTF8; Write-Host "[OK] Updated settings.json" -ForegroundColor Green }
    else { Write-Host "[SKIP] Keeping existing settings.json" -ForegroundColor Yellow }
} else {
    Set-Content -Path $settingsPath -Value $settingsContent -Encoding UTF8; Write-Host "[OK] Created settings.json" -ForegroundColor Green
}

# --- Summary ---
Write-Host "`n=========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Cyan
Write-Host "=========================================`n" -ForegroundColor Cyan
Write-Host "Files:" -ForegroundColor White
Write-Host "  - $mcpJsonPath" -ForegroundColor Gray
Write-Host "  - $claudeMdPath" -ForegroundColor Gray
Write-Host "  - $settingsPath" -ForegroundColor Gray
Write-Host "`nRemaining:" -ForegroundColor Yellow
Write-Host "  1. Go to claude.ai -> Settings -> User Preferences" -ForegroundColor White
Write-Host "  2. Paste user-preferences-template.md content" -ForegroundColor White
Write-Host "  3. Replace CONVENTIONS_PAGE_ID with: $conventionsPageId" -ForegroundColor White
Write-Host "  4. Test with a commit in Claude Code`n" -ForegroundColor White
