# Orbit

Orbit is an animated top bar built around a live trajectory. Workspace
satellites, an adaptive media core, system status, tray items, and docked
popouts share the same motion language.

The style uses Ryoku's workspace, media, network, audio, battery, and theme
services. It does not ship a separate desktop runtime.

The runtime entry is `qml/components/bar/orbit/Main.qml`.

## Hyperion v2 components

`qml/components/bar/orbit/Main.qml` owns the trajectory bar and system popouts. `qml/components/` contains reusable visual primitives and `qml/popouts/` the bar-attached media, network, Bluetooth, audio and battery surfaces. These popouts are not independent desktop components.

Selecting this bar changes only `barStyle`. Launcher buttons request Ryoku's
selected launcher through `ShellState`; this item never creates a sibling dock
or launcher as a side effect. Orbit has no other desktop part, so its
`orbit-default` preset (`data/presets/orbit-default.json`), applied when the
whole subshell is chosen, selects this bar alone. There is no extra Scene.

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
  --item-root subshells/orbit --wallpaper /path/to/wallpaper.png \
  --palette /path/to/matugen-dry-run.json --capture
```

Generate the palette with `matugen --dry-run -j hex --source-color-index 0 image
/path/to/wallpaper.png`. The harness uses a private niri/Xvfb desktop, private
HOME/XDG directories and buses; it never changes the running desktop. It changes
all four styles through actual preference files, verifies no implicit launcher,
switches the bar out and back, checks unrelated surfaces survive, then asserts
that final unload leaves no item surfaces or resource claims.

`preview.webp` is a real full-output capture. `screenshots/` contains direct
native crops and capture JSON with the wallpaper hash, palette command, state,
layer snapshots and artifact/log paths. No compositing or retouching is used;
WebP encoding is lossless. The private bus intentionally has no system services:
network/Bluetooth/audio can be unavailable, and those pictures do not certify
hardware integration. Downloads are open: the item was measured at its current
version in the Hyperion lab on 2026-12-01 (`measurements/orbit.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/orbit
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

aethctl (GPL-3.0-only), including the trajectory and popout design.

This item now shares the `subshells/` catalogue with full presets. Its
`orbit-default` preset is the complete subshell: the bar, which stays
independently selectable. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.
