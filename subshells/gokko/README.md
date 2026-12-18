# MacShell

Based on MacShell by Rickky (0-ss) (https://github.com/0-ss/MacShell).

A macOS-inspired Liquid Glass subshell. Every part can be chosen on its own in
Ryoku Hub, or all together as Desktop > Subshells > MacShell (`gokko-default`).

MacShell 0.6.2 retains the existing `gokko` installation ID so upgrades preserve user settings.

Enhanced Customization is optional and included in the MacShell package. It adds a modular Dock, configurable app folders, Launchpad with a bottom-left hot corner, music and additional widget designs. Spotlight remains the primary launcher. No MacShell-specific Ryoku core patch is required.

[Desktop and Launchpad screenshots](screenshots/README.md).

| Part | Contribution | Reached by |
|---|---|---|
| Menu bar, notifications, Clock and About apps | bar `gokko` | Appearance > Bar |
| Dock (and MacShell's Settings window) | `gokko-dock` | Appearance > Dock |
| Spotlight | `gokko-spotlight` | Super+Space |
| Clipboard (Spotlight's clipboard panel) | `gokko-clipboard` | Super+V |
| Control Center | `gokko-control-center` | Super+Escape |
| Window switcher | `gokko-switcher` | Super+Tab |
| Wallpaper picker (Ryogami applies) | `gokko-wallpapers` | Super+W |
| Volume and brightness popup | `gokko-osd` | Ryoku's OSD |
| MacLock lock screen | `gokko-lock` | Super+L |
| Weather, Calendar, Clock, Player, Image widgets | `gokko-widgets` | Desktop widgets |
| Desktop icons (files, folders, app shortcuts on the XDG Desktop) | complete desktop | Dock Preferences > Desktop & Dock > Desktop Icons |

## How it is built

`qml/macshell/` and `qml/maclock/` are MacShell's own folders at `a4144b3`, kept
byte for byte wherever Ryoku allows. MacShell reads its compositor through
Quickshell's `Hyprland` singleton; Gokko registers a facade under that name
(`qml/macshell/ryoku/Hyprland.qml`) that answers from Ryoku's provider-neutral
`Wm`, so the same files run on Hyprland, niri and Wayfire. `MacHost` hands
session actions, the wallpaper, Night Shift, Keep Awake, Do Not Disturb,
Game Mode, the Energy Mode (power profile), Light/Dark/Auto, the login-screen
row and updates to Ryoku, and plays MacShell's UI sounds (synthesized once by
upstream's `macshell-make-sounds.py`, shipped in `qml/macshell/ryoku/sounds`).
Dock Preferences > Widgets lists the Gokko faces on Ryoku's desktop
(`WidgetsHost`) and hands arranging, adding and removing to Ryoku's Stage
Editor; its weather unit and location are Ryoku's. The Player widget's lyrics
come from Ryoku's music service. `qml/gokko/runtime/Runtime.qml` replaces MacShell's
`shell.qml`: it loads each MacShell part only while one of Gokko's entries uses
it, feeds the bar Ryoku's notifications and Ryogami's wallpaper, and holds
MacShell's accent and light/dark to Ryoku Settings (the accent to the Gokko
theme Ryoku applied last, while one is) while writing the user's own values
back to MacShell's files.

MacShell's look is Light or Dark plus one of eight accents (`accentChoices` in
`MacDock.qml`). Each accent is a colour scheme, `gokko-<accent>`, on MacShell's
own System Settings tones (`contentSolid`, `card`, `text`), and two presets:
`gokko-<accent>` (dark) and `gokko-<accent>-light`, each the complete Gokko
desktop with that scheme and light or dark set system-wide, as MacShell's
appearance switch sets GNOME's colour scheme. Both are derived from
`MacDock.qml` on every run. MacShell's accent does not reach window borders,
its font (Open Runde) is not part of the appearance, and it ships no
wallpapers, so the presets set none of those.

The patches and adapters are listed in `data/upstream/integration.json`; the
update bot carries new MacShell commits in. Apple's logo is replaced by the
current Ryoku logo.

## Existing user data

Gokko uses MacShell's own files in place: `~/.config/macbar/settings.json`,
`~/.config/macdock/settings.json` and `pinned.json`, `~/.config/macshell/` and
`~/.config/maclock/`. Nothing is copied or migrated; keys Ryoku drives
(accent, light/dark, wallpaper, part switches) keep the user's saved values in
those files.

## Validation

See [tests/README.md](tests/README.md) and [tests/validation.md](tests/validation.md).

## Credits

MacShell by Rickky (0-ss) and contributors, MIT. Enhanced Customization and its bundled Ryoku helpers are GPL-3.0; see [enhanced module licences](qml/gokko/enhanced/LICENSE). See [LICENSE](LICENSE),
[NOTICE](NOTICE) and [PROVENANCE.txt](PROVENANCE.txt).
