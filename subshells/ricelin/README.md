# Ricelin

Ricelin is a customizable pill-style bar for Ryoku with dynamic theming,
workspace and media controls, system surfaces, tray integration, and smooth
shape transitions.

Based on [Ricelin by Gakuseei](https://github.com/Gakuseei/Ricelin), licensed
under MIT. The Ryoku adaptation credits feelyourwarmth and Ryoku contributors.

The Ryostore port delegates host configuration to Ryoku while retaining
Ricelin's bar-local appearance and interaction settings. Detailed source,
licensing, and integration history is recorded in `PROVENANCE.txt`.

The runtime entry is `qml/components/bar/ricelin/Main.qml`.

## Hyperion v2 components

`qml/components/bar/ricelin/Main.qml` owns the reserve bands, settings IPC and idle inhibitor, and builds one `PillOverlay.qml` (Ricelin's full-screen pill overlay) per monitor. `Pill.qml` owns bar popouts. `qml/components/launcher/ricelin/Main.qml` hosts the independent app search in `Content.qml`; it never constructs a Pill. Root controls and `Singletons/` are shared helpers, with `Runtime.qml` counting active hosts and routing the pill parts.

Selecting this bar changes only `barStyle`. Launcher buttons request Ryoku's
selected launcher through `ShellState`; this item never creates a sibling dock
or launcher as a side effect. There is no extra Scene.

### Parts and preset

| Kind | Id | Entry |
|---|---|---|
| bar | `ricelin` | `qml/components/bar/ricelin/Main.qml` |
| launcher | `ricelin` | `qml/components/launcher/ricelin/Main.qml` |
| clipboard (Super+V) | `ricelin-clipboard` | `qml/components/clipboard/ricelin-clipboard/Main.qml` |
| wallpaperPicker (Super+W) | `ricelin-wallpaper` | `qml/components/wallpaperPicker/ricelin-wallpaper/Main.qml` |
| powerMenu (`ryoku-shell power`) | `ricelin-power` | `qml/components/powerMenu/ricelin-power/Main.qml` |
| cheatsheet (Super+K) | `ricelin-keybinds` | `qml/components/cheatsheet/ricelin-keybinds/Main.qml` |
| osd | `ricelin-osd` | `qml/components/osd/ricelin-osd/Main.qml` |
| notification | `ricelin-toast` | `qml/components/notification/ricelin-toast/Main.qml` |
| settings | `ricelin-settings` | `data/settings/ricelin-settings.json` |
| preset | `ricelin-default` | `data/presets/ricelin-default.json` |

`ricelin-default` selects every part above, which is the whole Ricelin desktop.

The clipboard, wallpaper strip, power and keybinds parts are the pill's own
surfaces (`PillPart.qml`). While Ricelin's bar runs, Ryoku's route opens them in
the bar's pill, as the pill's buttons do. Without the bar, a part builds a pill
of its own on the monitor it opens on (`PillOverlay.qml` in solo mode), already
grown into the surface, and lets it fade when the surface closes. The other way
round, a pill button for one of these surfaces opens it in the pill only while
Ricelin's part is the chosen one for its kind; otherwise it opens the chosen
design through Ryoku's route. The strip's typing shortcut still reaches
Ryogami's own picker (`ryogami wallpaper ui builtin`).

`ricelin-osd` and `ricelin-toast` draw the pill's level row and toast on the
pill body (`PillCard.qml`) in Ryoku's OSD window and notification column. While
the bar runs they take no room, because the pill morphs into the same flash and
toast in place. The pill flashes volume and brightness, and shows toasts, only
while those parts are chosen; its track, battery, workspace and recording
flashes stay bar features.

Mixer, calendar, media, network, Bluetooth, battery, system monitor, recorder
and phone link stay pill surfaces: no Ryoku kind matches them.

### Settings

Ricelin's preferences live in `~/.config/ryoku/subshells/ricelin/settings.json`,
which the pill's Appearance, Look and Recorder surfaces and Ryoku Hub's Subshell
settings page (`ricelin-settings`) both edit. Session state (Do Not Disturb,
Keep Awake, game mode) stays in `~/.local/state/ricelin/flags.json`.

Preferences used to live in `flags.json`. The first start without the new file
copies `flags.json` there once: a finished copy is hard-linked into place, so the
file appears whole or not at all, an existing file is never replaced, and
`flags.json` keeps its old preference values.

The package also supplies the independent `ricelin` launcher, selected under
Appearance > App launcher. It implements `shown`, `show(mon)`, `hide()`,
`toggle(mon)` and `stateDump()` without loading the bar. Application launching
uses the platform `AppLaunch`/`Spawn` path, retaining terminal-entry behavior
and cleaning Quickshell's recovery environment.

Colours follow the shared `shell.services.Theme` roles. Styled backgrounds use
`shell.barkit.StyleRect`, whose logical cuts follow Lithic, Material, Adwaita or
Fluent live. Geometric progress tracks, masks and spectrum data keep their
native shapes. Shared services own weather, telemetry and audio analysis where
used; optional hardware controls remain subject to device/service availability.

## Native checks and media

`tests/native.qml` exercises the real entry and `tests/native.json` names its
showcase states and direct capture regions. The common eight-bar harness is
`subshells/qsbar/tests/native_check.py`, reusing `tools/ryostore_tools/desktop.py`.
From the Store root:

```sh
export TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/bars
python3 subshells/qsbar/tests/native_check.py --ryoku-root /path/to/ryoku \
  --item-root subshells/ricelin --wallpaper /path/to/wallpaper.png \
  --palette /path/to/matugen-dry-run.json --capture
```

Generate the palette with `matugen --dry-run -j hex --source-color-index 0 image
/path/to/wallpaper.png`. The harness uses a private niri/Xvfb desktop, private
HOME/XDG directories and buses; it never changes the running desktop. It changes
all four styles through actual preference files, verifies no implicit launcher,
switches the bar out and back, checks unrelated surfaces survive, then asserts
that final unload leaves no item surfaces or resource claims.

Add `--launcher-only` to test and capture the contribution in a process that has never loaded the bar. It verifies native keyboard search, results, focus and unload.

`preview.webp` is a real full-output capture. `screenshots/` contains direct
native crops and capture JSON with the wallpaper hash, palette command, state,
layer snapshots and artifact/log paths. No compositing or retouching is used;
WebP encoding is lossless. The private bus intentionally has no system services:
network/Bluetooth/audio can be unavailable, and those pictures do not certify
hardware integration. Downloads are open: the item was measured at its current
version in the Hyperion lab on 2026-12-01 (`measurements/ricelin.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/ricelin
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

feelyourwarmth, Ricelin (MIT). Original attribution and licence remain in LICENSE and PROVENANCE.txt.

A saved Ricelin weather city migrates once through the shared settings writer only when `weatherLocation` is absent. An explicit shared city or automatic-location choice wins; the legacy flag file stays intact. `tests/WeatherMigration.test.mjs` covers those precedence and repeat-run cases.

This item now shares the `subshells/` catalogue with full presets. Its
`ricelin-default` preset is the complete subshell; every part stays
independently selectable. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.
