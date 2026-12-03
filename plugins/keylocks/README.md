# Keyboard locks

> **Bar style:** a plugin glyph is only rendered by bar styles that host
> plugins (`qsbar`, `nomarchy`). The `iris`/frame style does not mount plugin
> glyphs, so this widget will not appear there. On `iris`, use Ryoku's built-in
> `keyboardIndicators.popup.num` option for a transient Num Lock badge instead.

Caps Lock, Num Lock and Scroll Lock on the QS Bar.

Each lock is a small chip. By default a chip appears only while the lock is on,
so the resting bar stays clean; turn *Only show locks that are on* off to keep
all three visible and dimmed when inactive. Clicking the glyph opens a panel with
the three states and where they come from.

## What it runs

- `bin/locks` — one `sh` script with a shebang and the exec bit. It uses only
  shell builtins (`for`, `[`, `read`, `printf`); it starts no external program.
  The service runs it once every `poll` milliseconds (default 1000 ms).

## What it reads

- `/sys/class/leds/*::capslock/brightness`
- `/sys/class/leds/*::numlock/brightness`
- `/sys/class/leds/*::scrolllock/brightness`

These are the kernel's keyboard LEDs, which the compositor drives as you toggle
the locks. A missing LED reads as off.

## What it writes

Nothing. It creates no files, keeps no history, and writes no state. Its settings
live in the shell's own store, written by the bar through
`pluginApi.saveSetting` only.

## Capabilities

- No network access.
- No privileged escalation (no `sudo`, no `pkexec`).
- No external commands beyond its own `bin/locks`.

## Settings

| Key | Type | Default | What it does |
| --- | --- | --- | --- |
| `hideInactive` | toggle | on | Show only the locks that are currently on |
| `showScroll` | toggle | on | Include Scroll Lock (rarely present on modern keyboards) |
| `poll` | int | 1000 | Milliseconds between reads (200–5000) |

## Install

```bash
ryoku plugin validate ~/Documents/ryoku-plugins/keylocks
ryoku plugin add ~/Documents/ryoku-plugins/keylocks --bar --yes
```

Then find it on the bar and under QS Bar Settings > Community.

`assets/preview-widget.png` is a render of the widget at its default settings, not
a live screenshot; replace it with a real capture of your bar before publishing.

## Remove

```bash
ryoku plugin remove keylocks
```
