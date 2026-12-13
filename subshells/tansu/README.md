# Tansu

Based on SekaiPop by Blapples (https://github.com/Blapples/SekaiPop).

Tansu is SekaiPop's keycap desktop for Ryoku, offered part by part. Every part
can be chosen on its own in Ryoku Hub and mixed with other designs; the
**Tansu** preset (`tansu-default`) selects all of them together with the phone.

| Part | Kind | Id |
|---|---|---|
| Bar (with the equalizer pad and the media visualizers) | bar | `tansu` |
| Phone app drawer | launcher | `tansu-phone` |
| Dock | dock | `tansu-dock` |
| Lock screen | lockscreen | `tansu-lock` |
| Volume, microphone and brightness plate | osd | `tansu-osd` |
| Notification card | notification | `tansu-notification` |
| Administrator password prompt | polkit | `tansu-polkit` |
| Overview board | overview | `tansu-overview` |
| Shortcut board | cheatsheet | `tansu-cheatsheet` |
| Recording pill | recording | `tansu-recording` |
| Power rail | powerMenu | `tansu-power` |
| Wallpaper phone | wallpaperPicker | `tansu-wallpapers` |
| Desktop widgets | desktopWidgets | `tansu-widgets` |
| Settings | settings | `tansu-settings` |
| Monochrome colour scheme | colorscheme | `tansu-monochrome` |
| Monochrome theme | preset | `tansu-monochrome` |

The complete subshell (Desktop › Subshells › Tansu) adds the phone: quick
controls, notifications and their alerts, media and lyrics, the Apps screen,
the Wallpapers and Tansu's own Settings. While it runs, the bar's keys, the
dock's search key and the wallpaper route open on that phone; without it they
open Ryoku's control menu, the selected launcher and the selected wallpaper
picker.

Ryoku keeps what is Ryoku's: Super+, opens Ryoku Hub; Super+Space, Super+V,
Super+W, Super+Escape, Super+K, Super+Tab and Super+L reach the parts you
selected through Ryoku's routes. Colours, light and dark follow Ryoku's palette
(Settings › Appearance › Style). Wallpapers are applied through Ryogami, the
lock screen signs in through Ryoku's lock process, the password prompt answers
Ryoku's polkit agent, and notifications come from Ryoku's notification server.
The window manager is read through Ryoku's Wm facade, so Tansu runs on
Hyprland, niri and Wayfire.

SekaiPop's themes are its six Project SEKAI unit palettes and Monochrome. The
unit palettes stay out (see NOTICE). Monochrome is the `tansu-monochrome`
preset: the complete Tansu desktop with the Monochrome scheme, and the window
borders in the theme's accent (focused) and muted (unfocused) tones, as
SekaiPop's app theming paints Hyprland's. It keeps your light or dark choice,
as picking a theme does in SekaiPop. No SekaiPop theme sets fonts or a
wallpaper.

## Settings

Tansu's settings live in `~/.config/ryoku/subshells/tansu/settings.json`. Hub
renders the main ones (Desktop parts › Subshell settings); the phone's gear
opens all of them. `bin/migrate-settings` runs once before the first read and
copies, without replacing a newer file or touching the old one:

- Tansu 1's `~/.config/ryoku/barstyle-tansu.json` to Tansu 2's `config.json`;
- Tansu 2's `config.json`, else SekaiPop's `~/.config/sekaipop/settings.json`, to
  `settings.json`;
- SekaiPop's state, presets and pictures from its `sekaipop/` folders under
  `~/.config`, `~/.local/state` and `~/.local/share` to the matching
  `ryoku/subshells/tansu/` folders (plugins excluded).

## Following upstream

`data/upstream/integration.json` maps SekaiPop's files into `qml/` by rule:
`modules/sekai` to `qml/modules/tansu`, `modules/common`, `services`, `assets`,
`shaders` and `scripts` to the same names. The import transforms rewrite `qs.*`
imports to those folders and point `Quickshell.Hyprland` at `qml/compat/wm`.
Files Ryoku must own are listed as adapters with a reason; everything left out
is listed under `excluded` or `identityExclusions` with its reason. The update
bot merges upstream changes file by file and opens a draft pull request.

## Credits

See `NOTICE` for SekaiPop's own credits, what was left out and why (among it the
YouTube Music lyrics source, which needs an embedded API key), and the font licence. GPL-3.0-only; see `LICENSE`. Tansu is listed by the Ryoku Team and is
open to Hyperion testers after a version-matched measurement in the Hyperion lab
on 2026-12-01.
