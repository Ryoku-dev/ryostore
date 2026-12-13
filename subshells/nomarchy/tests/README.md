# Nomarchy 1.1.0 verification

From the catalogue checkout:

```sh
export TMPDIR="$HOME/.cache/ryoku-hyperion-catalogue/shima-nomarchy"
mkdir -p "$TMPDIR"
export PYTHONDONTWRITEBYTECODE=1
python3 tools/test.py subshells/nomarchy
python3 subshells/nomarchy/tests/install_check.py \
  --ryoku-root /path/to/hyperion --ryostore /path/to/built/ryostore
```

The contract suite checks separate bar/full/launcher entries, full-only policy
ownership, selected-launcher routing and the live network-signal regression.
Migration tests prove canonical files win and missing legacy children/state are
copied. Existing host-seam/lifecycle tests remain, including independent
`activate --prepare` without global command aliases.

The install test builds a private catalogue mirror with real validation and the
existing reviewed exceptions. It does not write shared generated files. It
verifies actual hashed packing, launcher-only preparation, bar/full ownership,
preset composition with the dock preserved, another bar and removal with
unrelated settings preserved. Its result identifies a verified payload. Rebuild
after every item-file change, including docs/tests/media, before final checks.

```sh
python3 subshells/nomarchy/tests/native_check.py \
  --ryoku-root /path/to/hyperion --output "$TMPDIR/native-nomarchy"
```

Modes: `styles`, `bar`, `bar-settings`, `launcher`, `extras`, `full`, `routing`,
`mixed`, `switch`. `--item-root PAYLOAD` loads verified installed files. Real
stock Quickshell runs in a new private niri session per case. The tests inspect
native layers, keyboard input, hide/reopen, selected-launcher requests, full
composition, a different actual launcher, bar replacement while the launcher
is open, destruction of the shared host and helper-process exit. The generic
routing modes load the actual platform Launcher.qml with private selection
files and an installed-items index.

`styles` writes private theme preferences and waits for the actual file watchers
across all four designs and dark/light modes. It records source Theme roles,
item ink/paper and nonzero logical cuts. It never substitutes a property-only
style probe for file preference verification.

The derived `private_desktop.py` reuses `tools/ryostore_tools/desktop.py` and the
existing Imi capture harness. The shared helper stages source Ryoku/Ui, Lithic
and canonical fonts before installed compiled modules; file reads match the
production pragma. The shared Desktop and Imi helpers own base and nested runtime
aliases; this item adds no socket workaround. Real files stay under TMPDIR. The isolated D-Bus session has no activation. Host
control/audio sockets and the system bus are unavailable; missing hardware
messages are expected. Reference/type/binding errors fail the run. WM state is
an isolated snapshot, not daemon or hardware certification. Stock qs reports a
Qt patch-version build/runtime warning here; no package was installed or changed.

```sh
python3 subshells/nomarchy/tests/native_check.py \
  --ryoku-root /path/to/hyperion --capture \
  --wallpaper subshells/python/tests/capture-wallpaper.png \
  --output "$TMPDIR/capture-nomarchy" bar launcher extras full
```

Media uses a real private Hyprland output at 1920x1080 and stock Quickshell.
Whole-output images and direct regions come from `grim`. The bar opens its real
audio/calendar panels; the independent menu navigates Apps and receives native
search input; full scenes show the composed desktop/settings. Extras receive a
real notification on the private bus and the OSD's normal summon request. No
UI pixels are generated, composited or retouched. Screenshot/source hashes,
commands and wallpaper provenance are in the capture ledger.

Physical devices, multiple outputs and owner validation remain open. The item
was measured at its current version in the Hyperion lab on 2026-12-01 and
downloads are open to Hyperion testers.
