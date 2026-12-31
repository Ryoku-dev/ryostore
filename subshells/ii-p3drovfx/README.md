Based on ii-p3drovfx by P3DROVFX (https://github.com/P3DROVFX/ii-p3drovfx).

# ii-p3drovfx

P3DROVFX's fork of end-4's illogical-impulse (via vaguesyntax's ii-vynx), as a
Ryoku store item. Every part is its own Ryoku component, so it can be mixed
with other subshells; the `ii-p3drovfx-default` preset selects all of them and
gives the complete ii desktop.

Most parts are Hyprland only: upstream talks to Hyprland directly and the
port keeps those calls. The gate is per part (see Compositors), so the ii
desktop widgets, the notification card and the polkit prompt work on every
compositor.

## Parts

| Kind | Id | Upstream |
| --- | --- | --- |
| bar (`barEntry`, standalone) | `ii-p3drovfx` | `modules/ii/bar`, `modules/ii/verticalBar` |
| full-subshell extras (`entry`) | | dynamic island, left sidebar (AI chat, translator, anime, phone and the other policies), media controls, screen corners, overlay |
| dock | `ii-p3drovfx-dock` | `modules/ii/dock` |
| launcher | `ii-p3drovfx-search` | `modules/ii/overview` in search-only mode |
| overview | `ii-p3drovfx-overview` | `modules/ii/overview` |
| clipboard | `ii-p3drovfx-clipboard` | the Overview's clipboard search |
| sidebar | `ii-p3drovfx-dashboard` | `modules/ii/sidebarDashboard` (right sidebar) |
| osd | `ii-p3drovfx-osd` | `modules/ii/onScreenDisplay` indicator |
| notification | `ii-p3drovfx-notification` | `NotificationGroup` card |
| cheatsheet | `ii-p3drovfx-cheatsheet` | `modules/ii/cheatsheet` |
| powerMenu | `ii-p3drovfx-session` | `modules/ii/sessionScreen` |
| wallpaperPicker | `ii-p3drovfx-wallpapers` | `modules/ii/wallpaperSelector` |
| polkit | `ii-p3drovfx-polkit` | `modules/ii/polkit` |
| lockscreen | `ii-p3drovfx-lock` | `modules/ii/lock` (`LockSurface`) |
| desktopWidgets | `ii-p3drovfx-widgets` | `modules/ii/background/widgets` |
| colorscheme | `ii-p3drovfx-<theme>` | `defaults/themes/*.json`, derived |
| settings | `ii-p3drovfx-set-<group>` | `modules/common/Config.qml` options |

ii has no recording indicator of its own (its record button lives in the
bar and shows Ryoku's recorder state), so it offers no `recording` part.
The left sidebar is not a `sidebar` part: Ryoku's sidebar kind is the control
menu (Super+Escape), and ii's left sidebar is an AI and tools panel the bar
opens; it ships with the complete subshell.

Shared panels (the Overview behind search, overview and clipboard; the dock
on every screen) are created once by `qml/ryoku/PanelHost.qml` while any part
needs them and destroyed when none does. When ii's bar asks for a panel whose
ii part is not selected, the request goes to Ryoku's route, so a mixed desktop
opens whichever part the user chose.

## Compositors

Gated to Hyprland, with the folders only that part reaches: the bar and the
full-desktop extras (`barWindowManager`/`barPaths`), the dock, search,
Overview, clipboard, dashboard sidebar, OSD, cheatsheet, session screen,
wallpaper selector and lock screen (`windowManager`/`paths` on each row).

Shared files that call Hyprland but are also reached by the ungated parts
(`sharedCompositorPaths`). Off Hyprland, `Quickshell.Hyprland` reports no
monitors, workspaces or clients and `hyprctl` is absent, so each call below
returns nothing and the feature behind it stays idle:
- `qml/GlobalStates.qml`: reads the focused monitor and workspace for panel placement.
- `qml/services/**`: ii's Hyprland data, config, keybind, device and focus-grab services, read by every panel.
- `qml/modules/common/**`: shared widgets, toggles and registries that focus or move windows on click.
- `qml/modules/settings/configs/**`: settings pages for Hyprland options, reached by the widget option pages.
- `qml/modules/tablet/**`: the tablet family's drawer and window actions, reached through shared registries.
- `qml/modules/waffle/**`: the waffle family's menus, reached through shared icon and menu helpers.
- `qml/modules/ii/background/shortcuts/**`: desktop shortcuts that open apps on the focused workspace.
- `qml/modules/ii/colorPickerPopup/**`, `displayModesPopup/**`, `localSendPopup/**`, `oledSaver/**`: popups opened only from Hyprland-gated parts.
- `qml/modules/ii/easyEffects/**`, `modes/**`, `usage/**`: app windows whose focus grabs need Hyprland.
- `qml/modules/ii/notificationPopup/**`, `recordingToolbar/**`: upstream surfaces no entry loads; kept for the shared types they hold.

The desktop widget faces call no compositor: the media and notes faces read
the focused output and workspace through Ryoku's `Wm`.

## Settings

ii's `Config` is upstream's file, unchanged; it saves to
`~/.config/ryoku/subshells/ii-p3drovfx/settings.json`, the file Hub's
Subshell settings pages write (`data/settings/*.json`, one page per area).
Generated colour previews and schemes are made by matugen and can differ from
the maker's.

Colours are never a setting: Appearance follows Ryoku's palette (Ryoku
colours or the wallpaper, light or dark) through `MaterialThemeLoader`. ii's
themes are its store presets: Edit Mode's swatches and presets, the light/dark
toggles (`scripts/colors/switchwall.sh`) and `scripts/presets.sh` apply them
with `ryoku-shell shells apply ii-p3drovfx <preset>`.

Edit Mode opens as upstream's does: `qs -c shell ipc call editMode toggle`
(or `open`/`close`), or the `quickshell:editModeToggle` global shortcut, which
upstream binds to Super+Shift+E. Ryoku installs no chord for it; add one in
Ryoku Settings > Windows > Keyboard shortcuts. The full desktop creates the
chrome when the mode opens and destroys it once the mode has closed. Ryoku's
Stage Editor (Super+Shift+D) is a separate surface: whichever of the two is
opened last takes the screen and the other closes.

Moving from a standalone ii install: the item has no lifecycle script, so
the copy is manual and one-time. Copy `~/.config/illogical-impulse/config.json`
to `~/.config/ryoku/subshells/ii-p3drovfx/settings.json` only when the
destination does not exist yet (`cp -n`), and leave the old file in place.

## Upstream updates

`data/upstream/integration.json` tracks P3DROVFX/ii-p3drovfx `dev` and
end-4/rounded-polygon-qmljs `main`. `lock.json` is not written by hand: run
`tools/upstream.py status ii-p3drovfx --fetch` to fill it. Keybindings are
in `data/KEYBINDINGS.md`. See `NOTICE` for credits and what the port changes.
