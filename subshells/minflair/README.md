Based on Minflair by t4lentles5 (https://github.com/t4lentles5/minflair).

# Minflair

Minflair's Quickshell desktop, ported to Ryoku by the Ryoku Team from upstream
commit `a0ac6e7990e40d3624ab02426b2032b0ec1235d9` (v2.6.0). It keeps
Minflair's layout, shapes and motion; colours come from Ryoku's palette in both
light and dark, and every compositor, wallpaper and system call goes through
Ryoku, so it runs on niri, Hyprland and Umbriel alike.

## What you get

| Part | Kind | Id |
|---|---|---|
| Convex, Island, Edge and Gaming bars, with the dashboard, music, calendar, notification center, screen capture, tray menus and settings window | bar | `minflair` |
| App launcher with calculator, web-search prefixes and quick commands | launcher | `minflair-launcher` |
| Clipboard history with image previews | clipboard | `minflair-clipboard` |
| Wallpaper carousel (applies through Ryogami) | wallpaperPicker | `minflair-wallpaperselector` |
| Lock, suspend, log out, reboot, shut down | powerMenu | `minflair-powermenu` |
| Keybind sheet listing Ryoku's shortcuts | cheatsheet | `minflair-keybindscheatsheet` |
| Control center: quick tiles, sliders, performance card | sidebar | `minflair-controlcenter` |
| Lock screen (inside Ryoku's lock process) | lockscreen | `minflair-lockscreen` |
| Notification banner | notification | `minflair-notifications` |
| Volume, microphone and brightness pill | osd | `minflair-osd` |
| Recording pill | recording | `minflair-recording` |
| Package window, on editions with the AUR: "Package Manager" in the launcher or "Update" in the dashboard | full subshell or bar; the launcher alone opens Ryoku Settings instead | |
| Pomodoro window | full-subshell extras | |
| Default and Default Light palettes | colorscheme | `minflair-default`, `minflair-default-light` |
| Bar, effects, integrations and lock options | settings | `minflair-settings` |
| The complete desktop | preset | `minflair-default` |
| The Default theme, dark or light, desktop-wide | preset | `minflair-dark`, `minflair-light` |

Minflair's one built-in theme (`themes` in `Core/Theme.qml`) has a dark and a
light variant. `minflair-dark` and `minflair-light` select the complete desktop
and wear that variant's scheme in its mode, with window borders in the accent
(focused) and the theme's border tone (unfocused), as Minflair's Hyprland
theme writer sets them. Both are derived from `Core/Theme.qml` on every run.
The theme sets no font or wallpaper.

While the Minflair bar is on screen, the launcher, clipboard, wallpaper
carousel, power menu and control center unfold inside the bar, exactly as
upstream draws them; with another bar each opens as upstream's own floating
window. The bar draws its own notifications, OSD and recording pill in its
notch, so it owns those surfaces while it is active.

The package window installs, removes and updates in a terminal, through Ryoku's
own helpers. Installing an app brings the system up to date first
(`ryoku-pkg-add` does that), so even a small app can take a while.

## Folder map

```text
qml/
├── bar/Main.qml          bar entry (upstream shell.qml's surfaces)
├── extras/Main.qml       package and Pomodoro windows for the full subshell
├── components/<kind>/<id>/Main.qml   one Ryoku contribution each
├── Core/                 upstream Core: Theme, Constants, Services, Windows, Components, Utils
├── Modules/              upstream Modules (Bar, Launcher, Clipboard, ...)
└── assets/               upstream Tabler icons; hyprland.svg holds the Ryoku logo
data/
├── presets/minflair-default.json
├── settings/minflair-settings.json
├── keybindings.json, KEYBINDINGS.md
└── upstream/             integration, lock, divergence and derived contributions
```

`qml/Core` and `qml/Modules` are upstream's files with `import qs.X` rewritten
to relative imports. The Ryoku seams are whole-file adapters (Theme, the Core
services and four control-center tiles) and small patches; both are listed in
`data/upstream/integration.json`.

## Where things come from in Ryoku

- **Colours**: Settings > Appearance > Style. Minflair's own palettes are in
  the colour-scheme library as Default and Default Light.
- **Workspaces, fullscreen, keyboard layout**: the `Wm` facade.
- **Audio, media, notifications, clipboard, battery, power profile, network,
  Bluetooth, brightness, night light, keep-awake, game mode, updates,
  recording, spectrum**: Ryoku's shell services and daemon topics.
- **Wallpaper**: Ryogami (`ryogami wallpaper set`); shuffle and transitions are
  Ryogami's settings.
- **Compositor look, mouse, keyboard layouts, displays, fonts, cursor**: Hub.
  The matching rows in Minflair's settings window open the Hub page.
- **Lock screen**: Ryoku's lock process; the design authenticates only through
  the `lock` object it is given. It needs the shell's services on the lock
  import path, which Ryoku provides while a store lock is selected.

## Settings

Hub's Subshell settings page and Minflair's own settings window both edit
`~/.config/ryoku/subshells/minflair/settings.json`. The GitHub token is kept
apart in `github-token` beside it, readable only by you. Open the window with
`qs -c shell ipc call minflair open minflair_settings` or from Hub.

On first run, when that file does not exist yet, Minflair copies its values
from upstream's `~/.cache/quickshell/settings_prefs.json`; the old file is
never modified. Pomodoro state moves the same way to
`~/.local/state/ryoku/minflair-pomodoro.json`.

## Shortcuts

Ryoku keeps Super+Space, Super+V, Super+W, Super+Escape, Super+K, Super+Tab,
Super+L and Super+, and reaches the selected Minflair part through them.
Minflair's other widgets are commands on the `minflair` IPC target
(`toggle`, `open`, `close` with a widget id such as `dashboard`, `music`,
`calendar`, `systemUsage`, `notificationsCenter`, `screenshot`, `pomodoro`);
bind them in Settings > Windows > Keyboard shortcuts. See
`data/KEYBINDINGS.md`.

## Not included

Upstream's installer and CLI, its dotfiles for other apps, its theme pipeline
and system scripts. See `NOTICE`. Also left out,
because Ryoku already does it:

- wallpaper drawing, transitions and shuffle (Ryogami);
- opacity and blur, compositor settings, keyboard layouts and fonts (Hub);
- weather city and units (Hub > Time & language);
- the welcome tour and update notices of upstream's installer;
- the login screen picture, and the optional Aeri music player.

Known limits: kernel, package count and host model show "Not available" on the
System Info page, because no Ryoku service reports them; the Wi-Fi list shows no
IP address or link speed; the wallpaper picker has no palette preview; the
charge-limit tile opens Hub > Power instead of toggling; game mode's
auto-detection of a gamemode daemon is off.

## Updates from upstream

The store's upstream bot follows `t4lentles5/minflair` `main` file by file
through `data/upstream/integration.json` and opens a draft PR; adapters are
never overwritten. Images in `screenshots/` are upstream's own captures until
native Ryoku captures replace them; `preview.webp` is a Ryoku lab capture of this
port with its default preset.
