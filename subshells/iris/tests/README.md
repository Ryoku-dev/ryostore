# Shima 2.34.0 verification

Run from the catalogue checkout. Keep scratch outside the repositories:

```sh
export TMPDIR="$HOME/.cache/ryoku-hyperion-catalogue/shima-nomarchy"
mkdir -p "$TMPDIR"
export PYTHONDONTWRITEBYTECODE=1
python3 tools/test.py subshells/iris
python3 subshells/iris/tests/install_check.py \
  --ryoku-root /path/to/hyperion --ryostore /path/to/built/ryostore
```

The item suite covers public IDs, distinct full/bar entries, policy boundaries,
selected-launcher routing, icon fallback, standalone dock backing, safe private
migration, weather and the unchanged optional runtime pin. The optional archive
installation test needs its pinned archive; an absent archive is reported as a
skip. This task did not download or certify that legacy runtime.

Migration covers generic legacy roots and Qt's former application-specific
state root. Every native mode verifies the actual QML reader resolves the same
canonical XDG paths and copies a file seeded only in that old Qt state root.

`install_check.py` builds a private catalogue mirror with the actual catalogue
validator and this item's existing reviewed exceptions. It never writes shared
manifests or registries. It tests hashed packing, inactive storage, launcher-only
preparation, bar/full ownership, the complete preset, another bar and removal
with unrelated selections/settings preserved. Its result names a verified
`payload` directory. Rebuild after every item-file change, including media,
docs and tests, before claiming final packed verification.

```sh
python3 subshells/iris/tests/native_check.py \
  --ryoku-root /path/to/hyperion --output "$TMPDIR/native-iris"
```

Optional mode names are `styles`, `bar`, `bar-settings`, `dock`, `launcher`,
`extras`, `full`, `routing`, `mixed`, `switch`, `widgets`. `--item-root PAYLOAD`
loads the actual unpacked/verified files. Native checks use installed stock `qs`
on fresh private niri sessions with a fixed 1280×800 virtual X11 screen, using
the shared Desktop geometry API. `routing` and `mixed` load the actual generic
platform launcher controller with private selections/indexes; the other cases
exercise the actual contribution interface and native keyboard input. A bar
switch leaves full extras and the open launcher alive. Final checks require no
item layer surfaces, released runtime references, and all Quickshell helper
processes exiting. The widget sweep instantiates all 22 actual roster entries,
checks independent World Clock offsets and verifies its users release.

`bar-settings` checks native output pixels for the title, navigation and four
body labels on first open and reopen in every live design. This catches the
prewarmed morph's missing masked text, which had valid scene geometry and no
QML error. The morph now builds its warm frame before enabling canonical shape
clipping. Normal native text rendering remains in use. The helper observes the
actual morph through its existing motion
meter, waits for its public settled state and exact final progress, then waits
for that window's `frameSwapped` acknowledgement queued back to the GUI thread.
It checks the first native buffer after this presentation boundary. There are
no image-content retries; a failing PPM is retained for diagnosis.

`styles` writes real private `shell.json` / `matugen.json` preferences through
all four designs and both dark/light modes. It waits for source Theme watchers,
checks item ink/paper roles, legacy-kit roles, actual hosted widget accents and
nonzero logical cut tokens, and records the observed states. It injects a
conflicting legacy palette to check that only terminal data swatches load;
canonical UI roles and mode remain authoritative. It does not set a design
property directly.

`private_desktop.py` derives from the catalogue's existing Desktop and Imi
capture harness. Source Ui, Lithic and the canonical font library are staged by
the shared helper ahead of installed compiled modules. File reads are enabled
as in production. The shared Desktop and Imi helpers own the base and nested
runtime aliases. This item adds no socket workaround. Actual homes, sockets,
caches and files remain below TMPDIR.

The private session bus has no activation and the host audio/control sockets
and system bus are unavailable. The existing Wayland display only hosts the
nested compositor window. The WM snapshot is test input, not full daemon or
physical hardware certification. Expected missing-system-bus/PipeWire messages
are distinct from rejected QML reference/type/binding errors. Stock qs on this
machine reports a Qt build/runtime patch-version warning; no package was changed.

```sh
python3 subshells/iris/tests/native_check.py \
  --ryoku-root /path/to/hyperion --capture \
  --wallpaper subshells/python/tests/capture-wallpaper.png \
  --output "$TMPDIR/capture-iris" bar dock launcher extras full widgets
```

Capture uses a real private Hyprland output at 1920x1080 with stock Quickshell.
`grim` captures the whole output and direct component regions. Every standalone
case loads only that contribution; full scenes compose separate entries. The
notification scene sends a real notification on the private bus. Compact dock
uses the actual dock-size setting; widgets are real widget instances. No image
is generated, composited or retouched after rendering. See the screenshot
ledger for file hashes, source hashes and the backdrop's separate provenance.

Hardware controls, multiple physical outputs and owner testing remain open. The
item was measured at its current version in the Hyperion lab on 2026-12-01 and
downloads are open to Hyperion testers.
