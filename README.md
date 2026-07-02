# warp-claude-clipshot

Paste screenshots into **Claude Code** on **Windows** — even when your terminal
(looking at you, **Warp**) refuses to forward image clipboard data to CLI apps.

**The problem.** You press Win+Shift+S, the screenshot is on the clipboard,
you hit Ctrl+V in Claude Code... and nothing happens. Two documented limitations
stack up here: Claude Code does not support native-Windows image paste yet
([anthropics/claude-code#26679](https://github.com/anthropics/claude-code/issues/26679)),
and Warp does not proxy image clipboard into TUI apps at all
([warpdotdev/warp#6648](https://github.com/warpdotdev/warp/issues/6648)).

**The workaround.** Skip the terminal entirely: a tiny PowerShell script pulls
the image straight from the Windows clipboard into a PNG file, and Claude reads
the file. Two tiers:

| Tier | What you type | Speed |
|------|---------------|-------|
| **Skill** (`/clipshot`) | `Win+Shift+S` → `/clipshot` | a few seconds (skill → shell → read) |
| **Hook** (optional) | `Win+Shift+S` → any prompt containing a trigger word | instant — the image is saved *before* the model starts thinking; Claude just reads it |

Trigger words for the hook: `screenshot`, `clipshot`, `скрін`, `скрин`
(substring match, e.g. «скріншот» works). The hook stays silent on every other
prompt, and does nothing when the clipboard holds no image. Per-prompt overhead:
~0.4 s (a `powershell -NoProfile` spawn).

## Install

```powershell
git clone https://github.com/Moonkeemoo/warp-claude-clipshot.git
cd warp-claude-clipshot
.\install.ps1
```

The installer copies the skill to `~/.claude/skills/clipshot/` and the hook
script to `~/.claude/hooks/` — it **never edits your `settings.json`**.
To enable the instant tier, add this under `"hooks"` in `~/.claude/settings.json`
(or simply ask Claude Code to add it):

```json
"UserPromptSubmit": [
  {
    "hooks": [
      {
        "type": "command",
        "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"C:/Users/YOU/.claude/hooks/clipshot-hook.ps1\"",
        "timeout": 10
      }
    ]
  }
]
```

Restart Claude Code (or open `/hooks`) and you're set.

## Usage

1. `Win+Shift+S` — snip anything; it lands on the clipboard.
2. Type your prompt with a trigger word: *«скрін — цей відступ зламаний»* /
   *"screenshot — why is this button misaligned?"*
3. Claude sees the image. That's it. Saved PNGs live in `~/.claude/clipshots/`
   (it's a cache — safe to clean).

No hook installed? `Win+Shift+S` → `/clipshot` does the same, a bit slower.

## Requirements & scope

- Windows 10/11, Windows PowerShell 5.1+ (preinstalled). No dependencies.
- Any terminal — Warp, Windows Terminal, Alacritty, whatever. The clipboard is
  read directly, the terminal is not involved.
- Windows-only by design: on macOS `Ctrl+V` image paste already works in
  Claude Code, and WSL2 has `Alt+V`.

## Uninstall

Delete `~/.claude/skills/clipshot/`, `~/.claude/hooks/clipshot-hook.ps1`,
the `UserPromptSubmit` entry in `settings.json`, and (optionally)
`~/.claude/clipshots/`.

---

## Українською

**Проблема:** Win+Shift+S кладе скріншот у буфер, але Ctrl+V у Claude Code
мовчить — Warp (і більшість терміналів) не передають картинку з буфера в
CLI-застосунок, а нативна вставка зображень на Windows у Claude Code ще не
підтримується.

**Обхід:** PowerShell-скрипт забирає картинку з буфера напряму у файл, Claude
його читає. Два рівні: скіл `/clipshot` (повільніше) і хук (миттєво — пишеш
«скрін» у повідомленні, і картинка вже в контексті). Тригери: `скрін`,
`скрин`, `clipshot`, `screenshot`.

**Встановлення:** `git clone` → `.\install.ps1` → (опційно) додай хук у
`~/.claude/settings.json` за сніпетом вище — або просто попроси свого Claude
Code це зробити. Перезапусти Claude Code.

**Використання:** Win+Shift+S → «скрін: <твій коментар>» → готово.

---

Built with [Claude Code](https://claude.com/claude-code). MIT.
