# UserPromptSubmit hook: clipshot fast-path.
# If the prompt mentions a screenshot trigger and the clipboard holds an image,
# save it to ~/.claude/clipshots and inject the path into model context.
# Silent (exit 0, no output) in every other case.
$ErrorActionPreference = 'SilentlyContinue'
try {
  $stdin = [Console]::OpenStandardInput()
  $ms = New-Object System.IO.MemoryStream
  $stdin.CopyTo($ms)
  $raw = [System.Text.Encoding]::UTF8.GetString($ms.ToArray())
  $raw = $raw -replace '^[﻿\s]+', ''   # defensive: strip BOM/whitespace some pipes prepend
  $j = $raw | ConvertFrom-Json
  $prompt = [string]$j.prompt
} catch { exit 0 }
if (-not $prompt -or $prompt -notmatch '(?i)(скрін|скрин|clipshot|screenshot)') { exit 0 }
Add-Type -AssemblyName System.Windows.Forms | Out-Null
Add-Type -AssemblyName System.Drawing | Out-Null
$img = Get-Clipboard -Format Image
if (-not $img) { exit 0 }
$dir = Join-Path $env:USERPROFILE '.claude\clipshots'
New-Item -ItemType Directory -Force $dir | Out-Null
$p = Join-Path $dir ('clip_{0:yyyyMMdd_HHmmss_fff}.png' -f (Get-Date))
$img.Save($p, [System.Drawing.Imaging.ImageFormat]::Png)
[Console]::Out.WriteLine("[clipshot] Clipboard image saved: $p - Read this file now and use it as visual context.")
