# Shima

iNiR, its iRiS family and the Material, Waffle, NiHiL and ANSi families are made by snowarch and the iNiR contributors. Shima is their shell, changed only so it runs on top of Ryoku.

Based on iNiR by snowarch (https://github.com/snowarch/inir), with the family plugins from [inir-hub](https://github.com/snowarch/inir-hub). This is a modified version. Five families in one subshell:

- **Material**: a bar on any edge, sidebars, overview and dashboard.
- **iRiS** (first choice): an Island that becomes what you open, plus a dock.
- **Waffle**: a taskbar, Start menu and side panels.
- **NiHiL**: a glass bar and one dashboard.
- **ANSi**: the desktop as a terminal.

## Use it

Choose Shima as your desktop, or take a single iRiS part (bar, dock, Spotlight, Orbit and others) from the Store.

With the whole desktop, switch looks on the first page of Shima's settings, or run `ryoku-shell ipc call panelFamily cycle` (`panelFamily set ii|iris|waffle|nihil|ansi` for one).

Open a surface with `ryoku-shell ipc call <name>`:

| Look | Names |
|---|---|
| Any | `settings toggle`, `search toggle`, `overview toggle`, `clipboard toggle`, `session toggle`, `cheatsheet toggle`, `wallpaperSelector toggle`, `mediaControls toggle`, `overlay toggle`, `osk toggle`, `background toggleEditMode` |
| Material | `bar toggle`, `sidebarLeft toggle`, `sidebarRight toggle`, `controlPanel toggle`, `dashboard toggle` |
| iRiS | `iris toggle`, `orbit toggle` |
| Waffle | `wbar toggle`, `wactionCenter toggle`, `wnotificationCenter toggle`, `wwidgets toggle`, `taskview toggle` |
| NiHiL | `nihil toggle dashboard` |
| ANSi | `ansi toggle board` |

Every shortcut and name is listed in [KEYBINDINGS](data/KEYBINDINGS.md).

## What Ryoku keeps

Wallpaper (Ryogami), the lock process, the session, updates, packages and the system shortcuts.

The wallpaper picker's iNiR folder fetches the maker's two wallpapers on a click: Jovian Tempest,
NASA/JPL-Caltech/SwRI/MSSS (public domain), and Mount Hoverla after sunset, by Khoroshkov, CC BY-SA 4.0.

The Hub also lists the sixteen widgets of the maker's iNiR Hub (MIT). Others made them and Ryoku has not checked
them, so the first install asks twice. They are downloaded only when you install one, at one fixed commit, and go
into Shima's own widgets folder; removing the last one removes the download too.

Some features use programs Ryoku does not ship, such as mpv, yt-dlp, whisper-cli, pw-record, tailscale, trans, qalc or ydotool. Without one, the feature that needs it does not work.

## Credits and license

iNiR by snowarch and contributors, GPL-3.0 with the terms in [NOTICE](NOTICE), which also covers inir-hub, the palette solver, fonts and sounds. [PROVENANCE.txt](PROVENANCE.txt) records the versions. For upstream updates and testing see [tests](tests/README.md) and the [maintenance guide](../../docs/upstream-maintenance.md).
