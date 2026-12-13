# Verify Python's independent components

These tests are for the Python 1.1.1 review candidate. It was measured at this
version in the Hyperion lab on 2026-12-01 and is open to Hyperion testers;
automated results do not grant owner acceptance.

## Package contracts and generated files

From the catalogue root:

```sh
python3 tools/test.py subshells/python
python3 tools/build.py subshells/python
python3 tools/build.py --check
```

The first command checks the public entries, preset, ownership and UI routing
vocabulary. The last command must reject stale resource records until genuine
new measurements exist. Never relabel an older record.

## Actual install, activation and removal

Build the matching Ryoku checkout's store backend and pass its path:

```sh
python3 subshells/python/tests/install_check.py \
  --ryoku-root /path/to/hyperion --ryostore /path/to/built/ryostore
```

The test uses a private home and a local catalogue containing Python only. It
checks file hashes, inactive packing, independent preparation, bar/full ownership,
the full preset, replacing its bar and safe removal with unrelated user settings
preserved. Its result includes a verified payload for native testing.

Rebuild after **every item-file change**, including tests, docs and screenshots,
before running installation: all payload files are hashed.

## Native runtime and interactions

```sh
python3 subshells/python/tests/runtime_check.py --ryoku-root /path/to/hyperion
```

`--item-root /path/to/verified/payload` tests the installed files. Optional
trailing mode names select `bar`, `bar-panels`, `bar-settings`, `dock`, `dock-menu`, `multi-dock`,
`launcher`, `launcher-settings`, `launcher-panel`, `extras`, `full`, `switch-bar`
or `mixed`. The launcher cases use actual keyboard input and require keyboard
focus. Harness handshakes keep the fixture open during slow screen capture and
keep the virtual keyboard connected until the launcher confirms its actual query.
The close phase must remain reported until its animation settles.

Each mode starts a fresh compositor and bus. Reusing this machine's nested
compositor across Quickshell processes corrupts the second virtual keyboard's
keymap, reproduced separately with a plain text field; it can turn `fire` into
Escape and `123`. This fixture issue must not be mistaken for a launcher failure.

The modes check standalone menus/settings, the system-panel Settings handoff,
lazy panel loading, one app menu for
multiple dock hosts, partial unload while a menu is open, replacing a bar while
full-only extras remain, and final cleanup. Window-manager state is a fixture.
Hardware changes, multiple physical displays, other compositor providers and
resource usage still need lab/owner testing.

The shared helper at `tools/ryostore_tools/desktop.py` creates private homes,
sockets and a session bus without service activation. Host control/audio sockets
are removed and the system bus is unavailable. An existing Wayland display is
used only to host the nested compositor's window. Requirements are niri,
Quickshell with matching Qt, the matching Ryoku QML modules, D-Bus, grim and wtype.

## Real preview capture

```sh
python3 subshells/python/tests/capture_check.py \
  --ryoku-root /path/to/hyperion \
  --output /tmp/python-previews
```

This uses the shared isolated helper with Xvfb and xdotool for a fixed
1920x1080 desktop and the supplied `capture-wallpaper.png`. `--wallpaper` can
select another local image. Each group starts a fresh compositor. Standalone
images load only their own entry. `grim` captures the output or a direct region;
no compositing or retouching is used. The Settings capture places its entire
1400×880 window above the dock and opens the Bar page using actual keyboard input.
Only its stock compositor focus ring and border are disabled for the capture;
the actual Settings component renders and clips its theme-shaped corners.

On this machine the fixed-size X11 path needs a separate Quickshell build whose
DMA-BUF handler requests `get_default_feedback` only with protocol v4 or newer.
Use `--quickshell /path/to/test/build`; no installed package needs changing.
Normal runtime acceptance uses the ordinary installed executable on nested
Wayland. Capture provenance belongs in `screenshots/README.md`.

## Live Hyperion appearance

```sh
TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/retained \
  python3 subshells/python/tests/appearance_check.py --ryoku-root /path/to/hyperion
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
