# Chroma bar for Ryoku

This folder ports the visual language of `aethctl/chroma-shell`'s Chroma bar onto
Ryoku's bar-style API.

The port deliberately does **not** carry Chroma Shell's old runtime, theme engine,
settings store, notification server, MPRIS picker, CAVA process or window-manager
config.
Ryoku already owns those jobs. The bar binds to `shell.services` instead:

- `Theme` / `Scheme` for live Matugen and named-theme colours
- the shell's window-manager facade (`Ryoku.Ui.Singletons` -> `Wm`) for workspace state
- `Media` for MPRIS
- `AudioBars` for the playback spectrum
- `Notifs`, `Network`, `Audio`, and `Battery` for status
- `ShellState` for launcher and Ryoku menu surfaces

That keeps Chroma a bar style rather than a second shell embedded inside Ryoku.

## Hyperion v2 components

`qml/components/bar/chroma/Main.qml` owns the signal strip. `qml/components/` contains its palette mapping, workspace strip, media module, status cluster, clock and utility buttons. It has no separate launcher, dock, full-desktop extras or settings window.

Selecting this bar changes only `barStyle`. Launcher buttons request Ryoku's
selected launcher through `ShellState`; this item never creates a sibling dock
or launcher as a side effect. Chroma has no other desktop part, so its
`chroma-default` preset (`data/presets/chroma-default.json`), applied when the
whole subshell is chosen, selects this bar alone. There is no extra Scene.

CHROMA's own theme browser (25 palettes: the Chroma originals, community
classics, Chroma Dark and Light, and Monochrome) arrives as colour schemes and
presets, `chroma-<theme>` (`chroma-voltage`, `chroma-sunlight`, ...): each
selects the bar and wears its scheme in the theme's light or dark. See
PROVENANCE.txt for how the palettes map onto Ryoku's roles.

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
  --item-root subshells/chroma --wallpaper /path/to/wallpaper.png \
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
version in the Hyperion lab on 2026-12-01 (`measurements/chroma.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/chroma
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

aethctl, chroma-shell (MIT), including the signal-strip visual language.

This item now shares the `subshells/` catalogue with full presets. Its
`chroma-default` preset is the complete subshell: the bar, which stays
independently selectable. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.
