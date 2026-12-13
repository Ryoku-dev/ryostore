# 0xta

Based on Ambxst by Axenide (https://github.com/Axenide/Ambxst), pinned at
`730f0f7bce1cc11740ac98ff3141f14bbc968fb2`. AGPL-3.0 (`LICENSE`, unchanged);
credits, the CC BY 4.0 sound, Caelestia/end-4 provenance, the trademark note
and the Ryoku-logo replacement are in `NOTICE`. 0xta is not affiliated with
Ambxst.

## Layout

- `qml/components/bar/oxta/Main.qml`: the bar entry, Ambxst's unified panel per screen (frame,
  bar, island, corners, reservations; the dock only when the whole 0xta
  desktop and 0xta's dock are selected).
- `qml/modules/**`, `qml/config/**`: upstream, adopted through
  `data/upstream/integration.json` (`imports:qs->relative:qml`).
- Ryoku adapters (listed in `integration.json`): `BackendService` + `OxtaRpc`
  (Ambxst's daemon RPC answered by Ryoku services), `AxctlService` (Wm),
  `AxctlBackend`, `AxctlSystemTray`, `Colors`, `GlobalStates`,
  `Visibilities`, `StateService`, `SuspendManager`, `Brightness`,
  `Screenshot`, `ScreenRecorder`, `sidebar/AssistantSidebar`, `OxtaDesktop`.
- Generated: `qml/config/Config.qml` and every `qmldir`, by
  `python3 tests/oxta_gen.py` (`--check` reports staleness).

## How it runs on Ryoku

Ambxst is Quickshell QML in front of a Go daemon and the external `axctl`
tool. Neither ships with 0xta. The QML talks to them through four singletons,
and those four are the seam:

- `BackendService` keeps its `call`/`notify`/subscription API. `OxtaRpc`
  answers each daemon method from a Ryoku service (Flags, Nightlight,
  PowerProfiles, Network, Sysinfo, StatsFeed, Weather, Clipboard). A method
  with no Ryoku source returns an error naming the gap; a method missing from
  the table is refused and logged, so an upstream update that adds one shows.
- `AxctlService` maps Ryoku's `Wm` facade into Ambxst's clients, workspaces
  and monitors, and turns its dispatcher strings into `Wm` actions. Raw
  compositor commands are refused. No compositor is named outside `Wm`.
- `AxctlBackend` serves applications from DesktopEntries, icons from the
  icon theme and notifications from Ryoku's server; `AxctlSystemTray` reads
  Ryoku's tray topic.
- `Colors` reads Ryoku's palette, so 0xta keeps Ambxst's gradient and
  halftone styling but wears Ryoku colours or the wallpaper's, light or dark.

QML never probes the system: brightness, recording, screenshots, OCR, QR,
Lens and the colour picker go to Ryoku Devices, Capture, Recorder and its
`ryoku-cmd-*` tools; suspend, idle, lock and updates stay Ryoku's.

## Parts

The bar is the item itself (`[shell] entry`, `standaloneBar`). On its own it
draws Ambxst's unified panel: frame, bar and island. Its buttons open the
launcher, control menu, overview and power menu through Ryoku's routes, so
they open whatever the user selected. When the whole 0xta desktop is
selected and 0xta's own part is chosen for a kind, the island opens that part
inline with Ambxst's morph, and the panel draws 0xta's dock. Each part is
also a component under `qml/components/<kind>/oxta-<name>/`.

Ambxst's settings window carries every upstream section. AI runs the assistant
sidebar's chats on Rashin (a separate app; without it the panel says so and
opens Add-ons), Effects drives Ryoku Equalizer, Binds edits Ryoku's shortcuts
and custom binds, Compositor writes Ryoku's desktop store (rows the running
compositor ignores are hidden), and Mods opens RyoStore, since Ryoku has no
engine that patches an item's files. The notes and tmux launcher modes, the
screenshot tool and user presets (save, update, rename, delete) are upstream's.
Rows Ryoku owns for every design (idle, default terminal, clipboard storage,
desktop icons, updates, OCR languages) open Ryoku's Settings page.

Not ported: the self-updater, the app-theme writers, upstream's own desktop
icon grid and the mods engine.

## Keybindings

`data/keybindings.json` records a decision for every Ambxst verb. Platform
chords stay Ryoku's routes: Super+V clipboard, Super+W wallpapers (Ambxst
used Super+comma, which always opens Hub), Super+L lock, Super+Tab overview,
Super+Space launcher. The power menu leaves Super+Escape (Ryoku's control
menu) for `ryoku-shell power`. Compositor keymaps are never installed.

## Updating

The upstream bot follows `Axenide/Ambxst` `main` file by file through
`data/upstream/integration.json`. After an update, run
`python3 tests/oxta_gen.py` so `Config.qml` picks up new default keys and the
`qmldir` files list new types; `--check` fails while they are stale.

## Settings

Settings live in `shell.json` under `oxta.<domain>.<key>`, written through
Ryoku's daemon, so presets can carry them. Light/dark and OLED follow Ryoku.

## Migration

Ambxst kept settings in `~/.config/ambxst/config/<domain>.json`. 0xta has no
lifecycle script, so nothing is copied automatically; the old files are left
untouched. Pinned apps are Ryoku's dock pins.
