# prompt-pling

A tiny Windows background tool that **plays a custom sound and flashes the window**
the moment a coding-agent CLI session running in **Git Bash (mintty)** finishes
thinking and starts **waiting for your input**. It is built and tested against
[Claude Code](https://claude.com/claude-code), whose terminal-title signalling it reads.

If you run several agent sessions side by side, you can't watch them all. This
watcher pings you — with a distinctive sound you won't confuse with any other Windows
notification — exactly when one of them needs you, and flashes its taskbar button so
you know *which* one.

![one sound, one flash, per session that starts waiting](https://img.shields.io/badge/platform-Windows-blue) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1%20%7C%207%2B-blue) ![license MIT](https://img.shields.io/badge/license-MIT-green)

## How it works

Claude Code sets the terminal window title's **first character** to signal its state:

| First char of title | Meaning | Action |
|---|---|---|
| `✳` (U+2733, eight-spoked asterisk) | **waiting for your input** | **pling + flash** |
| `⠂ ⠐ ⠠ …` (U+2800–U+28FF braille) | busy / working (animated spinner) | ignore |
| anything else | no agent session in that window | ignore |

`prompt-pling.ps1` polls every 700 ms over all `mintty.exe` windows. When a window
*transitions* from any non-waiting state into the waiting state, it:

1. plays `pling.wav` (an async, non-blocking play), and
2. calls the Win32 `FlashWindowEx` API with `FLASHW_ALL | FLASHW_TIMERNOFG` — the
   caption and taskbar button flash until you bring that window to the foreground.

It only fires on the **transition**, so a window that is already waiting when the
watcher starts does not pling.

## The sound

`pling.wav` is **generated, not recorded** — so it carries no copyright and is
unlike any stock system sound. It encodes the digits **1337** ("leet") as a short,
legato motif using **FM synthesis** (an inharmonic, bell-like timbre) over a
deliberately **non-tempered** scale (each digit `d` maps to `220 · 2^(d/5)` Hz).

Regenerate or tweak it with:

```powershell
pwsh -File make-pling.ps1
```

Edit the `$digits`, `$ratio`, `$idx`, timing and `$loudness` variables in
`make-pling.ps1` to design your own signature sound.

## Requirements

- Windows 10/11
- PowerShell 7 (`pwsh`) **or** Windows PowerShell 5.1 (both work)
- Claude Code running inside Git Bash (mintty) — the standard
  [Git for Windows](https://gitforwindows.org/) terminal

No installation, no dependencies, no admin rights.

## Usage

Clone the repo, then:

**With a console window (see live log):**

```powershell
pwsh -File prompt-pling.ps1
```

**Hidden (no console window):** double-click `start-hidden.vbs`.

Stop it with `Ctrl+C`, or by closing its window, or via Task Manager.

### Autostart at logon

Press `Win+R`, type `shell:startup`, and drop a **shortcut to `start-hidden.vbs`**
into that folder. The watcher will then run quietly in the background every time you
log in.

## Files

| File | Purpose |
|---|---|
| `prompt-pling.ps1` | the watcher (polls mintty titles, plings + flashes) |
| `pling.wav` | the generated 1337 notification sound |
| `make-pling.ps1` | regenerates `pling.wav` (FM synth, fully algorithmic) |
| `start-hidden.vbs` | launches the watcher with no console window |

A `prompt-pling.log` is written next to the script (git-ignored) recording every
start and every pling — handy for confirming it's alive.

## Notes & limitations

- **Windows + mintty only.** The state signal comes from the mintty window title and
  detection uses the Win32 window API. It does not cover Windows Terminal, ConHost,
  WSL terminals, or other platforms.
- The watcher is **console-independent**: it never touches `[Console]`, logs to a file,
  and wraps its loop in error handling, so it survives running with no console window.
- Polling every 700 ms is intentionally cheap; raise/lower it in the script if you like.

## License

[MIT](LICENSE) © Daniel Schwarz
