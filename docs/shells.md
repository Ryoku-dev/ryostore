# Subshells and bar styles

A subshell is a complete desktop bundle; a bar style is an independent bar design.
`shell.json` `subshell` records the full bundle and `barStyle` records the bar.
Appearance contains the separate Bar, Dock and App launcher choices; Desktop
contains Subshells. Applying a subshell selects its bar and declared preset;
choosing a part preserves the other selections. See
[modular-subshells.md](modular-subshells.md) for the developer contract. Kairos and
Orpheus remain shipped with Ryoku. Other implementations come from this store.

The folder layout is fixed (see [items.md](items.md#folder-layout)): everything the shell loads lives under `qml/`, scripts Ryoku runs live under `bin/`, other payload lives under `data/`.

## Scene

For a modular subshell, `[shell] barEntry` is the independent bar and `entry` is
the full bundle's extras. `subshellOwns` lists surfaces those extras own. Ryoku
keeps that Scene alive while its `subshell` is selected, including when another
bar is chosen. The legacy contract below still applies to items without
`barEntry`. New ports use independent entries and declare only real contributions.

`[shell] entry` (normally `qml/Scene.qml`) is the Scene. With `frameHost = "each"` Ryoku creates one Scene per monitor; with `"primary"` one Scene on the primary output. The host sets `modelData` to the screen, so the root declares `required property var modelData`. A Scene that draws a bar on another edge sets `Ryoku.Shells.activeBarEdge` to `"top"`, `"bottom"`, `"left"` or `"right"` so Ryoku's own surfaces keep clear of it. Nothing in a Scene may assume a compositor; Ryoku supports Hyprland, niri and Wayfire.

## Imports

An item may import, by URI:

- a Qt, Quickshell or KDE module that every fresh Ryoku has, on Arch, Fedora, Void and NixOS: the exact names in [`tools/shipped.json`](../tools/shipped.json) (`QtQuick`, `Qt5Compat.GraphicalEffects`, `Quickshell.Io`, `org.kde.kirigami`, ...);
- the Ryoku platform: `shell.services`, `shell.barkit`, `shell.modules.stage.frame`, `stage`, `Ryoku.Ui`, `Ryoku.Ui.Singletons`, `Ryoku.Blobs`, `Ryoku.PluginKit`, `Ryoku.FrameBars`, `Lithic`, and the `stage.*` modules listed in `tools/platform.json` (`stage.modules.common`, `.draw`, `.functions`, `.models`, `.widgets`, `.widgets.widgetCanvas`, `stage.services`, `stage.modules.ii.editMode`);
- its own modules: a folder under `qml/<module>` for every root named in `[shell] modules` (`import inir.modules.iris.style` needs `modules = ["inir"]` and the folder `qml/inir/modules/iris/style/`);
- a module named exactly in `[requires] qmlModules`, under the rule below.

Ryoku's own modules are pinned in [`tools/platform.json`](../tools/platform.json), together with every name `shell.services` exports. That file is updated when Ryoku adds a platform module or a `shell.services` export. `tools/shipped.json` is measured, not written: `tools/shipped.py` follows the desktop's hard dependencies through each distro's package index. Run it again when they change.

### A module Ryoku does not ship

A module on your PC may come from a package you installed for something else. An import
that fails makes its file unloadable, and so every file that uses that file, up to the
entry: one such import in a shared service leaves the whole subshell blank.

First look for a way without the module. When it only adds something, list it in
`[requires] qmlModules` and keep the import in a small file of its own that nothing uses
as a type:

```qml
// WeatherGps.qml
import QtPositioning
PositionSource {}
```

```qml
// Weather.qml
const component = Qt.createComponent("WeatherGps.qml");
const gps = component.status === Component.Ready ? component.createObject(root) : null;
```

Without the package `gps` stays null and the weather uses the IP address. The build fails
when an entry, a type or a `qmldir` singleton needs such a file.

Rules `tools/build.py` enforces:

- `qs` is reserved by Quickshell for the shell config root. Never `import qs` or `qs.*`, and never name a module `qs`.
- `shell.Ui` and `shell.Commons` no longer exist. Controls an item needs from Ryoku's desktop menus are item-local copies that keep their attribution (`subshells/iris/qml/components/desktopWidgets/inir/components/` is an example).
- Relative imports (`import "dir"`, `import "file.js" as X`), `.import "file.js" as X` in JavaScript and ES `import ... from "./x.mjs"` must be relative and stay inside the item folder. URLs and absolute paths are rejected.
- `import shell.services as Ryoku` is the recommended form, then `Ryoku.Shells`, `Ryoku.Theme`, `Ryoku.Screens.x()`. An unqualified `import shell.services` fails when the file uses a name that is both a local type (a `.qml` file in its own folder or in a folder it imports unqualified) and a `shell.services` export, for example a `widgets/Audio.qml` that reads `Audio.volume`. The error names the file and line.

The scan reads the import lines at the top of each `.qml` file and every line of `.js`, `.mjs` and `qmldir` files. Runtime strings such as `"file://" + path` are not checked.

### Relative imports inside a module

While an item is in use, each root in `[shell] modules` is reached through a link: `$XDG_STATE_HOME/ryoku/store/qml/<module>` points at the item's `qml/<module>/`, and that folder is on the QML import path. QML resolves a relative import against the path it loaded the file from, which for a file reached by module URI is the link, not the item's real folder. A relative import that stays inside the module folder works. One that climbs out of it lands in `store/qml/`, where only the item's linked modules exist: `import "../services"` in `qml/nomarchy/Runtime.qml` looks for `store/qml/services`, and `import "../../macshell"` in `qml/gokko/runtime/Runtime.qml` looks for `store/qml/macshell`. The file then fails to load at runtime (`"../services": no such directory`) while the build stays green.

So for every folder a module file reaches with `..`, either:

- make it a module: give it a `qmldir`, list it in `[shell] modules`, and keep the relative import (`store/qml/services` then exists next to `store/qml/nomarchy`); or
- import it by URI instead: move the folder under a listed module root (`qml/nomarchy/services/` with its own `qmldir`) and `import nomarchy.services`.

Files the shell loads by path (a bar or component entry) resolve against the item's real folder, so the same relative import can work from an entry file and break from a file reached through a module. Test the item installed and switched to, with its modules linked, not only by loading the entry file.

`shell.services` also exports the JavaScript libraries `Screens`, `Calendar` and `WeatherFormat`.

## Surfaces an item owns

`[shell] owns` lists Ryoku surfaces the item draws itself while it is active. Ryoku turns its own version off for that time:

| Value | The item draws | Ryoku keeps off |
|---|---|---|
| `notifications` | notification banners | its notification banners |
| `notificationSound` | plays its own notification sound | its notification sound |
| `osd` | volume, brightness and similar on-screen displays | its OSD |
| `polkit` | the authentication prompt | its polkit island |
| `dock` | its own dock | its shared dock surfaces and menus |
| `widgets` | its own desktop widgets | its desktop widgets and deck frost |
| `cheatsheet` | its own shortcuts sheet | its cheatsheet |
| `windowClose` | the close-window confirmation | its close keybind handling |
| `recording` | the screen-recording indicator | its recording indicator |

Selecting a contribution of a kind implies the same ownership while it is loaded: `dock` (dock), `desktopWidgets` (widgets), `osd` (osd), `notification` (notifications), `cheatsheet` (cheatsheet), `recording` (recording) and `polkit` (polkit). `[shell] owns` stays for whole-desktop items.

An item whose own settings can turn a surface off maps it in `[shell.ownsSetting]` to a dotted `shell.json` key. The ownership lapses while that key is `false` (a missing key counts as owned), so Ryoku draws the surface again:

```toml
[shell.ownsSetting]
notifications = "python.general.notifications"
```

`shells.json` carries the active item's list as `activeOwns` (`[]` while the item is pending, broken or unavailable). Compositor binds read only `activeOwns`, so no Ryoku code names an item.

With `windowClose`, the item provides IPC target `closeConfirm` with function `trigger`: it asks, or closes the focused window itself when its own setting says not to ask.

While active, an item may hand two things to Ryoku:

- `Ryoku.Shells.desktopCanvas` (owners of `widgets`), because a store item cannot create a second bottom-layer surface: an object with `ready`, `widgetOutput` (output name), `widgetCount`, `editing` and `desktopCanvasComponent` (a `Component`). The item clears it when destroyed. Ryoku's Desktop hosts that component below windows on that output while the item is active.
- `Ryoku.Notifs.itemPopupMs` (owners of `notifications`): how long its banners stay up, in milliseconds. `0` keeps Ryoku's default.

## Settings

Settings data stays in Ryoku's `Config.qml` namespaces for compatibility: `qsbar`, `python`, `inir`, `orpheus`, `kairos`. They hold data only; no Ryoku behaviour is keyed on an item id.

Inactive items are not loaded, so their IPC targets do not exist. `[shell.settings]` tells the Hub how to open the item's settings:

If the handler exists only in the full extras entry, declare `requiresSubshell = true`. Hub then offers Settings only while that complete subshell is selected; selecting its independent bar alone does not expose a dead action. Omit the flag when the bar entry provides its own settings handler.

- `ipc`, `call` and `args`: for the active item the Hub runs `qs -c shell ipc call <ipc> <call> <args...>`. For an installed but inactive item the Hub offers to switch to it first.
- `hubEditor` is retained only as an empty compatibility field. Retired Nacre/Obi/frame-rail editors are not a porting interface. New items expose their own settings through `ipc`/`call` and send desktop-wide style choices to Settings › Appearance › Style.

A `settings` contribution ([below](#data-kinds)) is the declarative form: Hub renders its pages even while the item is not active, so prefer it for plain preferences.

Command-line control follows the same rule. `ryoku-shell bar ...` is gone: QS Bar's settings API is its own IPC target `qsbar` (`verbs`, `catalog`, `layout`, `layoutAdd`, `layoutRemove`, `layoutMove`, `move`, `show`, `hide`, `visibility`, `set`, `position`, `form`, `defaults`, `settings`), present only while QS Bar is active, for example `qs -c shell ipc call qsbar show clock`. `ryoku-shell dock show|hide|edge|autohide|pin|unpin|list` stays: it edits Ryoku's universal dock, which is platform.

Name item IPC targets after the item. The build refuses targets Ryoku answers and `GlobalShortcut`s in Ryoku's `ryoku` appid ([items.md](items.md#names-ryoku-keeps)).

### Super+. and `settingsWindow`

Super+. (`ryoku-shell subshell-settings`) opens the settings of the subshell in use: `shell.json` `subshell`, else the item whose bar is worn. Pressing it again closes them. Ryoku opens, in order:

1. the item's own window, `[shell] settingsWindow = "qml/settings/Main.qml"`, when it is installed;
2. else the Hub's Subshell settings page for the item;
3. for Orpheus, Kairos or no store subshell, the Hub's Subshells page.

The window is a controller root, like a launcher's: it exposes `readonly property bool shown` and the functions `show(mon)`, `hide()` and `toggle(mon)`; `mon` is the selected monitor name and may be empty. It creates its own window, draws the upstream's settings UI as the upstream drew it, and reads and writes through the item's own config, the same files and keys its bar and Scene read. Ryoku loads it only when Super+. first opens it and unloads it after it hides, so it costs nothing until then. The lab checks the controller contract; the build checks that the file exists under `qml/` and is neither `entry` nor `barEntry`.

`settingsWindow` belongs to the bar and the full desktop: the build adds it and every file it reaches to the `bar` part, and the `desktop` part holds every file. `shells.json` carries it in the item record as `settingsWindow`, resolved like `entry`, and empty while the item is packed or when a split install has neither its bar nor its desktop. Super+. is reserved for Ryoku: no item may bind it, and every `data/keybindings.json` records it as the `platform` row `shell.subshellSettings`.

## Contributions

A contribution is a part Ryoku can use while the item is installed, even when another item is active. Selecting it puts the item in use (see the resource rule below). Its QML lives under `qml/`. [items.md](items.md#contributions) lists the kinds, their fields and the `qml/components/<kind>/<id>/` folder convention. A selection value is the contribution id; an empty selection means Ryoku's own.

Each contribution, the bar and the full desktop is also a part Ryoku can install on its own: `ryostore install subshells <id> --part <kind>/<id>` fetches the item's core and that part's files, so a user can take one item's lock screen or desktop widgets without the whole item. The build works out which files each part needs from the files it declares; a path the code computes at runtime has to be declared with `include`, `barInclude` or `shared` ([items.md](items.md#parts)). Test a part installed alone, not only inside the full item.

An entry only draws. Its data comes from `shell.services` and the daemon's topics; QML never probes system state itself. Ryoku's generic component host loads the selected entry with the kind's properties and shows Ryoku's own version when nothing is selected, the item is not prepared yet, or the entry fails to load.

A row with `requiresRuntime = true` makes the item's `[lifecycle]`, `[runtime]` and `[shell.env]` apply while that contribution is selected, as they do for the active bar. Any surface, controller or lock row may name an `options` page; it follows the dock's options contract below.

A row with `windowManager` is a part written for one compositor: on any other compositor Hub and `shells-require` treat it as unavailable and Ryoku never loads it, while the item's other parts keep working. `[shell] barWindowManager` does the same for the bar and the full desktop. Its `paths` (or `barPaths`) name the files only that part reaches, where the build allows that compositor's direct calls ([items.md](items.md#compositor-gates-on-parts)).

### Controllers

`launcher`, `clipboard`, `wallpaperPicker`, `cheatsheet`, `overview` and `powerMenu`. The entry receives no injected properties. Its root exposes readonly `bool shown` and functions `show(mon)`, `hide()`, `toggle(mon)` and `stateDump()`; `mon` is the selected monitor name and may be empty. Ryoku calls them from the kind's route:

| Kind | Selected by | Route |
|---|---|---|
| `launcher` | `launcher.json` `variant` | Super+Space |
| `clipboard` | `shell.json` `designs.clipboard` | Super+V, route `clipboard` |
| `wallpaperPicker` | `designs.wallpaperPicker` | Super+W; `ryogami wallpaper ui` forwards to `ryoku-shell wallpaper-picker` while one is selected |
| `cheatsheet` | `designs.cheatsheet` | Super+K, route `cheatsheet` |
| `overview` | `designs.overview` | Super+Tab, `ryoku-shell overview`; with nothing selected Ryoku uses the compositor's own overview where it has one |
| `powerMenu` | `designs.powerMenu` | `ryoku-shell power` |

A wallpaper picker applies a wallpaper through Ryogami, with the `ryogami` verbs behind the helper in `shell.services`; it never renders the wallpaper itself. Super+, always opens Ryoku Hub and Super+. the active subshell's settings ([Settings](#settings)); no kind can take either.

**Launcher.** The preview is visual only, sized `implicitWidth: 720`, `implicitHeight: 250`. It receives `settings` when it declares `property var settings`, and the Hub connects `signal editRequested(string key, var value)` when it is declared. Until the item is unpacked the Hub and launcher show the default variant.

### Surfaces

`dock`, `osd`, `notification`, `sidebar`, `recording` and `polkit`, selected by `shell.json` `dock.design` and `designs.<kind>`. The root is an `Item` or `Scope` that creates its own windows, or exposes `surface`.

**Dock.** The entry root receives `screen`, `surfaceVisible` and `stageEditing`, and exposes `surface` (its `PanelWindow`).

An optional `options` path under `qml/` supplies the selected design's settings.
The dock part includes the page and its imports, so it must work on its own.
For nested pages, declare `property string page: ""` and emit
`pageRequested(string)`. A design with its own placement and behaviour settings
can declare `readonly property bool ownsPlacement: true` on the options root
to replace the shared controls. Bind to the same settings as the dock.

If the design also owns its pins, expose `designId`, `pinnedApps` and
`setPinnedApps(ids)` on the shared panel. Publish that panel as
`shell.services.Dock.designActions` while it runs so Apps & Pinned can edit
the same list as the dock menu. On teardown clear the reference only if
it still points to this panel.

The Stage Editor previews the actual dock. Give each dock window a
`StageFramedLayer` from `shell.modules.stage.frame` with that output's name,
size and dock edge. Bind the window's thickness to the layer's `extent`,
place the dock in `rest`, and map pointer regions through `maskRect()`.
While `framed` is true, reveal the dock on the overlay layer and keep its
usual exclusive zone. This also applies to a shared panel that creates its
own window per output, as in end-4-PC.

**OSD.** The `OsdDesignLoader` contract: the root receives `kind`, `screen`, `us`, `shown`, `value`, `maxValue`, `muted`, `icon`, `iconSource` and `label`, and exposes `placement`, `reveal` and its implicit size. The keyboard-layout OSD stays Ryoku's.

**Notification.** One card: the root receives `notification`, `us`, `lifespanMs`, `position` and `showImages`, and sets `implicitHeight`. Ryoku keeps the notification server and the column.

**Sidebar** (the control menu, Super+Escape, route `sidebar-left`). The root receives `screen`, `us`, `active`, `availableWidth` and `availableHeight`, may expose `placement`, and emits `closeRequested`.

**Recording.** The root receives `screen` and reads `Recorder`.

**Polkit.** No required properties; the root reads the `Polkit` service (`submit`, `cancel` and its state).

For `osd`, `notification` and `sidebar`, the older flat `designs.*` store designs keep working: Ryoku resolves the selected contribution first, then the flat design, then its own.

### Lock screen

`lockscreen`, selected by `designs.lockscreen`. The entry is loaded inside Ryoku's lock process, once in each `WlSessionLockSurface`. It receives `screen` and `lock`, an object with `authenticate(password)`, `state` (`idle`, `busy`, `failed` or `ok`), `message`, `user`, `fingerprintAvailable` and `cancelFingerprint()`. PAM, the session lock, unlocking and suspend protection stay Ryoku's; the entry never touches PAM. When the entry fails to load Ryoku shows its own lock screen.

### Data kinds

Shapes are in [items.md](items.md#data-kinds); the manifest carries each file's content as `data`.

- **`preset`**: Hub applies its `components` selections and its `settings`. Applying a complete subshell applies its `<item>-default` preset. It replaces `[shell.preset]`, which Ryoku still reads. A preset's `system` block is the one place a store item changes the user's own look: applying the preset sets window appearance, fonts, light or dark, the colour scheme and the wallpaper through Ryoku's own writers (keys the compositor cannot express are skipped, fonts that are not installed are skipped with a note). Ryoku first snapshots what the block touches, keeping the first snapshot across further applies, and Hub's "Restore my previous look" puts it back; choosing Ryoku's own colours or fonts in Appearance discards the snapshot. Port an upstream's whole theme system this way: the shell part in `settings` and `components`, the system part in `system`.
- **`colorscheme`**: installing the item copies it into `dataHome/ryoku/themes/<id>`, where the colour-scheme picker lists it; removing the item deletes it.
- **`settings`**: Hub renders the descriptor on its Subshell settings page. `store = "item"` reads and writes `~/.config/ryoku/subshells/<item>/settings.json`, which the item's own QML reads; `store = "shell"` writes `shell.json` `<prefix>.<key>` through the daemon. An embedded `entry` page follows the dock's options contract (`property string page`, `signal pageRequested(string)`, `property var config`) and imports only modules Hub has.

### Desktop widgets

`[[provides.desktopWidgets]]`. `roster` is a JSON array of records with `id`, `prefix`, `label`, `kind` and `sizes`, plus optional `icon`, `gloss` and `style`; `tools/build.py` embeds it in the manifest. `style` is `"ryoku"` or `"original"`: the look the widget starts in until the user picks one, which they can still change in its inspector or menu. It defaults to `"ryoku"`; set `"original"` for a face that reads best in its upstream look. Ryoku instantiates `widget` once per record. Its root declares:

| Property | Meaning |
|---|---|
| `string faceId`, `string kind`, `string prefix` | from the roster record |
| `var screen`, `real hostX`, `real hostY` | placement |
| `real scaleCfg`, `real radiusCfg` | size scale and corner radius |
| `string sizeCfg` | `<prefix>Size`, else the record's first `sizes` entry |
| `string inkColorA` | ink colour |
| `bool ryokuStyle` | `<prefix>Style` is `"ryoku"`; unset, it follows the record's `style` (`"ryoku"` when absent) |
| `var optionOverrides` | parsed `<prefix>Opts` |

Its `implicitWidth` and `implicitHeight` size the slot. A widget that hides itself at times (a focus mode, say) declares `readonly property bool slotHidden`: while it is true Ryoku fades the whole slot out, plate, shadow and grip included, and fades it back when it turns false. The slot stays in place while the desktop is being edited, so the user can still arrange it. The widget's own controls get their clicks first. A press none of them takes drags the slot, or opens its menu with the right button; a left click there calls the root's `function tapped(x, y)` when it has one. A widget with a text field declares `readonly property bool editing` and keeps it true while the field has focus: the desktop takes the keyboard for exactly that long. A widget loads only while its `<prefix>Enabled` key is on and the item is unpacked. Option pages live in `options` as `<Prefix>Options.qml` (prefix with its first letter capitalised); their roots declare `property string widget` and `property var config`, and sections are `MenuSection` items with `ryoSection: true`. Widget code reads keys with `config.get(key, config.writeMonitor)` and writes them with `config.set`, `config.setMany` or `config.setLive`, never `config[key]`.

Every widget prefix is unique across the whole store; start it with the item id (`irisClock`, `pythonCpu`). Ryoku's own widget prefixes stay reserved: `clock`, `calendar`, `music`, `aio`, `stats`, `weather`, `notes`, `dayprogress`, `shape` and `visualizer`. Prefixes starting with `ii` belong to the `ii-p3drovfx` item. `tools/build.py` enforces all three rules from `tools/platform.json` `widgetPrefixes`.

A widget set installs as its own part (`desktopWidgets/<id>`), and Ryoku's Edit desktop list and Stage drawer offer a set that is not installed yet from the registry's `widgets` labels. The set's part holds the widget, the roster, every file in `options` and every `.qml` or `.js` file a roster record names (`face`, `configPage`), resolved against the widget's folder, the roster's folder, `qml/`, then any folder the widget's code builds a path under. A face the widget picks some other way, through a registry of names say, goes in the row's `include`.

## Environment

`[shell.env]` sets environment variables on the supervised shell process and on the item's lifecycle and runtime scripts while the item is active; the commit restart applies them. Ryoku expands only `$HOME`, `$XDG_DATA_HOME`, `$XDG_STATE_HOME`, `$XDG_CONFIG_HOME`, `$XDG_CACHE_HOME` (with their standard defaults) and `$RYOKU_ITEM_DIR`; any other `$` fails the build. Variables Ryoku or the session own (`PATH`, `HOME`, `USER`, `SHELL`, `LANG`, `DISPLAY`, `LC_*`, `LD_*`, `XDG_*`, `QT_*`, `QML*`, `WAYLAND_*`, `DBUS_*`, `RYOKU_*`, `MALLOC_*`) cannot be set. `shells.json` carries the table in the item record as `env`.

```toml
[shell.env]
OMARCHY_PATH = "$XDG_DATA_HOME/ryoku/nomarchy"
```

## Lifecycle and runtime

Scripts live in `bin/`, are executable, run as the user and may not escalate privileges. Ryoku sets `RYOKU_ITEM_DIR` (the unpacked item folder) and `RYOKU_ITEM_ID`.

- `[lifecycle] activate` runs when the item becomes the active `barStyle`, `deactivate` when it stops being active (the old item's `deactivate` runs before the new item's `activate`), and `palette` after Ryoku regenerated the wallpaper palette, with the palette JSON path as its first argument.
- `[runtime]` is for an item that runs as its own process. While the item is active the daemon runs `check`; on exit 0 it runs `install` once when needed, then supervises `start`, restarting it with backoff and falling back when it keeps failing.

## Translations

Wrap user-facing strings in `I18n.tr("...")` from `Ryoku.Ui.Singletons`. Strings resolve against Ryoku's shared catalogue and the user's overlay in `~/.config/ryoku/i18n/`; a string the catalogue does not know shows as written. Items do not ship catalogue files.

## The resource rule

An installed item costs nothing until it is in use: its bar is selected, its
modular full subshell is selected, or one of its contributions is selected.
Until then it stays packed as `bundle.tar.gz`, no Ryoku file imports it, and its
modules are not on the QML import path.

When a selection changes, `ryostore internal shells-sync` unpacks the items now in use, links their modules and rewrites `shells.json`. Committing a switch restarts the shell under the reload cover, so the previous item's singletons, timers and processes are gone, and then prunes unpacked folders and module links that are no longer in use. The full path from repo folder to Loader is in the [README](../README.md#from-repo-folder-to-loader).

What breaks the rule: work started from outside the item's Scene or contributions, a second bottom-layer surface, or Ryoku code changes that name your item. Keep timers, watchers, processes and decoders inside objects the Scene or a contribution owns, so they end when it is unloaded.

## Tests

Put item tests in `tests/`: `*.test.mjs` (run with `node --test`), `test_*.py` or `*.sh`. `python3 tools/test.py subshells/<id>` runs them.

## Hyperion appearance and porting

Use the shared Theme/StyleRect bridge for live design, palette, mode, contrast and tint. Read [the modular tutorial](modular-subshells.md#follow-hyperions-appearance-live), [porting walkthrough](porting.md), and [native media guide](showcases.md). A bar-only selection never applies a full preset; full-only ownership switches are evaluated against the selected subshell even after its bar changes.

`Theme.subshellDesign` is `system` or `original`; `Theme.useSubshellDesign` is
its boolean form. `StyleRect` follows it automatically. Supply authored radii
with `Theme.designRadius(authored, shared)` and faces with
`Theme.designFont(authored)` when the two modes differ. Original mode changes
component geometry and typography, never the Settings palette or app style.
