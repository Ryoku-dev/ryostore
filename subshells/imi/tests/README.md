# Verify Imi

Run these from the catalogue checkout. None installs Imi on the running desktop.
All native checks use a private HOME, private D-Bus without activation, no system
bus, and private compositor processes. They preserve logs beneath TMPDIR (the audit uses the retained scratch directory).

## Fast checks

```sh
python3 -m unittest discover -s tests
python3 tools/test.py subshells/imi
python3 tools/build.py subshells/imi
```

The item tests preserve legacy configuration/presets, snapshot private state
without touching the platform state, and preserve an existing canonical copy.
The catalogue suite's printed sample smoke failure is an intentional fixture;
the unittest result determines whether that suite passed.

## Real packed installation

Build the Store backend from the matching Ryoku checkout, then run:

```sh
python3 subshells/imi/tests/install_check.py \
  --ryostore /path/to/built/ryostore --ryoku-root /path/to/hyperion
```

This copies only Imi into a temporary catalogue, installs the real hashed bundle,
checks inactive packing and dock-only preparation, applies the full preset,
replaces its bar, and removes the item. Launcher choice, unrelated values and
legacy `dock.ii` preferences must survive. The test prints a verified payload
folder for native tests. Its provider-status fixture exercises compatibility
selection, not compositor compatibility.

## Native entries and interactions

```sh
python3 subshells/imi/tests/runtime_check.py \
  --ryoku-root /path/to/hyperion --item-root /tmp/imi-install-XXXX/payload
```

Each case starts a fresh private desktop with the installed native Hyprland and
Quickshell. The Wm state/capability snapshot is a fixture, not a running Ryoku
provider. Cases cover independent bar/extras/dock, complete bundle, bar
replacement, two real outputs, app-menu lifetime, optional dock settings,
Configure navigation, platform service/settings identity, settings-window
opening, selected overview/launcher routing, notification-icon fallbacks, timer
draft duration and the full bundle's alerts from the shared timer engine.
`core-settings` loads Ryoku's shared dock editor with no Imi selection or imports.
All cases verify unload and reject QML reference/type errors and binding loops.

The multi-dock case creates a second native virtual output; it does not put two
docks on the same screen. Native tests do not certify hardware, audio devices,
Bluetooth, connected accounts, actual app launches or suspend/wake behavior.
The legacy optional wake path has no supported platform wake API.

## Captures

```sh
python3 subshells/imi/tests/capture_check.py \
  --ryoku-root /path/to/hyperion --wallpaper /path/to/background.png \
  --output /tmp/imi-captures
```

This adds a native headless 1920x1080 output to the private compositor and
disables its parent-facing output. It avoids the installed Aquamarine backend's
DMA-BUF v3 incompatibility with an X11 parent; no patched compositor is used.
The private config disables compositor borders so the app's own rounded window
is visible, and verifies configerrors is empty before capture. Settings is moved
to a fully visible floating window. Component pictures are direct grim regions;
the app menu opens through a real pinned application's action. The notification
case sends the actual `notify-send -i dialog-warning` regression.

Some old optional Imi settings links refer to files missing in its original
Store item: BarScrollActionsConfig, BarTooltipsConfig, BarPopupsConfig,
PerfMonitorConfig and DockWorkspaceConfig. These are not certified by the
checks above. The media titles use Doto; the maker's LED Dot-Matrix loads on a
click in the media player settings. Imi was measured at its current version on nested Hyprland in
the Hyperion lab on 2026-12-01; downloads are open to Hyperion testers.

## Live Hyperion appearance

```sh
TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/retained \
  python3 subshells/imi/tests/appearance_check.py --ryoku-root /path/to/hyperion
```

A fresh private desktop changes real shell, mode and wallpaper-palette files
through 96 combinations: four styles, two colour sources, standard/high contrast,
three tint levels and light/dark mode. It checks live item roles and canonical
surfaces, then destroys all entries and checks model, layer and shared-demand
cleanup. It accepts `--item-root` for a verified packed payload. No style
environment override substitutes for these file changes.

See [validation.md](validation.md) for this audit and
[../screenshots/capture.json](../screenshots/capture.json) for exact scene paths,
capture timestamps, hashes, platform sources and output files.
