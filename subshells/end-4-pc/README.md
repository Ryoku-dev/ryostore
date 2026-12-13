# end-4-PC

Based on end-4-PC by pc trade (https://github.com/pctrade/end4-pC), a fork of end-4's
illogical-impulse (https://github.com/end-4/dots-hyprland).

## Parts

| Kind | Id | Upstream |
|---|---|---|
| bar | `end-4-pc` | `modules/ii/bar`, `modules/ii/verticalBar` |
| dock | `end-4-pc-dock` | `modules/ii/dock` |
| launcher, overview | `end-4-pc-overview` | `modules/ii/overview` |
| clipboard | `end-4-pc-clipboard` | overview on its clipboard prefix |
| powerMenu | `end-4-pc-sessionscreen` | `modules/ii/sessionScreen` |
| wallpaperPicker | `end-4-pc-wallpaperselector` | `modules/ii/wallpaperSelector` (applies through Ryogami) |
| sidebar | `end-4-pc-sidebarright` | `modules/ii/sidebarRight` |
| osd | `end-4-pc-onscreendisplay` | `modules/ii/onScreenDisplay` |
| notification | `end-4-pc-notificationpopup` | `modules/common/widgets/NotificationGroup.qml` |
| polkit | `end-4-pc-polkit` | `modules/ii/polkit` |
| lockscreen | `end-4-pc-lock` | `modules/ii/lock/LockSurface.qml` |
| desktopWidgets | `end-4-pc` | `modules/ii/background/widgets` |
| colorscheme | `end-4-pc-<scheme>` | `scripts/colors/schemes` |

The complete subshell (`qml/extras/Main.qml`) adds the left sidebar, media controls, overlay,
on-screen keyboard, screen corners, frame, desktop menu, drop shelf and the settings window.
`qml/ryoku/Panels.qml` loads each upstream panel once and hands flags for parts it does not
hold (search, session, wallpapers, sidebar, screenshot) to Ryoku's routes.

Recording is Ryoku's: `Panels.qml` mirrors Ryoku's Recorder into upstream's
`states.record.enable`, and `scripts/videos/record.sh` keeps upstream's command line but
calls `ryoku-shell record`. Upstream draws a recording only in its bar, as the dynamic
island's recording slot or the screen-record utility button, and both are off by default;
no recording part is offered on its own, so Ryoku's recording island shows a capture
unless you turn one of them on.

## Settings

Settings live in `~/.config/ryoku/subshells/end-4-pc/settings.json`, upstream's config
format, shared by the item and Hub's Subshell settings page. To keep an existing
end-4-PC setup, copy `~/.config/illogical-impulse/config.json` there before the first
start (the item never reads or changes the old file).

## Updates

The upstream bot follows `pctrade/end4-pC` `main` with `data/upstream/integration.json`;
see the store's `docs/upstream-maintenance.md`.
