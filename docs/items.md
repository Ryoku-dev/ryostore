# Item metadata

Every item has one hand-written `item.toml`. Start it with `#:schema ../../schema/item.schema.json` so Taplo and Even Better TOML complete fields from [`schema/item.schema.json`](../schema/item.schema.json).

After any change run `python3 tools/build.py subshells/<id>`. It validates the item and writes its `manifest.json` and the category's `registry.json`; never edit either by hand. `python3 tools/build.py --check` validates every item and fails when a generated file is stale. Errors name the file and the field or line, for example `subshells/chroma/item.toml:shell.owns: ...` or `subshells/chroma/qml/Scene.qml:4: ...`.

## Folder layout

The top level of a subshell may contain only:

| Entry | Holds |
|---|---|
| `item.toml` | metadata (this page) |
| `README.md` | what it is, credits, how it is updated from upstream |
| `LICENSE`, `NOTICE`, `PROVENANCE.txt` | licence and upstream credit |
| `preview.webp` | the Store image, a real 1920x1080 WebP capture |
| `screenshots/` | extra images listed in `screenshots` |
| `qml/` | everything the shell loads; the Scene and contribution entries, including `qml/components/<kind>/<id>/` folders |
| `bin/` | scripts Ryoku runs (`[lifecycle]`, `[runtime]`) |
| `data/` | every other payload the item's scripts or QML read: configs, themes, patches, fonts, and the `preset`, `colorscheme` and `settings` files |
| `adapters/` | Ryoku adapters the upstream bot lays over generated files ([upstream-maintenance.md](upstream-maintenance.md)) |
| `tests/` | item tests |
| `manifest.json` | generated |

Anything else fails the build. So do symlinks, special files, archives (zip, gzip and the like), compiled executables, private keys and tokens, `sudo`/`doas`/`su`/`pkexec` in shell scripts, more than 8192 files, a file over 256 MiB, or an item over 512 MiB. You never pack anything: after the merge a workflow makes the archive that people download.

