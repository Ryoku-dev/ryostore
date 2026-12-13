# Port a desktop to Hyperion

A port translates an upstream desktop into Ryoku's hosts and shared services.
Keep its recognisable layout and interactions while adopting the reader's live
style and colours. Moving a directory and making its imports compile is only
the start.

## 1. Inventory the source

Record the upstream URL, exact commit, licence, notices and local patches. Draw
a small dependency map before moving files: entry roots, windows/layers, bar,
dock, launcher, widgets, notifications, OSD, settings owners, subprocesses,
network clients and assets. Identify genuinely shared controls and service
singletons. Count real features; do not invent a dock to fill a metadata slot.

Classify each file as part of one entry, shared support, payload, test fixture or
dead upstream code. Trace startup paths from every root. Remove unused vendored
app clients, installers, compositor adapters, presets and duplicate pollers.
Do not preserve old features as commented code.

Scaffold the item with `python3 tools/new.py subshell <id> --upstream owner/repo
--revision <commit>` so it starts with the upstream URL and a schema-2
`data/upstream/integration.json` pinned to that commit. Keep the upstream
`LICENSE` and `NOTICE` unchanged and credit the upstream in README.

## 2. Establish independent roots

Create `qml/components/bar/<id>/Main.qml`, `qml/extras/` for full-desktop
features, and one `qml/components/<kind>/<id>/Main.qml` folder for each part
that works on its own: dock, launcher, OSD, notification card, control menu,
clipboard, wallpaper picker, cheatsheet, overview, power menu, recording
indicator, polkit prompt or lock screen, but only where the upstream really has
that part. A desktop widget set uses `qml/components/desktopWidgets/<id>/Widget.qml`
with its roster beside it. The build turns each folder into a contribution
([items.md](items.md#component-folders)). Upstream
colour schemes, style presets and data-defined settings become `colorscheme`,
`preset` and `settings` files under `data/`. Move helpers shared between roots
into focused folders. For a large upstream module, preserve its useful internal
structure behind these roots and explain that map in README.

Each root must construct successfully with only its documented injected
properties. A singleton must not require the bar to exist to supply a palette,
monitor, model or settings object. Register demand when the owning root loads,
release it on destruction, and stop hidden animations/pollers. Exercise unloading
with a popup open; dangling bindings often appear only then.

Use `subshell` for full-desktop identity and `barStyle` for independent bar
selection. Preserve stable public item and contribution IDs where possible.
Move old private settings safely; changing a folder name does not authorize
replacing the user's preferences. [modular-subshells.md](modular-subshells.md)
explains ownership, presets and atomic no-clobber migration.

## 3. Replace platform dependencies

| Upstream dependency | Hyperion integration |
|---|---|
| Compositor sockets, CLIs or imported compositor services | `Ryoku.Ui.Singletons.Wm` capabilities, data and actions |
| Embedded launcher opened by a bar button | `ShellState.requestSurface("launcher", monitorName)` |
| Raw application command execution | `AppLaunch.run(desktopEntry)` |
| Separate network/audio/weather/telemetry pollers | the corresponding `shell.services` singleton |
| Independent FFT recorder/decoder | shared `AudioBars` demand, released on unload |
| Copied compositor shortcut wrapper | public `shell.barkit.CustomShortcut` |
| An IPC target Ryoku also answers (`shell`, `phone`, `kit`, ...) or a `GlobalShortcut` with appid `ryoku` | the item id as target prefix (`<id>-phone`) and Quickshell's default appid |
| Fixed colour/radius theme | public `Theme` roles and `StyleRect` logical cuts |
| Private Ask/assistant application copy | the canonical `ShellState` Ask handoff |
| Installer or patches to the Ryoku checkout | a declared dependency or a reviewed generic platform API |

Read the actual shared API before changing calls. Imports should be qualified
when local types might shadow platform names. A compositor capability that is
absent needs a useful fallback or disabled action with a clear reason. Declare
an exclusive compositor requirement only when the feature genuinely needs it.
No component branches on compositor names.

If an interface is missing, implement one reusable platform primitive and test
it at the seam. Never add a core `if itemId == ...` branch or duplicate a style
adapter in every package. Keep the item source in RyoStore.

## 4. Integrate the four styles

Preserve authored sizing and font tokens alongside the shared styles. Users can
choose **Subshell design** in Settings > Appearance > Style without changing
their palette. `StyleRect` follows the shared `theme.subshellDesign` preference;
`Theme.designRadius(authored, shared)` and `Theme.designFont(authored)` select
the right tokens. Original mode restores geometry and typography, while colours
remain public Theme roles. Test live `system`/`original` changes as well as the
four application styles. See [the appearance contract](modular-subshells.md#follow-hyperions-appearance-live).

Ordinary panels, cards, buttons and clipped content follow `StyleRect` or direct
canonical Lithic controls. Preserve intentional circles, tracks, SDF/morph
geometry, application art and media content as geometry/content. Text reads
surface/ink role pairs; outline colours belong to borders. Use shared typography
and motion settings. Remove item-specific style/colour controls.

Verify Lithic, Material, Adwaita and Fluent with live settings changes. Test light
and dark, signature and wallpaper palettes, high contrast and tint. The core
`tests/ui/shell-style-check.py` exercises the shared bridge; each item still
needs a native check for its own surfaces and bindings.

## 5. Validate source and real packaging

```sh
python3 tools/build.py subshells/my-desktop
python3 tools/test.py subshells/my-desktop
python3 -m unittest discover -s tests -p 'test_*.py'
```

Use the correct category for a bar-only design. Resolve every stale allowlist
entry: the gate intentionally fails when an exception no longer matches code.
A reviewed always-visible clock may have a reason; a hidden popup's repeating
poller should be fixed rather than allowlisted.

Then exercise the actual generated package in a private HOME/XDG environment:
install while inactive, inspect its receipt, prepare just a selected component,
apply its full preset where one exists, switch to a foreign component, remove it
and inspect fallback. Confirm unrelated preferences survive and local payload
modifications are not overwritten. Existing item `tests/install_check.py` files
show this pattern; inspect their `--help` before invoking. A paused-download test
may unpause only a scratch registry; never edit the public gate to make a test
pass.

## 6. Run a native acceptance matrix

Use the shared `tools/ryostore_tools/desktop.py` private compositor harness. It
strips host control/audio sockets, creates separate HOME/XDG state, runs a
private bus and stages the checkout Ui/Lithic modules and fonts. Derive a focused
harness for a feature requiring an extra native protocol. Do not point it at the
owner's live socket or deploy files into their home.

Record a result for each: bar alone; each dock/launcher alone; extras alone;
full preset; foreign launcher routing; mixed components; open→hide→unload; popup
unload; two monitors; settings persistence; selection/removal fallback; four live
styles. Check both layer counts and data/telemetry/spectrum demand return to
baseline. Real typing/search and keyboard dismissal should be tested, not only
a boolean called `shown`.

## 7. Capture, document, release

Follow [showcases.md](showcases.md) for genuine images. README must show the
folder tree, supplied parts, setting paths/migrations, dependencies, checks and
remaining limitations. Include attribution and a future upstream update path.

A native test is distinct from hardware integration and resource measurement.
Keep unfinished candidates paused. Run the lab measurement against the final
version and `python3 tools/build.py --check` before release. The maintainer and
owner decide acceptance; an image never stands in for that decision.

## 8. Maintain upstream and shortcuts

Follow [upstream maintenance](upstream-maintenance.md) for explicit source maps,
protected Ryoku adapters, contributor credit and rolling update PRs. Inventory
every upstream/local shortcut, port its real command or explain its exclusion,
and generate `data/KEYBINDINGS.md`. Preserve the Ryoku-owned wallpaper, clipboard,
control-menu and Hub actions and all user remaps. A new or changed binding needs
an announcement and native verification; do not call an unported definition a
working shortcut just because it is present in an inventory.
