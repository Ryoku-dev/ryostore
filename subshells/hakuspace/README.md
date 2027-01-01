# HakuSpace

Based on HakuSpace by Hakuimaku (https://github.com/hakuimaku/hakuspace).

HakuSpace's Hikai shell for Ryoku, offered part by part: a monochrome,
accent-led desktop with flared panels. Every part can be chosen on its own in
Ryoku Hub and mixed with other designs; the **HakuSpace** preset
(`hakuspace-default`) selects all of them together. Only the Hikai
(Quickshell) mode is ported; the Classic mode (Waybar, Rofi, SwayNC) is dropped.

| Part | Kind | Id |
|---|---|---|
| Status bar (Top Bar, Left Bar or Taskbar, the rounded screen frame, the logo's navigation panel and dashboard) | bar | `hakuspace` |
| HakuMenu | launcher | `hakuspace-hakumenu` |
| Control Center | sidebar | `hakuspace-sidebar` |
| Clipboard page of the action layer | clipboard | `hakuspace-clipboard` |
| Quick wallpaper overlay and wallpaper workspace | wallpaperPicker | `hakuspace-wallpaper` |
| Window navigator | overview | `hakuspace-windows` |
| Power page of the action layer | powerMenu | `hakuspace-power` |
| Lock screen | lockscreen | `hakuspace-lock` |
| Dockbar | dock | `hakuspace-dock` |
| Level capsule (volume, microphone, brightness) | osd | `hakuspace-osd` |
| Notification card | notification | `hakuspace-notification` |
| Settings | settings | `hakuspace-settings` |
| Accent presets (24, from Slate Blue to Grey, each dark and light) | colorscheme | `hakuspace-<accent>` |
| 18 desktop widgets (clocks, calendar, notes, media, audio wave, controls, meters) | desktop widgets | `hakuspace-widgets` |

The bar, HakuMenu, clipboard and power parts also host HakuSpace's floating
utilities (action layer, temporary note, task manager, tray and app menus,
notification centre) once, whichever loads first.

Ryoku keeps what is Ryoku's: Super+, opens Ryoku Hub; Super+Space, Super+V,
Super+W, Super+Escape, Super+Tab and Super+L reach the parts you selected
through Ryoku's routes, and `ryoku-shell power` opens the power page. Colours,
light and dark follow Ryoku's palette (Settings › Appearance › Style); the
accent presets are colour schemes you can pick there. Wallpapers come from
Ryogami's folders and are applied through Ryogami, the lock screen signs in
through Ryoku's lock process, and notifications come from Ryoku's notification
server, with Ryoku's column and timing. Windows and workspaces are read through
Ryoku's Wm facade, so every part runs on Hyprland, niri and Wayfire.

The desktop widgets are placed, moved and resized with Ryoku's own widget editor
(`ryoku-shell hub open widgets`, also opened by the bar's widgets button). The
dock and app menus list each app's windows with previews; minimising is not
offered, since Ryoku's compositors have no such action.

The item's own verbs are the IPC target `hakuspace`: `tempNote`,
`taskManager`, `notifications`, `windowNext`, `windowPrevious` and
`windowCommit` (`qs -c shell ipc call hakuspace <verb>`). Bind chords to them
in Ryoku Settings › Keyboard shortcuts. `data/KEYBINDINGS.md` records the
decision for every upstream shortcut and IPC target.

## Settings

HakuSpace's settings live in `~/.config/ryoku/subshells/hakuspace/settings.json`
(upstream's `hikai-shell.json` document, plus the Taskbar layout, launcher pin
and font). Super+. opens HakuSpace's own settings window, and Hub renders the
same file on its Subshell settings page from
`data/settings/hakuspace-settings.json`. Idle, light and dark, and notification
popups and their timing are Ryoku's and are not offered here.

The Cava underbar is off until you turn it on (Status Bar page, Underbar). It
draws Ryoku's spectrum along the edge you pick, behind your windows, while
HakuSpace's bar is up.

While HakuSpace's bar is up, a new picture takes over the way upstream's does
with awww: a random way each time, over three seconds. The Look page's
Wallpaper row picks one kind, or Ryoku's own change. awww's wave and angled wipe
are not drawn, and a Ryoku that does not hand the change to the item changes as
it always does.

Interface sounds are off until you turn them on (Sounds page). While they are on,
one small Python process from the item plays them; it uses no network.

Moving over from upstream: the first time the settings file is missing,
HakuSpace copies `~/hakucfg/hikai/hikai-shell.json` (or
`$HAKUSPACE_HIKAI_SETTINGS_FILE`) into it once. The copy is atomic, never
replaces a settings file that already exists, and leaves the old file where it
is. Every value upstream's schema accepts is kept; anything else falls back to
the default. Inside Ryoku's lock process nothing is copied.

## Pictures

`preview.webp` is a Ryoku lab capture of this port with its default preset, at
1920x1080. `screenshots/` are upstream's own Hikai captures
(`assets/screenshot/hikai-1.webp` and `hikai-2.webp`), re-encoded at 1920x1080;
they show upstream's desktop, not this port inside Ryoku, until Ryoku lab
captures replace them.

## Not ported

Ryoku already does these, so the item does not:

- upstream's own widget grid and drawer (Ryoku's widget editor places them);
- desktop icons and random wallpaper, and the Classic (Waybar) mode.

These need something Ryoku does not ship or host yet:

- window modes and the title bar plugin (`hyprbar`, a Hyprland plugin);
- wired screen sharing (needs `wl-mirror`);
- the Cava underbar's Dynamic position (following the bar's edge);
- video wallpaper playback and cache settings (Ryogami's own).

## Known limit

With no 3D acceleration (a virtual machine without it), opening the window
overview can restart Ryoku's shell: the live window pictures ask the compositor
for something it does not offer there. Ryoku's own window previews do the same.

## Following upstream

`data/upstream/integration.json` maps
`src/home/.config/quickshell/hakuspace/` into `qml/hakuspace/` at the pinned
commit, verbatim apart from the Ryoku seams in `adapters/`, which replace their
targets, and the call-site patches the integration records. Every excluded
upstream path carries its reason there. The accent colour schemes are derived
from upstream's `config/UiCatalog.js` and `config/Design.qml` on every run, so
new accent presets arrive on their own. Each accent is also a preset in either
colour mode: `hakuspace-<accent>` (dark) and `hakuspace-<accent>-light`, the
complete HakuSpace desktop with that scheme, light or dark set system-wide, and
the focused window's border in the accent, as HakuSpace's style generator
writes Hyprland's. The accent sets no font or wallpaper. HakuMenu's Theme tab
(type `~` or move to it) offers them as upstream does: Change Theme opens the
action layer's theme page, whose Accent color list applies `hakuspace-<accent>`
in the current mode, and Dark / Light Mode applies the current accent's preset in
the other mode. The font rows open the item's Hub settings, which also hold the
Cava (Audio wave), Dockbar and layout choices of upstream's tab; its Desktop Icons
and Auto Random Wallpaper rows drove upstream scripts Ryoku does not ship
(Ryogami owns wallpaper).

- `qml/hakuspace/`: upstream's Hikai files.
- `adapters/qml/hakuspace/services/`: Ryoku seams onto Ryoku's services, the Wm
  facade, Ryogami and the item's own settings file.
- `qml/components/bar/hakuspace/` and `qml/components/<kind>/<id>/`: the Ryoku entries for each part.