## Common fields

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | equals the folder name; `^[a-z][a-z0-9-]{1,30}$` |
| `name` | yes | display name |
| `version` | yes | semantic version; bump it on every change |
| `summary` | yes | one line for the Store card |
| `description` | yes | text for the detail page |
| `license` | yes | SPDX id or expression |
| `authors` | yes | original creators in credit order, at least one. The registry joins them with `, ` in `author` |
| `porters` | no | people who adapted the upstream project for Ryoku. Requires `upstream`. The Store lists them separately in About |
| `tags` | yes | search and grouping labels (may be empty) |
| `upstream` | no | `https://` URL of the project the item came from |
| `repo` | new items | the author's own repo, `https://github.com/<owner>/ryoku-<subshell\|widget\|other>-<id>`; the Store's copy has to match it ([CONTRIBUTING.md](../CONTRIBUTING.md)) |
| `ryoku` | with `repo` | the Ryoku version the author last used it on, such as `2.0` |
| `[access]` | when it applies | one plain sentence for each sensitive thing the item touches, shown in the Store under the description: `keybinds`, `network`, `commands`, `browser`, `cache`, `files`, `settings`, `clipboard`, `notifications`, `microphone`, `camera`, `screen`, `location`, `passwords` |
| `[support]` | no | your own Ko-fi or Buy Me a Coffee page, for original subshells; see [Support link](#support-link) |
| `origin` | no | `ryoku-original` for work written for Ryoku, without an upstream URL. A project URL in `upstream` implies `origin = "upstream"`. The item's own `repo` alone does not establish its origin |
| `accent`, `surface` | no | `#rrggbb` Store colours; default `#7aa2f7` and `#101010` |
| `preview` | no | default `preview.webp`; must be a 1920x1080 WebP |
| `screenshots` | no | paths under `screenshots/` |
| `official` | no | default `false`. `true` marks the item Official; see [Provenance](#provenance) |
| `listed` | no | default `true`. `false` keeps the item in the repo while it waits for review: it is validated and gets a manifest, but is left out of `registry.json`, so the Store cannot list or install it. |
| `downloadPaused` | no | default `false`. `true` pauses downloads: the item stays visible in the Store but cannot be installed, and existing installs stay removable. |
| `downloadPauseReason` | with `downloadPaused` | non-empty text the Store shows while paused |

`[requires]` is optional:

| Field | Meaning |
|---|---|
| `packageManagers` | editions the item runs on: `pacman`, `dnf`, `xbps`; omit for every edition |
| `windowManager` | the window manager the item is written for, by its Ryoku provider name (`hyprland`, `niri`, `wayfire`); omit for any. It limits the whole item: the Store does not offer it on another compositor. Required when the item calls that compositor directly ([review.md](review.md#behaviour-checks)), unless only some parts do; gate those parts instead ([Compositor gates on parts](#compositor-gates-on-parts)) |
| `reason` | shown when a gate blocks |
| `qmlModules` | QML modules a fresh Ryoku does not have and the item works without, for example `QtPositioning`; never `qs`. Nothing installs them. Only a file that a `Loader` or `Qt.createComponent` opens by name may import one ([shells.md](shells.md#imports)) |

`[[fonts]]` (optional, repeatable) declares a font family Ryoku installs for the user
with the item, so the fonts a preset's `system` block names resolve:

```toml
[[fonts]]
family = "Roboto Condensed"                     # the family fc-match resolves once installed
files = ["data/fonts/RobotoCondensed-wght.ttf"]  # .ttf or .otf item files
license = "OFL-1.1"                             # OFL-1.1, Apache-2.0 or MIT
licenseFile = "data/fonts/OFL-RobotoCondensed.txt"
```

The build checks that every file is a real TrueType or OpenType font, that the
licence file exists, and that `NOTICE` or `PROVENANCE.txt` names the family and its
licence file; record each file's source and checksum in `PROVENANCE.txt`. The font
and licence files install with the `bar` and `desktop` parts, like a
`settingsWindow`, because applying a preset's theme needs the bar; a part installed
alone (a colour scheme, a widget set) carries none. The manifest carries the rows as
`shell.fonts`. Ryoku copies the files present to
`~/.local/share/fonts/ryostore/<item>/`, refreshes fontconfig, and removes them with
the item; a family whose files are not installed is skipped with a note. Ship only
the weights the item needs; a variable font covers every weight in one file.

## Shell fields

All items require `[shell]`:

| Field | Meaning |
|---|---|
| `entry` | the Scene, under `qml/` (normally `qml/Scene.qml`) |
| `barEntry` | optional separate bar entry under `qml/`; then `entry` contains only full-subshell extras |
| `subshellOwns` | optional owned surfaces belonging to full-subshell extras; requires `barEntry` |
| `settingsWindow` | optional: the item's own settings window, a QML root under `qml/` that Super+. opens while the item is the active subshell; separate from `entry` and `barEntry`. It installs with the bar and the full desktop. See [shells.md](shells.md#settings) |
| `componentsOnly` | `true` when the package supplies independent components without a full desktop preset. With `standaloneBar` its bar is `entry`; without it there is no `entry`, as for a widget on its own. Excludes `barEntry`, `subshellOwns`, `preset` and subshell-only settings |
| `standaloneBar` | opt into Appearance > Bar after the bar works independently |
| `barWindowManager`, `barPaths` | optional compositor gate on the bar and `entry` (the full desktop), with the files only they reach; see [Compositor gates on parts](#compositor-gates-on-parts) |
| `sharedCompositorPaths` | optional globs for files gated and ungated parts both load, whose calls of a gated compositor do nothing elsewhere; see [Compositor gates on parts](#compositor-gates-on-parts) |
| `barInclude`, `barExclude` | optional globs for files the bar needs that the build cannot see from its entry, and for files the bar's code names but never loads; see [Parts](#parts) |
| `shared` | optional globs for files every part needs (fonts, sounds, icons); they install with any part; see [Parts](#parts) |
| `desktopOnly` | optional globs for files only the full desktop loads, which parts' string literals name without loading them; see [Parts](#parts) |
| `preset` | optional legacy table selecting this item's declared `dock` and `launcher` contribution ids when the full subshell is applied. New items use a `default` preset instead (below); Ryoku still reads this table |
| `frameHost` | `each`: one Scene per monitor; `primary`: one Scene on the primary output |
| `owns` | surfaces the item draws itself while active: `notifications` (banners), `notificationSound`, `osd`, `polkit`, `dock`, `widgets`, `cheatsheet` (shortcuts sheet), `windowClose`, `recording` (the recording indicator) ([shells.md](shells.md#surfaces-an-item-owns) explains each) |
| `modules` | module roots under `qml/` exposed while in use; each needs `qml/<module>/qmldir`; never `qs`. Each is linked as `store/qml/<module>`, so list every folder a module file reaches with `..` too, or import it by URI ([shells.md](shells.md#relative-imports-inside-a-module)) |

`[shell.ownsSetting]` is optional: it maps an owned surface to a dotted `shell.json` key (`notifications = "python.general.notifications"`), and the ownership lapses while that key is `false`. Every surface in it must be in `owns` or `subshellOwns`; every key matches `^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$`. The manifest carries it as `shell.ownsSetting`.

`[shell.env]` is optional: environment variables set while the item is active ([shells.md](shells.md#environment)). Keys match `^[A-Z][A-Z0-9_]*$` and may not be `PATH`, `HOME`, `USER`, `SHELL`, `LANG`, `DISPLAY` or start with `LC_`, `LD_`, `XDG_`, `QT_`, `QML`, `WAYLAND_`, `DBUS_`, `RYOKU_`, `MALLOC_`. Values are strings; the only `$` references allowed are `$HOME`, `$XDG_DATA_HOME`, `$XDG_STATE_HOME`, `$XDG_CONFIG_HOME`, `$XDG_CACHE_HOME` and `$RYOKU_ITEM_DIR` (no `${...}` form). The manifest carries it as `shell.env`, `{}` when absent.

`[shell.settings]` is optional: `ipc` and `call` (set together), `args`, optional boolean `requiresSubshell`, and the empty legacy `hubEditor` compatibility field. Set `requiresSubshell = true` when the handler belongs to the full extras entry, so Hub offers it only while that subshell is selected. See [shells.md](shells.md#settings).

`[lifecycle]` (`activate`, `deactivate`, `palette`) and `[runtime]` (`check`, `install`, `start`) name executable scripts under `bin/`.

## Contributions

A contribution is one part Ryoku can select on its own. Its kind is one of the
ids in [`tools/platform.json`](../tools/platform.json) `kinds`, which mirrors
Ryoku's `components.json`; a test in each repo keeps the two equal. The
contracts for each kind are in [shells.md](shells.md#contributions).

| Kind | Family | Ryoku selects it with |
|---|---|---|
| `dock` | surface | `shell.json` `dock.design` |
| `launcher` | controller | `launcher.json` `variant` |
| `desktopWidgets` | widgets | `shell.json` `<prefix>Enabled` per widget |
| `osd`, `notification`, `sidebar`, `recording`, `polkit` | surface | `shell.json` `designs.<kind>` |
| `clipboard`, `wallpaperPicker`, `cheatsheet`, `overview`, `powerMenu` | controller | `shell.json` `designs.<kind>` |
| `lockscreen` | lock | `shell.json` `designs.lockscreen` |
| `preset`, `colorscheme`, `settings` | data | nothing; Hub applies, installs or renders them |

The bar is not a contribution: it is `[shell] entry` or `barEntry` with
`standaloneBar = true`, selected by the item id.

Declare a contribution as an array of tables, `[[provides.<kind>]]`:

| Field | Kinds | Meaning |
|---|---|---|
| `id` | all | the selection value; the item id pattern, unique per kind across the whole store |
| `name` | all except `desktopWidgets` (optional there) | display name |
| `entry` | surface, controller, lock; `settings` as an embedded page | QML root under `qml/` |
| `file` | data | JSON file under `data/` |
| `description` | all | optional text |
| `preview` | surface, controller, lock | optional visual-only QML under `qml/` |
| `screenshots` | all | optional paths under `screenshots/` |
| `options` | surface, controller, lock: a QML settings page; `desktopWidgets`: a folder | optional, under `qml/` |
| `requiresRuntime` | surface, controller, lock, `desktopWidgets` | optional `true` when the item's `[lifecycle]`, `[runtime]` and `[shell.env]` must run while this contribution is selected |
| `roster`, `widget` | `desktopWidgets` | the JSON array of widget records and the widget root under `qml/` |
| `windowManager` | all | optional; limits this part alone to one compositor, by Ryoku provider name |
| `paths` | all, with `windowManager` | optional globs for the files only this part reaches |
| `include` | all | optional globs for files this part needs that the build cannot see from its declared files ([Parts](#parts)) |
| `exclude` | all | optional globs for files this part's code names in string literals but never loads ([Parts](#parts)) |

Roster records need `id` (`^[A-Za-z][A-Za-z0-9_-]*$`), `prefix`, `label`, `kind` and `sizes`. A `prefix` is unique across the store, is never one of Ryoku's own widgets, and starts with `ii` only in `ii-p3drovfx` ([shells.md](shells.md#desktop-widgets)).

### Compositor gates on parts

When only some parts of an item call a compositor directly, gate those parts
instead of the whole item. A row with `windowManager` is unavailable in Hub and
in `shells-require` on any other compositor and never loads there; the item and
its other parts stay installable everywhere. `[shell] barWindowManager` gates the
bar (`barEntry`, or `entry` with `standaloneBar`) and the full desktop (`entry`)
the same way. `requires.windowManager` still limits the whole item, so an item
declares it or part gates, never both.

`paths` (on a row) and `barPaths` (in `[shell]`) are item-relative globs under
`qml/` or `bin/`: `*` and `?` stay within one folder, a `**` segment spans
folders, and a glob naming a folder covers every file under it. The build allows
the gate's compositor calls in the files they match. Each glob must match a file
and may not match a file an ungated part declares (its `entry`, `preview`,
`widget`, `options` or `roster`; the bar's `entry`, `barEntry` and `settingsWindow`
while the bar is ungated). Files that gated and ungated parts both load, such as a compositor
service that does nothing on another compositor, go in `[shell]
sharedCompositorPaths`; the build allows calls of every gated compositor there,
and needs at least one gated part. The manifest carries `windowManager`, `paths`,
`barWindowManager` and `barPaths`; `sharedCompositorPaths` is only checked at
build time.

```toml
[shell]
barEntry = "qml/components/bar/ii-p3drovfx/Main.qml"
barWindowManager = "hyprland"
barPaths = ["qml/components/bar/ii-p3drovfx", "qml/modules/sidebar*"]
sharedCompositorPaths = ["qml/services/Hyprland*.qml"]

[[provides.overview]]
id = "ii-p3drovfx-overview"
name = "ii overview"
entry = "qml/components/overview/ii-p3drovfx-overview/Main.qml"
windowManager = "hyprland"
paths = ["qml/components/overview/ii-p3drovfx-overview", "qml/modules/overview/**"]
```

### Parts

Ryoku installs an item whole or one part at a time, so a user can take an item's
desktop widgets or lock screen without the rest. A part key names one unit:

| Key | Part |
|---|---|
| `bar` | the bar: `[shell] barEntry`, or `entry` with `standaloneBar = true`, `[shell] settingsWindow` and the `[[fonts]]` files, with what they reach |
| `<kind>/<id>` | one contribution row, for example `desktopWidgets/tansu-widgets` or `lockscreen/oxta-lock` |
| `desktop` | the full desktop: every file in the item, `settingsWindow` included |

Keep each part's entry in its own folder so its closure stays small and easy to
read: `qml/components/<kind>/<id>/Main.qml` for a contribution
(`desktopWidgets`: `Widget.qml` with its roster beside it),
`qml/components/bar/<item id>/Main.qml` for the bar, and `qml/Scene.qml` for the
full desktop. Files the upstream mapping places stay where it puts them.

`core` comes with any part: `LICENSE`, `NOTICE`, `PROVENANCE.txt`, `README.md`,
`item.toml`, every `qmldir` under a `[shell] modules` root, the `[lifecycle]` and
`[runtime]` scripts, and the `[shell] shared` files with everything they reach.

The build works out each part's files from the files it declares (entry, preview,
options page or folder, widget, roster and the `.qml` and `.js` values of each
roster record, data file) by following what the source states:

- QML imports: relative folders and files, `.js` files, and URIs under `[shell] modules` (the module's folder);
- types a file uses by name from its own folder and every folder it imports, including names a `qmldir` maps to a file, plus the `qmldir` of each such folder and of the modules it imports; through a qualified import (`import "../bar" as Bar`) only the `Bar.Type` names it uses;
- every `singleton` a reached `qmldir` declares, because Qt compiles each composite singleton of an import with the importing file;
- `.import` lines and ES imports in JavaScript;
- string literals that resolve to an item file from the file that holds them: `Qt.resolvedUrl("../assets/bar.svg")`, `Loader { source: "Panel.qml" }`.

Platform modules and `requires.qmlModules` are outside the item. Roster record
values (`face`, `configPage`) resolve against the widget's folder, the roster's
folder, `qml/`, then any folder the part's code builds a computed path under.

A computed path is not followed. The build fails when one may load a file the
part does not hold:

- a literal folder joined with a name may load each matching file under that folder: `"../faces/" + face + ".qml"`, `` `shaders/${style}.frag.qsb` ``, `Qt.resolvedUrl("icons/" + name)`;
- a path literal, or a static piece of a template string, that resolves to no file from where it is written names one of the item files ending with its longest matching tail (its last components, down to the file name): `Directories.assets + "/icons/clock.svg"`, `payloadPath("fonts/x.ttf")`, `` `${dir}/fonts/x.ttf` ``, `"../../bin/migrate-settings"`, a registry of `"widgets/ClockConfig.qml"` names. A literal counts as a path when it has a `/` and its last part has an extension or sits under a `bin/` folder, or, without a `/`, when it is a file name of a type the build knows (`.qml`, `.js`, `.svg`, `.ttf`, `.sh`, `.py`, ...); plain words never do.

Declare those files rather than letting the build guess: `include` on the row,
`[shell] barInclude` for the bar, or `[shell] shared` for files every part uses.
Each is a list of item-relative globs under `qml/`, `bin/` or `data/` with the
`paths` syntax, and each glob must match a file. A load with no literal at all
(`Qt.createComponent(url)`) cannot be checked; it is listed below but does not
fail the build.

Some code a part loads names files the part never opens: a registry of
settings-window pages, say, or a Loader source gated on another part being
active. List them in `exclude` on the row or `[shell] barExclude` for the bar, or
in `[shell] desktopOnly` when only the full desktop loads them, with the same glob
rules. For that part a literal that resolves to one of them is not followed and a
computed path is not taken to load them, so they stay out of it. A file the part
imports is still in the part.

`python3 tools/parts.py <id>` prints each part's file count and bytes (core
included) and every load the build could not follow, as `file:line`, what it
may load and which of those files the part lacks. `python3 tools/parts.py <id>
<key>` also lists that part's files; with no id it summarises every item.

```toml
[shell]
barEntry = "qml/components/bar/paper/Main.qml"
standaloneBar = true
barInclude = ["qml/assets/sounds/bar"]
shared = ["data/fonts"]

[[provides.desktopWidgets]]
id = "paper-widgets"
roster = "qml/components/desktopWidgets/paper-widgets/roster.json"
widget = "qml/components/desktopWidgets/paper-widgets/Widget.qml"
include = ["qml/modules/faces"]
```

### Component folders

A folder `qml/components/<kind>/<id>/` holding `Main.qml` is a contribution of
that kind without any `item.toml` row, for every kind except the bar,
`desktopWidgets` and the data kinds. The folder name is the id and `Main.qml` is
the entry. An optional `component.toml` beside it sets `name` (default: the id
in title case), `description`, `preview`, `screenshots`, `options`,
`requiresRuntime`, `windowManager`, `paths`, `include` and `exclude`, with item-relative paths like `item.toml`. Start it with
`#:schema ../../../../../../schema/component.schema.json`. A hand-written
`[[provides.<kind>]]` row with the same id wins. Other folders under
`qml/components/` are ordinary item code.

### Data kinds

A data contribution names a JSON `file` under `data/`. The build checks its shape
and the manifest carries the parsed content inline as `data`.

- **`preset`** (`data/presets/<id>.json`, schema [`schema/preset.schema.json`](../schema/preset.schema.json)): `{"components": {"<kind>": "<id>"}, "settings": {"<dotted key>": value}, "system": {...}}`. A component selection names one of this item's own contributions, this item's id for `bar` (with `standaloneBar = true`), or `""` for Ryoku's own. Settings keys are dotted `shell.json` keys. Palette, light/dark and design keys (`theme.*`, `themePalette`) and selection keys (`designs.*`, `barStyle`, `subshell`, `dock.design`) are rejected; selections go under `components`. The preset with id `<item>-default` is the complete subshell: applying the subshell applies it. Only that id may end in `-default`, and component-only items have none.
  The optional `system` block holds what the upstream theme changes outside the shell; every key is optional and unknown keys are refused:
  - `windows`: `gapsIn`, `gapsOut`, `rounding`, `borderSize` (whole numbers), `activeBorder`, `inactiveBorder`, `shadow` (`enabled`, `range`, `opacity` 0 to 1, `color`) and `blur` (`enabled`, `size`, `passes`). Colours are Ryoku palette roles (`primary`, `secondary`, `tertiary`, `surface`, `surfaceVariant`, `outline`, `shadow`, `error`), resolved from the live palette, or `#rrggbb`.
  - `fonts`: `ui`, `mono` (family names) and `uiSize`, `monoSize`. A family is applied when fontconfig resolves it; ship the families the theme needs under [`[[fonts]]`](#common-fields) so they are installed with the item.
  - `mode`: `dark`, `light` or `oled` (dark plus Ryoku's true-black option).
  - `colorscheme`: the id of a `colorscheme` this item provides.
  - `wallpaper`: an item file under `data/wallpapers/`.
- **`colorscheme`** (`data/colorschemes/<id>.json`): a Noctalia scheme, `{"dark": {...}, "light": {...}}` with at least one block. Each block needs `mPrimary`, `mSurface` and `mOnSurface`, may set `mOnPrimary`, `mSecondary`, `mOnSecondary`, `mTertiary`, `mOnTertiary`, `mError`, `mOnError`, `mSurfaceVariant`, `mOnSurfaceVariant`, `mOutline` and `mShadow` as `#rrggbb`, and may carry an ignored `terminal` object. Installing the item copies it into the colour-scheme library.
- **`settings`** (`data/settings/<id>.json`, or an embedded `entry` page instead of `file`): `{"schema": 1, "store": "item" | "shell", "prefix": "...", "pages": [...]}`. `store = "item"` keeps values in `~/.config/ryoku/subshells/<item>/settings.json`; `store = "shell"` needs a dotted `prefix` and writes `shell.json` `<prefix>.<key>` through the daemon. Each page has `id`, `title`, optional `icon`, optional `sections` (names or `{id, title}` objects) and `rows`. Each row has `id`, `label`, `control`, `key`, optional `section` and `default`. `control` is one of `toggle`, `segmented`, `slider`, `stepper`, `picker`, `text`, `path` or `chord`; `color` is refused, because colours come from the Settings palette. `segmented` and `picker` need `options` (values or `{value, label}`), `slider` and `stepper` need `min` < `max`, and a `default` must fit its control.

Rows the upstream derive step writes to `data/upstream/contributions.json`
(`colorscheme`, `preset` and `settings` arrays of `{id, name, file}`) are added
too. A hand-written row or a component folder with the same id wins. When an
item has `data/upstream/integration.json`, the build also fails when a derived
file is stale; regenerate it with `tools/upstream.py`.

### Names Ryoku keeps

An item runs inside Ryoku's shell process, so it may not register an
`IpcHandler` or `BusIpcHandler` target that Ryoku answers, including either
branch of a conditional target and handlers declared through the item's own
wrapper component (a `ShellIpc.qml` whose root object is an `IpcHandler`).
Ryoku keeps `shell`, `desktop`, `desktopIcons`, `visualizer`, `stage-settings`,
`keypresses`, `dnd`, `voicemarks`, `agentpresence`, `camera`, `phone`, `phoneAlarm`, `phoneCall`, `kdeconnect`,
`osd`, `battery-alerts-native`, `theme`, `wallpapers`, `orpheus`, `kairos`,
`hub`, `kit`, `ryopin` and `reload-cover`. Prefix targets with the item id
(`ii-p3drovfx-osd`, not `osd`). A `GlobalShortcut` keeps Quickshell's default
appid: the `ryoku` appid holds Ryoku's own shortcuts. Both lists live in
`tools/platform.json`; `tests/test_kinds.py` checks the IPC list against every
handler in a Ryoku checkout (`RYOKU_ROOT`, default `../../desktop/ryoku/unstable-dev`).

## Subshell example

```toml
#:schema ../../schema/item.schema.json
id = "paper-shell"
name = "Paper Shell"
version = "1.0.0"
summary = "A complete paper-inspired shell"
description = "A bar, panels and settings with a restrained paper look."
license = "GPL-3.0-or-later"
authors = ["A. Maintainer"]
tags = ["panels", "paper"]

[shell]
entry = "qml/Scene.qml"
standaloneBar = true
frameHost = "each"
owns = ["notifications", "osd"]
modules = ["paper"]

[shell.settings]
ipc = "paper"
call = "settings"
args = []

# qml/components/launcher/paper-search/Main.qml is found without a row.

[[provides.settings]]
id = "paper-settings"
name = "Paper Shell"
file = "data/settings/paper-settings.json"

[[provides.preset]]
id = "paper-shell-default"
name = "Paper Shell"
file = "data/presets/paper-shell-default.json"
```

`data/presets/paper-shell-default.json` selects the bar and launcher together:

```json
{
  "components": { "bar": "paper-shell", "launcher": "paper-search" },
  "settings": { "paper.general.compact": true }
}
```

## Independent bar example

```toml
#:schema ../../schema/item.schema.json
id = "thin-line"
name = "Thin Line"
version = "1.0.0"
summary = "A compact top bar"
description = "A bar design on Ryoku's shared surfaces."
license = "MIT"
authors = ["A. Maintainer"]
tags = ["compact"]
upstream = "https://example.org/thin-line"

[shell]
entry = "qml/components/bar/thin-line/Main.qml"
componentsOnly = true
standaloneBar = true
frameHost = "each"
owns = []
modules = []

[lifecycle]
palette = "bin/palette"
```

## Support link

Made a complete subshell of your own? The Store can show a button to your Ko-fi or Buy Me a Coffee page:

```toml
[support]
service = "kofi"     # or "buymeacoffee"
page = "yourname"    # the name at the end of your page's address, not the address
```

- It is for original work, `origin = "ryoku-original"`. On a port the Store thanks the original project instead. A bar, dock or widget on its own cannot have one, and neither can a rice.
- The page has to be yours. Put its address on your GitHub profile first: as the website, in the bio, as a social account, in the README of `<you>/<you>`, or in a `FUNDING.yml` in `<you>/<you>` or `<you>/.github`.
- Only you can add or change it: the pull request comes from the account that owns `repo`.

When the check cannot tell, a person looks at it. The build collects the links in `support.json`; never edit that file by hand.

## Generated output

`manifest.json` lists every file in the item except itself, with the same item-relative `source` and `destination`, `sha256`, `mode` (`0755` when executable, else `0644`), `size` and `install: true`, under destination `ryoku/subshells/<id>`. Shell manifests add a `shell` object with the `[shell]`, `[lifecycle]` and `[runtime]` tables and `provides`: every contribution by kind (hand-written, discovered and derived rows; kinds without rows are left out), every roster embedded as `rosterRecords` and every data file embedded as `data`. The part globs (`include`, `exclude`, `barInclude`, `barExclude`, `shared`, `desktopOnly`) stay out of it; their result is `parts`, which maps `core` and every [part key](#parts) to `{"files": [...], "bytes": N}`: `files` are `destination` paths, sorted, and a part's list leaves out the core files; `bytes` is the part's files plus core (core's own `bytes` is core alone). A file may sit in several parts.

`subshells/registry.json` is `{"schema": 1, "subshells": [...]}` with one row per listed item, sorted by id. A row carries the Store fields above, `path` (`subshells/<id>`), `manifestSha256`, `official` (always, `true` or `false`), `origin` and `requiresQmlModules` when set, `upstreamTracked: true` for items the upstream bot tracks, and for shell items `provides`, the ids of its contributions by kind, `parts`, `{"<key>": {"bytes": N, "files": n, "name": "..."}}` for every part but core (core counted in; `name` is the row's name, else its id, and the item name for `bar` and `desktop`), `widgets`, each desktop-widget row's roster as `{"<row id>": [{"id", "label", "icon"}]}` (`icon` is `""` when the record has none) so a set can be described before it is installed, and `metadata` with `resourceTier` and `resourceDelta` copied from the item's current measurement (below). JSON is written with sorted keys, two-space indent and a final newline. The build fails when two items provide the same id for one kind.

## Provenance

The Store distinguishes the original work from the people maintaining its Ryoku version.

- **Original** means the item was written for Ryoku. Set `origin = "ryoku-original"`.
- **Upstream** means the item adapts an existing project. Name that project's creators in `authors`, its URL in `upstream`, and credit the Ryoku adaptation separately in `porters`.
- **Official** means the Ryoku team maintains the item. Set `official = true`.
- **Community** is the default for other maintainers.

Both original work and ports can be official or community maintained. See [submission rules](submissions.md) for authorization.

The build adds `upstreamTracked: true` when `data/upstream/integration.json` declares `origin` as `upstream`, even while automatic updates are paused for repair. Ports without an automated integration still carry the Upstream label.

## Resource measurements

Contributors never measure: only the Store's lab does, and it needs hardware most people do not have. A listed subshell whose downloads are not paused and whose record is missing or was measured for an older version is `measurement pending`: `tools/build.py --check` prints it last and passes, and the registry row has no `resourceTier` or `resourceDelta` until the lab's record for that version lands. Ryostore shows such an item without a cost. `tools/stable.py check` is the gate: a pin to stable needs a measurement at the pinned commit unless the pin is paused. Paused or unlisted candidates may retain older records as historical evidence: the check reports a warning and publishes no resource tier or delta from those records.

`--check` still fails for a record that does not parse, names an item that is gone, was measured for a newer version than the item's, lists leftover processes, was sampled for less than the lab's window (settle 90 s, sample 60 s, linger 10 s), or whose `delta` does not follow from its `absolute` numbers.

A plain build reports version and leftover-process problems as warnings. Unlisted items need no record.

Records come from `tools/measure.py`, run inside a Ryoku desktop (a lab container, never a desktop someone is using) as the desktop user; [review.md](review.md#measuring-items) has the command. It selects Orpheus, then each installed item, with `ryoku-shell barstyle <id>`, waits until `shells.json` reports it active and in use, settles (90 s), and samples the `qs -c shell` process and its helper processes for a window (60 s): PSS from `smaps_rollup`, GPU memory (VRAM + GTT) from the DRM fdinfo, CPU from utime + stime, wakeups from context switches, and launches, the processes that appear under the shell or the daemon. Ten seconds after switching to the next item it lists every process the previous one started that is still running.

| Field | Meaning |
|---|---|
| `id`, `version` | the item and the version that was measured |
| `measuredAt`, `ryoku` | when, and the Ryoku build (`git describe`) |
| `machine` | `gpu`, `outputs` and `scale` of the desktop |
| `baseline` | always `orpheus` |
| `delta` | item minus Orpheus: `pssMB`, `gpuMB`, `cpuPct`, `wakeupsPerSec`, `launchesPerMin` |
| `leftoverProcesses` | command lines still running 10 s after switching away; must be empty |
| `tier` | from the delta: `light` (PSS <= 30 MB, CPU <= 0.1 %, no launches), `standard` (PSS <= 80 MB, CPU <= 0.5 %, <= 10 launches a minute) or `heavy`; the build recomputes it |
| `absolute`, `window` | the sampled item and baseline numbers, and the settle, sample and linger seconds |

Never edit a record by hand; the lab measures again after every version bump.

## Rices

A rice is one folder too, but nothing in it is code and nobody writes it by hand: `ryostore submit <rice>` makes it from a saved look.

```text
rices/<id>/
├── item.toml          # name, version, what it looks like, who sent it, who made the wallpaper
├── rice.json          # the look, as Ryoku saved it, without anything private
├── preview.webp       # the empty desktop
├── screenshots/       # 1.webp to 3.webp, the author's own
├── manifest.json      # generated
└── wall.webp, ...     # only files rice.json names
```

`item.toml` has exactly these fields: `id`, `name`, `version`, `summary`, `description` (80 to 600 characters), `author`, `github`, `wallpaper`, `accent`, `surface` and `ryoku`. It installs to `~/.config/ryoku/rices/<id>/`, next to the rices people saved themselves, and changes nothing until they apply it. `tools/ryostore_tools/rices.py` holds the rules and makes `rices/registry.json`.

## Bundles

A bundle sets a computer up for one kind of person. `bundles/gamer/` is the first: Steam ready to play, with the rest of what games need. The Store app shows its choices as switches, and [mise](https://mise.jdx.dev/bootstrap.html) installs the ones left on. For now the Ryoku team makes these; `ryostore submit` does not send them.

```text
bundles/<id>/
├── item.toml                # name, version, what it is for, and [[choices]]
├── mise.toml                # always read: min_version, shared hooks, the undo task
├── mise.<choice>.toml       # one per choice: its packages or tools, and hooks
├── mise.<pacman|dnf|xbps>.toml  # optional: steps for one package manager
├── preview.webp, README.md, LICENSE
└── manifest.json            # generated
```

The app runs `mise bootstrap` in a terminal with `MISE_ENV` set to the choices, then the computer's package manager (what `ryoku-host pkgmgr` prints). So `{ env = "pacman" }` on a package means Arch only, and `mise.pacman.toml` is read only there.

- Each `[[choices]]` has `id`, `name`, `summary`, `group` and `default`. `packageManagers` limits it to some editions. Choices with the same group stand together.
- Packages come from `pacman`, `dnf` or `flatpak`. mise has no Void packages, so give Void a Flatpak. AUR packages are refused.
- A choice needs a package or a tool on every edition it is offered on. That is how the app knows it is installed.
- On Arch, `mise.pacman.toml` hands missing packages to `ryoku-pkg-add`, which updates the system in the same step. Copy it into a new bundle: mise's own `pacman -S` can leave a half-upgraded system.
- Hooks run again every time someone presses Check again, so they must be safe to repeat.
- `mise run undo` takes back what no package manager can. Removing a bundle runs it and leaves packages alone.

Try one without installing anything, from its folder: `MISE_ENV=steam,heroic,pacman mise bootstrap --dry-run`. `tools/ryostore_tools/bundles.py` holds the rules and makes `bundles/registry.json`. `main` never carries `bundles/`, because v1 desktops read that path in an older format; apps get bundles from `tracks.json`.
