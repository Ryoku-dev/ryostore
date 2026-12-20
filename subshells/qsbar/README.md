# QS Bar

Based on Quickshell Rise by HANCORE-linux (https://github.com/HANCORE-linux/quickshell-dots).

QS Bar is Ryoku's port of [Quickshell Rise](https://github.com/HANCORE-linux/quickshell-dots) by HANCORE-linux. It keeps the upstream bar forms, widgets, panels, settings window, and draggable layout while using Ryoku's compositor-neutral services, palette, shell settings, and plugin host.

The item loads only while `barStyle` is `qsbar`. Its entry point is `qml/components/bar/qsbar/Main.qml`; `frameHost = "primary"` makes Ryoku host it once, on the primary output, and the scene creates one bar per output.

It is also the bar that hosts `topbarGlyph` plugins (`qml/BarPlugins.qml` finds them, `qml/BarSlot.qml` draws them), which is why the Hacker profile installs it.

## Where things are

| Path | What it is |
|---|---|
| `qml/components/bar/qsbar/Main.qml` | Entry point Ryoku loads. |
| `qml/VariantRoot.qml` | One bar per output, panels, the settings window. |
| `qml/Theme.qml` | Live settings, layout, and every write to `shell.json`. |
| `qml/core/widgets.json` | Built-in widget catalogue: ids, visibility keys, settings rows. |
| `qml/core/SettingsIpc.qml` | The `qsbar` IPC target. |
| `qml/core/SettingsRules.js` | Layout placement and value checks the IPC target uses. |
| `qml/core/IpcRouter.qml` | Runtime IPC targets (`theme`, `picker`, `layout`, `reactor`, `lifecycle`, `ryoku.system-update`). |
| `qml/controlcenter/` | QS Bar Settings window. |
| `tests/size-probe.sh` | Offscreen size probe for the bar scale; skipped without `qs` and a Ryoku checkout. |

## Settings

Open the settings window through the item IPC target:

```sh
qs -c shell ipc call qsbar settings ""
```

Pass `close` to close it, or a route such as `bars`, `identity`, `layout`, `widgets`, `dock`, or `community` to open that page. The Hub uses the same call (`[shell.settings]` in `item.toml`).

QS Bar reads its namespace from `shell.json` through `shell.services.Config`. Every write goes through the daemon's `settings.patch` call; bar plugin placement goes through `ryoku-plugins-place`. The item never writes `shell.json` directly. Volume boost is shared platform policy at `audio.boost`; `audioBoost` remains the widget setting name. The 12-hour clock setting writes the shared `general.clock_format_24_h`.

The bar reports its live `top` or `bottom` edge through `Shells.activeBarEdge`, so Ryoku's dock can take the other edge.

The update widget follows the system's update notification choice. It labels Ryoku commits separately from system packages; clicking a system-package notification opens Updates for review without starting an update.

With `qsbar.isolateMonitors` on (Settings > Identity > Isolate, or `qs -c shell ipc call qsbar set workspaces isolateMonitors true`), each bar shows only the workspaces on its own output, resolves a click to that output's workspace by id, and dims its active marker to 72% while another output holds focus; the workspace popup filters the same way. `qml/modules/WorkspaceIsolation.js` holds the rules and `tests/WorkspaceIsolation.test.mjs` covers them.

## IPC

The `qsbar` target exists only while QS Bar is the active bar style. All calls use `qs -c shell ipc call qsbar <function> [arguments...]`, and every argument must be passed (use `""` for an empty one). Writes return `ok` or `err qsbar: <reason>`; a write made before the bar has loaded its settings returns `err qsbar: settings not ready`. Reads return JSON.

| Former `ryoku-shell bar` verb | QS Bar IPC call | Arguments and result |
|---|---|---|
| `list [--json]` | `list` | Every placeable widget in bar order: `[{id,label,kind,section,index,shown}]`. Bar plugins that are installed but off keep their slot and show `shown: false`. |
| `catalog [--json]` | `catalog` | Built-in widgets from `qml/core/widgets.json` plus installed `topbarGlyph` plugins, with their settings rows. |
| `move <id> --section <s> [--index n \| --before id \| --after id]` | `move <id> <left\|center\|right> <placement>` | Placement is `""` to append, a 0-based index (clamped), `before:<id>`, or `after:<id>`. |
| `show <id>` | `show <id>` | Shows a built-in widget, or enables a bar plugin on the bar. |
| `hide <id>` | `hide <id>` | Hides a built-in widget, or disables a bar plugin. |
| `set <id> <key> <value>` | `set <id> <key> <value>` | Checks the value against the widget's settings row in `widgets.json` (choice, toggle, multi as comma list, int, text) or the plugin's manifest setting (toggle, choice, slider, int, free text), then writes it. |
| `position <top\|bottom>` | `position <top\|bottom>` | Sets the bar edge. |
| `form <form>` | `form <full\|fit\|dock\|notch\|islands>` | Sets the bar form. |
| `defaults` | `defaults` | Restores the shipped layout and widget visibility. |
| `settings [route]` | `settings <route>` | `""` opens the default page, a route opens that page, `close` closes the window. |

`launcher`, `workspaces`, and `clock` have no visibility key, so `show`, `hide`, and `visibility` refuse them.

Layout helpers:

- `layout` returns the live `{version,left,center,right}` document.
- `layoutMove <id> <section> <placement>` is `move`.
- `layoutAdd <id> <section> <placement>` shows or enables a widget, then places it.
- `layoutRemove <id>` is `hide`.
- `visibility <id> <on|off>` is `show` or `hide` from a boolean.

`ryoku-shell dock ...` is not part of this item: it edits Ryoku's own dock and stays in Ryoku.

Examples:

```sh
qs -c shell ipc call qsbar move cpu left after:status
qs -c shell ipc call qsbar set volume audioBoost on
qs -c shell ipc call qsbar set ai aiTools claude,codex
qs -c shell ipc call qsbar position bottom
qs -c shell ipc call qsbar form islands
qs -c shell ipc call qsbar defaults
```

## Updating the port

The runtime under `qml/` came from Ryoku's maintained Quickshell Rise port. Update it from the pinned Ryoku source tree, preserve the MIT license, and keep platform integrations behind the documented `shell.services`, `Ryoku.Ui`, `Ryoku.Ui.Singletons`, `Ryoku.PluginKit`, and stage-frame contracts. Relative imports must stay inside this item.

## License

Quickshell Rise is copyright 2026 HANCORE-linux and released under the MIT License. Ryoku's modifications keep that license in `LICENSE`.

## Hyperion v2 components

`qml/components/bar/qsbar/Main.qml` owns the bar host. `VariantRoot.qml`, `BarSlot.qml`, `core/`, `modules/`, `panels/` and `controlcenter/` implement its layouts, widgets and popouts. The form called Dock is a bar form; the universal app dock remains a separate platform selection.

Each part is selectable on its own:

| Kind | Id | Entry |
|---|---|---|
| bar | `qsbar` | `qml/components/bar/qsbar/Main.qml` |
| wallpaperPicker | `qsbar-picker` (QS Bar Picker) | `qml/components/wallpaperPicker/qsbar-picker/Main.qml` |
| preset | `qsbar-default` | `data/presets/qsbar-default.json` |

Desktop > Subshells > QS Bar applies `qsbar-default`: the bar with its image
picker as the wallpaper picker. Selecting only the bar changes only `barStyle`.

The image picker (`panels/ImageCarouselPanel.qml`, `ImageCarouselHearthstone.qml`,
`ImageCarouselCarousel.qml`) is the wallpaper picker part, in the style the
settings window chooses (`qsbar.pickerStyle`). `panels/PickerRoot.qml` gives the
panels the fields they read from the bar's Theme, from the same `qsbar`
settings and Ryoku palette, so the picker runs without the bar. Super+W reaches
it through Ryogami's hand-off to `ryoku-shell wallpaper-picker`. The bar's
wallpaper button and the `picker` IPC calls (`wallpaper`, `theme`) go through
the same route, so whichever wallpaper picker is selected answers; the mode they
ask for reaches qsbar's own picker through `core/PickerRequest.qml`. A pick goes
to Ryogami. The screenshot and video browsers stay bar popups.

In **QS Bar Settings → Identity → Mark**, choose what clicking the logo opens.
**Search** uses your selected app launcher and is the default. You can also
choose **QS Bar Settings** or **Ryoku Hub**. To get back to the choice from
a terminal, run `ryoku-shell ipc call qsbar settings identity`.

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
  --item-root subshells/qsbar --wallpaper /path/to/wallpaper.png \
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
version in the Hyperion lab on 2026-12-01 (`measurements/qsbar.json`).

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/qsbar
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

HANCORE-linux, Quickshell Rise / quickshell-dots (MIT); Ryoku integration by Ryoku Team.

This item shares the `subshells/` catalogue with full presets: its bar and
image picker are each selectable, and `qsbar-default` applies them together.
Capture ledgers retain the paths, hashes and timestamps from the original
native runs before the folder move; the images were not recaptured.
