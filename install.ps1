# warp-claude-clipshot installer (files only; the optional hook is a manual
# one-liner in settings.json -- see README). ASCII-only on purpose: no
# encoding surprises in Windows PowerShell 5.1.
$ErrorActionPreference = 'Stop'

$claudeDir = Join-Path $env:USERPROFILE '.claude'

# 1. Skill -> ~/.claude/skills/clipshot/
$skillDst = Join-Path $claudeDir 'skills\clipshot'
New-Item -ItemType Directory -Force $skillDst | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'skills\clipshot\SKILL.md') $skillDst -Force
Write-Host "[ok] skill installed -> $skillDst"

# 2. Hook script -> ~/.claude/hooks/ (inactive until registered in settings.json)
$hookDir = Join-Path $claudeDir 'hooks'
New-Item -ItemType Directory -Force $hookDir | Out-Null
Copy-Item (Join-Path $PSScriptRoot 'hooks\clipshot-hook.ps1') $hookDir -Force
Write-Host "[ok] hook script copied -> $hookDir\clipshot-hook.ps1"

# 3. Settings: never auto-edit user settings.json (PS 5.1 ConvertTo-Json can
#    corrupt single-element arrays). Print the snippet instead.
$settingsPath = Join-Path $claudeDir 'settings.json'
$already = (Test-Path $settingsPath) -and ((Get-Content -Raw $settingsPath) -like '*clipshot-hook.ps1*')
if ($already) {
  Write-Host '[ok] hook already registered in settings.json'
} else {
  Write-Host ''
  Write-Host 'OPTIONAL fast path: register the hook in' $settingsPath
  Write-Host 'Add this entry under "hooks" (or ask Claude Code to do it for you):'
  Write-Host ''
  Write-Host '  "UserPromptSubmit": [ { "hooks": [ {'
  Write-Host '    "type": "command",'
  Write-Host ('    "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"' + ($hookDir -replace '\\','/') + '/clipshot-hook.ps1\"",')
  Write-Host '    "timeout": 10'
  Write-Host '  } ] } ]'
  Write-Host ''
}
Write-Host 'Done. Restart Claude Code (or open /hooks) to pick everything up.'
Write-Host 'Usage: Win+Shift+S, then type /clipshot - or, with the hook, just'
Write-Host 'mention "screenshot" in your prompt.'
