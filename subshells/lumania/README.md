# Lumania

Based on Lumania Shell by rover (https://github.com/rover-001/lumania-shell).

A thin frame around the screen with seven notches hung on it, ported from
[Lumania Shell](https://github.com/rover-001/lumania-shell) by rover.

| Where | Notch | What it does |
| --- | --- | --- |
| Top centre | Island | Clock, now-playing media with cover art and controls, the newest notification |
| Top left | Power | Lock, log out, suspend, restart, power off |
| Top right | Tray | System tray icons with their menus |
| Left edge | Workspaces | Workspace rail, one row per workspace |
| Bottom right | Control centre | Wi-Fi, Bluetooth, volume, brightness, battery, power profile, night light, focus |
| Bottom centre | Wallpapers | The ryogami filmstrip; click a thumb to apply it |
| Bottom left | Search | Opens the app launcher; right-click opens settings |

The notches stay out of the way until you need them: they slide under the frame
while a window is open and lift when the corner is touched.

## Settings

Right-click the bottom-left lip to open the settings panel. It edits the frame
thickness, the corner radius, the island width, how many wallpaper thumbs the
filmstrip shows, and whether motion is reduced. Everything lands in
`~/.config/ryoku/barstyle-lumania.json` and applies at once.

The accent is not editable here: it reads Ryoku's wallpaper palette, so it
retints whenever matugen does. Ryoku owns everything else: the displays, the
wallpaper, the theme, network and power.

## Notes

- The wallpaper filmstrip reads the ryogami index and applies with
  `ryogami wallpaper set`, so it never touches the wallpaper directly.
- Notifications come from the shell's resident server. The style can draw the
  newest notification in its island without starting another server.
- The bottom-left lip opens Ryoku's platform launcher.

## Hyperion v2 components

`qml/components/bar/lumania/Main.qml` owns the frame and the notches that belong to it: island, tray, workspaces, control centre, search and settings. `components/` (FrameCorner, FluidSpring), `island/`, `power/`, `tray/`, `workspaces/`, `control/`, `wallpaper/`, `search/` and `settings/` each implement one frame feature; `shared/FrameScreen.qml` holds the per-output facts the frame and both selectable notches read from the `Wm` facade. `GlobalState.qml` preserves frame geometry settings. The unused preview-only dock prototype was removed: it had no runtime host and referenced configuration fields the frame did not supply.

Each part is selectable on its own:

| Kind | Id | Entry |
|---|---|---|
| bar | `lumania` | `qml/components/bar/lumania/Main.qml` |
| powerMenu | `lumania-power` (Lumania Power Notch) | `qml/components/powerMenu/lumania-power/Main.qml` |
| wallpaperPicker | `lumania-wallpapers` (Lumania Filmstrip) | `qml/components/wallpaperPicker/lumania-wallpapers/Main.qml` |
| preset | `lumania-default` | `data/presets/lumania-default.json` |

Desktop > Subshells > Lumania applies `lumania-default`: the frame, the power
notch and the filmstrip together, which is the upstream desktop. Selecting only
the bar changes only `barStyle`; the frame then has no power notch or filmstrip,
and Ryoku's power menu and wallpaper picker answer their routes.

The power notch and the filmstrip each hang from every output while they are
selected, in their upstream place and with the frame's settings, whichever bar
is active. They tuck under the edge while windows are open and lift on hover.
`ryoku-shell power` raises the power notch on the focused output and gives it
the keyboard until an action runs or Escape closes it. Super+W opens the
filmstrip pinned; a pick goes to Ryogami.

Launcher buttons request Ryoku's selected launcher through `ShellState`; this
item never creates a sibling dock or launcher as a side effect. There is no
extra Scene.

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
  --item-root subshells/lumania --wallpaper /path/to/wallpaper.png \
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
version in the Hyperion lab on 2026-12-01 (`measurements/lumania.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/lumania
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

rover / rover-001, lumania-shell (MIT), with the original Store contribution by dodo986.

This item shares the `subshells/` catalogue with full presets: its frame, power
notch and filmstrip are each selectable, and `lumania-default` applies them
together. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured,
so the frame captures still show the power notch and filmstrip drawn by the
frame itself.
