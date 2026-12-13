# Dynamic Island

Based on quickshell-DynamicIsland by Alan-Betty (https://github.com/Alan-Betty/quickshell-DynamicIsland).

The [quickshell-DynamicIsland](https://github.com/Alan-Betty/quickshell-DynamicIsland)
shell by Alan-Betty, ported to Ryoku. A liquid-glass dynamic island at the top
of the screen that grows when something happens: a song starts, a timer runs,
a notification arrives, or you open a panel.

It keeps its three upstream jobs:

- **Island.** Music, timer, stopwatch and screen-recording show up as live
  activities. Click it to open a panel with a clock, weather, calendar,
  media player and quick toggles (Wi-Fi, Bluetooth, night shift, brightness,
  volume and so on).
- **Notifications.** Banners in three styles (banner, island, corner), a
  Notification Center with grouped stacks, inline reply when the app
  supports it, and Do Not Disturb.
- **App launcher.** An independently selectable Spotlight-style search surface:
  apps, `> shell commands` and quick maths.

## Ryoku integration

Ryoku stays the owner of the desktop services the upstream shell carried
itself:

- **Notifications** — Ryoku's shell owns the freedesktop daemon. While
  *Allow Notifications* is on, the island lifts each arrival out of the
  shell's toast queue and draws the banners and the Notification Center
  itself, so exactly one banner surface paints. Do Not Disturb toggles the
  shell's Focus state.
- **Screen recording** — the recording activity mirrors the shell's
  Recorder service, and *Stop* calls it. Screenshots call the shell's
  capture (region shot), not grim/slurp.
- **Night Shift** — toggles the shell's Nightlight service (temperature set
  from the island's slider).
- **Session actions** — lock/suspend/logout/reboot/shutdown go through the
  shell's SessionActions service.
- **Colours and style** — the canonical Ryoku desktop choice supplies all roles, light or dark, contrast, tint and corner style. The old private colour-source and appearance values remain readable in the settings file for compatibility; the desktop choice governs rendering.
- **Workspaces and windows** — compositor state comes from the neutral `Wm`
  facade (workspace dots, fullscreen hiding, focused screen), never from a
  compositor CLI.

## Open surfaces

Ryoku's own launcher and Settings keep their keys under every bar style, so
the notification center and settings window have their own calls. The `launcher` call opens the platform-selected launcher:


```sh
ryoku-shell ipc call island toggle|center|launcher|settings|playPause|...
```

Bind them in your desktop's shortcut settings. On compositors with a
global-shortcuts protocol the island also registers
`ryoku:islandLauncher`, `ryoku:islandToggle`, `ryoku:islandCenter` and
`ryoku:islandSettings`; the island's
settings window lists them.

## Settings

The island's settings window (gear icon, or `qs ipc call island settings`)
edits everything live. Changes persist under:

```text
~/.config/ryoku/dynamic-island/settings.json
```

## Honest degradations

- **Glass blur** — upstream relies on a compositor layer blur rule behind
  the island; Ryoku does not add one, so *Liquid Glass* renders as a
  translucent tint without frosting. *Black* is unaffected.
- **Click-away** — a compositor focus grab is not available through the
  neutral facade, so the island instead grows its input mask and swallows
  clicks on the desktop while it is open. Escape and the scrim still close
  everything.
- **OSD pills** — the shell draws its own volume/mic/brightness OSD. The
  island's own pills are opt-in (*Island OSD Pills* in settings) so exactly
  one of each paints out of the box.
- **Reserved strip** — the top reserve subtracts the *Outer gaps* setting
  instead of reading a compositor option.
- **Screen recording indicator** — pgrep-based detection of third-party
  recorders is replaced by the shell's Recorder state; only shell-owned
  recordings show as an activity.
- **Inline reply** — available when the sending app supports it and the
  server advertises it; the shell's daemon does not, so the reply field
  stays hidden while actions still work.

## Network

Nothing leaves the machine until you turn *Show Weather* on in Settings →
Weather. Then the island asks Open-Meteo for the forecast, and in
Automatic or IP Only mode looks your position up through ipinfo.io or
ipapi.co (GeoClue first, if installed). Pick Manual to choose a city and
skip the position lookup. Notification icons are only read from local files.

See `PROVENANCE.txt` for what was carried and what was rewritten.

## Hyperion v2 components

`qml/components/bar/dynamic-island/Main.qml` owns the per-screen island, its stacked banners, the Notification Center and the settings host. Root components contain its popouts; `Runtime.qml` gates bar-only work. `qml/components/launcher/dynamic-island/Main.qml` hosts the independent Spotlight search in `Content.qml`; it does not load Hub, the island, notifications or the settings window.

Each part is selectable on its own:

| Kind | Id | Entry |
|---|---|---|
| bar | `dynamic-island` | `qml/components/bar/dynamic-island/Main.qml` |
| launcher | `dynamic-island` (Island Search) | `qml/components/launcher/dynamic-island/Main.qml` |
| notification | `dynamic-island-banner` (Island Banner) | `qml/components/notification/dynamic-island-banner/Main.qml` |
| preset | `dynamic-island-default` | `data/presets/dynamic-island-default.json` |

Desktop > Subshells > Dynamic Island applies `dynamic-island-default`: the bar,
the banner card and Island Search together. Selecting only the bar changes only
`barStyle`. Launcher buttons request Ryoku's selected launcher through
`ShellState`; the bar never creates a sibling launcher as a side effect.

The banner card is the upstream `banner` variant of `NotifCard`, drawn as one
card in Ryoku's notification column, which keeps the server, the queue and the
timeouts. Swiping it away removes the toast and keeps the notification in the
history; clearing it dismisses it. While this item's own bar is loaded and either
nothing or its own card is selected, the island lifts each toast into its
stacked banners as upstream draws them, and the card stays empty. When another
notification design is selected, the island leaves the toast to it.

The `dynamic-island` launcher is selected under Appearance > App launcher. It
implements `shown`, `show(mon)`, `hide()`, `toggle(mon)` and `stateDump()`
without loading the bar. Application launching uses the platform
`AppLaunch`/`Spawn` path, retaining terminal-entry behavior and cleaning
Quickshell's recovery environment.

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
  --item-root subshells/dynamic-island --wallpaper /path/to/wallpaper.png \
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
version in the Hyperion lab on 2026-12-01 (`measurements/dynamic-island.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/dynamic-island
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

Alan-Betty / Alan Betty, quickshell-DynamicIsland (MIT), with the original submission by eduardoaugustolb. See LICENSE and PROVENANCE.txt.

This item shares the `subshells/` catalogue with full presets: its bar, banner
card and launcher are each selectable, and `dynamic-island-default` applies them
together. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.
