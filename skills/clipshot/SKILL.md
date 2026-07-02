---
name: clipshot
description: Grab a screenshot/image from the Windows clipboard into a file and show it in the conversation — a workaround for terminals (Warp and others) that do not forward image clipboard data to CLI apps, so Ctrl+V with an image does nothing in Claude Code. Use when the user pressed Win+Shift+S and says "clipshot", "screenshot", «скрін», «глянь скріншот», or complains that pasting an image does not work.
---

# Clipshot — clipboard screenshot into the conversation

Most Windows terminals (Warp included) pass only text to the CLI app, so an
image sitting in the clipboard never reaches Claude Code. This skill pulls the
image straight from the clipboard via PowerShell instead.

## Steps

1. Run with the shell (PowerShell) tool:

```powershell
Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing
$img = Get-Clipboard -Format Image -ErrorAction SilentlyContinue
if ($img) {
  $dir = "$env:USERPROFILE\.claude\clipshots"
  New-Item -ItemType Directory -Force $dir | Out-Null
  $p = Join-Path $dir ("clip_{0:yyyyMMdd_HHmmss}.png" -f (Get-Date))
  $img.Save($p, [System.Drawing.Imaging.ImageFormat]::Png)
  $p
} else { "NO_IMAGE" }
```

2. If the output is `NO_IMAGE` — the clipboard holds no image: ask the user to
   press Win+Shift+S (or copy an image) and say when ready; then repeat step 1.
3. If the output is a path: **Read** that file right away (the image lands in
   context) and address whatever the user actually asked about it (UI feedback,
   a bug, etc.). If the user pastes several screenshots in a row — repeat the cycle.
4. Files accumulate in `~/.claude/clipshots/` — old ones may be cleaned up
   without asking (it is a cache).

## Notes
- `Get-Clipboard -Format Image` works in Windows PowerShell 5.1 and later.
- Win+Shift+S puts the screenshot on the clipboard immediately — no "Save as" needed.
- An optional UserPromptSubmit hook (see the repo README) makes this instant:
  it grabs the clipboard before the model even starts thinking.
