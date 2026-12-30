# Upstream maintenance

A port stays as close to its upstream as Ryoku allows. The update bot carries
upstream changes into the port, file by file, and opens a draft PR for review.
Nothing installs or switches the running desktop, and no upstream code runs.

Python tracks Serpantinum `master`, Shima/iris tracks iNiR `main`, and Nomarchy
tracks Omarchy **`quattro`**. Caelestia tracks Caelestia shell `main`, and the
Caelestia CLI `main` for its colour schemes. Imi has no upstream to track; its integration file only
derives its colour schemes and theme presets from its own theme files.

```sh
python3 -B tools/upstream.py list                 # items the bot tracks
python3 -B tools/upstream.py status python        # offline divergence report
python3 -B tools/upstream.py inspect python --out /tmp/python-upstream
python3 -B tools/upstream.py merge python        # apply an update in your own checkout
```

## The integration file

Each port has `data/upstream/integration.json` (schema 2):

```json
{
  "schema": 2,
  "enabled": true,
  "reason": "",
  "origin": "upstream",
  "upstreams": [{"repo": "snowarch/iNiR", "branch": "main", "revision": "<40-character commit>"}],
  "transform": ["imports:qs->inir"],
  "rules": [{"from": "modules/iris/**", "to": "qml/inir/modules/iris/**"}],
  "exceptions": {"modules/ii/overlay/Overlay.qml": "qml/inir/modules/ii/overlay/Overlay.qml"},
  "excluded": {"assets/wallpapers/**": "Ryoku's wallpaper library is separate."},
  "adapters": [{"target": "qml/inir/GlobalStates.qml", "reason": "Routes panels through Ryoku's bus."}],
  "identityExclusions": {"mascot": "Kira is not licensed for redistribution."},
  "bindingSources": ["defaults/niri/config.d/70-binds.kdl"],
  "watch": [{"watch": "folders", "path": "snowarch/inir-hub:families/*", "known": ["ii", "iris"]}],
  "budget": {"maxPatchedLines": 4000},
  "derive": []
}
```

- `upstreams` lists one or more repositories, each with a tracked branch, a full
  pinned commit and an optional `subdir`. Paths of the first upstream are
  written plainly; paths of the others are written `owner/repo:path`.
- `rules` map upstream globs to port paths. `**` matches any path and `*` one
  path segment; the `to` template takes the same wildcards in the same order.
  The first matching rule wins. A new upstream file that matches a rule is
  adopted automatically, and so is a mapped file the port does not carry yet.
- `exceptions` map single files that no rule places correctly. They win over
  rules.
- `excluded` and `identityExclusions` are globs with a reason. Excluded files
  are never adopted. Identity exclusions also keep names, logos and mascots out
  of derived contributions, as an upstream licence or notice requires.
- `transform` lists the rewrites applied to every mapped upstream file; a rule
  with its own `transform` replaces it. They run in order on `.qml`, `.js` and
  `.mjs` files:
  - `imports:qs->inir` renames a module prefix, because `qs` is reserved.
  - `imports:qs->relative:qml` turns `import qs.a.b` into the quoted directory
    import of `qml/a/b`, relative to the file.
  - `imports:QtQuick@6.11` adds a version to a bare `import QtQuick`.
  - `imports:drop-same-folder-qml` removes a quoted import of one `.qml` file in
    the same folder, such as `import "./Card.qml"`. Same-folder types resolve
    on their own, and such an import fails when Ryoku loads the file.
  - `names:Quickshell.shellPath->Host.shellPath@inir.host` replaces a whole name
    (single or dotted) in a `.qml` file — never in a string, a comment or a
    regex literal — and, where it replaced something, adds `import inir.host`
    after the last import line unless the module is imported already. A `.js`
    file is left alone.
  - `words:iNiR->Shima` renames a whole word in what a person reads: string
    literals of `.qml` and `.js`, and lines of `.json`. Paths, ids, longer names
    and strings that name the author (`snowarch`) keep it.
  - `imports:root-uri->inir:qml/inir` turns imports of upstream's shell root
    (`"root:services"`) into the payload's module, or a relative path for a `.js`.
  - `ipc:hub->shimaHub` renames `target: "hub"` written directly inside an
    `IpcHandler` object; qualified names and wrapper types ending in
    `IpcHandler` count, the target of any other object does not.
- `adapters` are port files that Ryoku owns, such as entry points, service
  bridges and `qmldir` files. `target` is a glob. The adapter is never merged.
  When upstream changes an adapter's source, the update lists a `carry` entry
  with upstream's own diff since the adapter was last looked at, says how many
  of the added lines the adapter already has, and repeats the entry every run
  until someone runs `resolve` for it. An adapter whose text equals upstream's
  after transforms is reported as "could be a merged file". An adapter may live
  under the item's `adapters/` folder, and the bot then copies it over its
  target.
- `bindingSources` names upstream shortcut files that the keybinding ledger
  tracks.
- `watch` lists name sets the bot reads at upstream's head and compares with a
  ledger the item keeps. Names upstream has and the ledger lacks become one
  conflict per watch, with each name and the file that brings it; a ledger row
  upstream no longer has is a warning, unless the row says `"ours": true` (Ryoku added
  it). Settled by adding the row. The readers:
  - `inir-options` reads the option paths of `ConfigOptions.qml` and of each
    family's `*ConfigSchema.qml` (the family's slot name comes from its
    `plugin.json` `configKey`), against `data/settings-map.json` (`rows[].path`;
    a path may end in `**`).
  - `inir-helper-verbs` reads the first word after `Directories.inir`,
    `Directories.accelPath`, `accel-run` and `ShellExec.inir([` in the mapped
    upstream QML and JS, against `data/helper-contract.json` (`verbs[].program`,
    `verbs[].verb`). A verb given by a variable is listed as "computed in
    <file>" until the ledger's `computed` list has it (`in`, `calls` as the
    number of such calls, `reason`).
  - `folders` lists the names directly under `path` (an upstream glob ending in
    `*`); its ledger is the `known` list inside the entry itself, so a new
    upstream family asks for a decision.
- `budget.maxPatchedLines` caps the lines the port changes after transforms;
  `status --fetch` exits non-zero above it.
- `generate` names the generators that write whole port files from sources the
  item carries. `caelestia-config` writes `qml/config` from the plugin headers in
  `data/source/plugin/Config`. The bot runs them after merging. When one cannot
  read a changed source, that source is held back as a conflict.
- `origin` is `ryoku-original` for an item with no upstream. It then lists no
  upstreams and the bot skips it.

Schema-1 files still load: their mappings become exceptions and their protected
globs become adapters. `tools/new.py subshell <id> --upstream owner/repo
--revision <commit>` writes a schema-2 file with no rules yet.

## Lock, divergence and conflicts

`data/upstream/lock.json` records, for each port file, the upstream path, its git
blob id and sha256, the sha256 after transforms, and `since`: the upstream
commit the file was last merged with. The bot merges each file against its own
`since`, so a file backported from a newer commit, or one left behind by a
conflict, still gets the right base.

`tools/upstream.py status <id>` writes `data/upstream/divergence.json`. It classes
every port file as `identical`, `transformed-only`, `patched` (with lines
changed), `adapter`, `ryoku-only`, `dropped` (mapped but absent) or `unverified`
(no lock entry yet). Offline it compares the lock's digests. With `--fetch` it
reads upstream, counts patched lines and fills missing lock entries. These files
ship with the item, so run `python3 tools/build.py` before committing them.

`data/upstream/conflicts.json` lists what an update left for a person.
`build.py --check` fails while it lists anything. Each entry has a `kind`:

| Kind | What it asks |
| --- | --- |
| `missing` | Several files cannot load for one missing module or folder. `files` lists them with their other findings (`also`). Resolve the cause by its `path`; a file with another fault keeps its own row. |
| `licence` | The upstream licence or notice changed. Read it first. |
| `shortcut` | New shortcut or IPC names, all in one entry. Record a command or a reason for each in `data/keybindings.json`. |
| `adapter` | A file Ryoku owns or keeps different lacks `items` that the merged files now use. |
| `carry` | Upstream changed what a Ryoku adapter is made from. Read `diff`, carry over what matters, then resolve. |
| `inir-options` | Upstream option paths with no row in `data/settings-map.json`. |
| `inir-helper-verbs` | Upstream helper verbs with no row in `data/helper-contract.json`. |
| `folders` | Upstream folders the watch does not list. Add them to `known`, or exclude them. |
| `removed` | Upstream removed a file Ryoku had edited. Drop it, or keep it as Ryoku's own. |
| `broken` | A file uses a type that upstream removed or moved. |
| `link` | Upstream links to a folder. Add a rule for the files behind it, or exclude it. |
| `store` | The store's checks refuse the merged file. |
| `source` | The bot could not read or place the file. |
| `merge` | Both sides changed the same lines. `places` lists them. |

A `merge` entry with `places` is a file that already holds every other upstream
change, with Ryoku's text at the listed lines. Each place gives the line, the
text both sides started from (`was`) and the text upstream has now (`upstream`).
An entry with `kept` instead is a file whose half-merged form would not read as a
file, for example with an open brace too many. That file is as Ryoku had it.

Settle each entry, then record it:

```sh
python3 -B tools/upstream.py resolve python qml/bar/TopBar.qml
```

That drops the entry and moves the file's `since` to the current pin. Rebuild
the manifest with `python3 tools/build.py` before committing.

## Per-file updates

For every upstream commit range the bot:

1. applies the transforms to the merge base and to upstream, then three-way
   merges them with the port file, so a renamed import is not a conflict;
2. settles the overlaps that need no judgement, and lists each in the PR:
   - both sides changed only spacing, or different words of the same lines. A
     number or a dotted name counts as one word;
   - both sides changed the imports. The changes of both stay, unless they want
     two versions of one module;
   - upstream now has the lines Ryoku had added;
   - upstream edited lines Ryoku had removed. They stay out. In code this also
     holds when Ryoku wrote other, shorter lines there, none like the old ones,
     and upstream added nothing;
   - in code, upstream only added lines before or after the ones Ryoku changed.
     Both stay. Two additions at the same point stay open;
   - in code, upstream only dropped `typeof X !== "undefined" &&` guards.
     Ryoku's lines stay;
   - a `.json` file whose two sides changed different keys is merged key by key,
     in Ryoku's order and layout;
3. leaves every other overlap open. The file takes all other upstream changes,
   keeps Ryoku's text at the open places and its `since`, and becomes one
   `merge` entry. A merged file that would declare an id, property or function
   twice, or has a bracket too many, is not written;
4. moves the `since` of each clean file forward;
5. follows upstream renames, moving the port file when a rule places it
   elsewhere. A file deleted in one place but present at another path, in the
   same upstream or another one, that maps onto the same port file is a move: the
   port file stays and is merged against its old content. Relative imports
   Ryoku added to a moved file follow it. A file upstream removed, that no file
   in the item names and where Ryoku changed only imports, indentation or how a
   character is written, is removed too;
6. adopts new upstream files that match a rule. A mapped file Ryoku dropped on
   purpose stays out when upstream edits it;
7. keeps Ryoku's `qmldir` files in step with the files that were added, moved or
   removed beside them, and lists a file that used a type which is now gone;
8. lists a `carry` entry with upstream's own diff when the source of an adapter
   changes, kept on every run until someone resolves it. Three cases need no
   entry, and the PR lists each: the adapter already has upstream's new lines
   between the same neighbours and no longer the old ones; a `qmldir` whose new
   lines the bot could all add, because the port has their files (a type that
   arrives later is listed wherever upstream lists it); and a new file under an
   adapter glob such as `qml/scripts/**` that nothing names, which is listed as
   "not carried" and kept in `data/upstream/uncarried.json`, so it is asked
   about when a later change starts naming it. A file that is held or removed in
   the same run, and whose update no longer uses the type that is gone, gets no
   `broken` row of its own: its row says that the old copy is broken until then.
   It also lists a conflict on
   the adapter when merged files start using properties, functions or signals
   that upstream has and the adapter lacks, and on any other file Ryoku keeps
   different, when only one file has that name. Such a file parses and then
   fails while the shell runs, so add the members before resolving it;
   a watch pass (see the integration file) compares upstream's lists with the
   ledgers the item keeps;
9. updates the keybinding ledger. Decisions follow a shortcut by name, and only
   new names wait for one;
10. looks for things a fresh Ryoku does not have (next section);
11. advances the pin, even when files conflict.

Fixed rules settle what needs no judgement, and the PR lists each file:

- an import that passes through an upstream folder symlink points at the folder
  the link names, where the port holds nothing at the link. A link whose files
  are mapped or excluded asks nothing;
- a new file under a `tests/` folder stays out unless code of the item names it
  or imports the folder;
- a file that a part loads by a fixed path, and does not hold, joins
  `[shell] shared` when it is plain data (a picture, sound, font or JSON) or the
  port already ships it. New scripts, QML, JavaScript and computed paths stay
  with a person. If the addition would cost the update, it is dropped.

One bad file does not cost the rest. When the catalogue checks refuse a merged
file (a security finding, an unknown module, a direct compositor call), or an
extractor can no longer read its source, that file keeps its old content and
becomes a conflict with the reason. That old content does not have upstream's
change, so the row also says it is still to be merged and lists the places where
both sides changed the same lines. Problems that no single file causes, such as
a part's `include` or a generated index, are listed under "To fix before this
can merge". `build.py --check` fails until the list is empty.

### What a fresh Ryoku lacks

The bot reads every incoming file for QML modules, programs, Python packages,
system services and `qs -c <name>` calls to a configuration Ryoku does not have. Whatever the port did not use before and `tools/shipped.json`
does not list is at the top of the PR, modules first. A missing module stops
every file that imports it, and everything that uses those files. Modules are
also refused by the same import check `build.py` runs, unless
`requires.qmlModules` names them and only a loaded file imports them
([shells.md](shells.md)). Programs, packages and services are read from
commands and scripts by pattern, so check a name before acting on it. A program
that only a compiled binary or a computed command starts is not found.

A pin stays where it is only when upstream history was rewritten. A changed
upstream licence or notice, a new global shortcut without a ledger decision or a
file that would register a platform chord is a conflict. Static
catalogue validation still rolls back the whole update on failure, including the
generated manifests and registry, when a security finding or malformed metadata
cannot be put down to one merged file. An upstream symlink to a file in the same
tree is read as that file; a link to a folder is a decision. Symlinked output
files or parents are refused before any file is written. Policy changes to `integration.json` must be
reviewed on the base branch first; only the pins move on the rolling branch.

Each update bumps the port's patch version once: a version the base does not have
yet is reused. The bot never pauses a download. Open points keep an update out of
the Store, because `build.py --check` fails until they are settled. Shima's separately assembled optional runtime keeps its own
`data/runtime/upstream.json` pin, patches and integrity checks; this tool does
not advance it.

## Bootstrapping a port

`adopt` writes a candidate integration for a port that has none:

```sh
python3 -B tools/upstream.py adopt gokko --upstream 0-ss/MacShell --branch main
```

It matches each port file to an upstream file by git blob id, then by line
similarity with a bonus for the same file name. It writes
`data/upstream/integration.candidate.json` (disabled, exceptions only) and prints
every match with its score. It never overwrites an existing integration or a
port file. Review the matches, turn repeated shapes into rules, add exclusions
and adapters, rename the file to `integration.json` and enable it.

`discover-pin` finds the upstream commit a port really matches. It walks the
upstream history of every mapped file and reports the commit that matches the
most files. With `--write` it records each matching file's `since` in
`lock.json`. Transformed files are compared after transforms, against the 40
newest versions of each file.

```sh
python3 -B tools/upstream.py discover-pin iris --write
```

## Automatic update PRs

`upstream-updates.yml` runs daily at 07:23 UTC, or manually for one item and
base branch. Its matrix is `tools/upstream.py list --json`, every item with an
integration that tracks an upstream, so a new port joins without a workflow
edit. Items run one at a time. Each item has one rolling `upstream/<id>` draft
PR; the bot never merges it. When the content of a draft reaches the base by
hand, the next run finds nothing left to add, closes the draft and deletes its
branch.

The workflow reads trusted tools from the base branch and works in a separate
candidate checkout. A branch that only the bot has committed to restarts from the
newest base, so version bumps on `unstable-dev` never jam it; the old commits stay in its
history. Once a contributor has committed, the branch is kept and a newer base is
merged normally, regenerating only generated manifest/registry conflicts. Source
conflicts require review. No reset or force push is used; a remote advance
rejects the push. Existing maintainer PR notes remain outside the generated block.

No upstream installer, executable, test or extractor input runs in the
write-token job. Upstream bytes are only read: archive bytes are checked against
git blob ids and read without extraction, and transforms and extractors are
static text readers. The publishing step alone receives credentials. An existing
ready PR returns to draft before another update is pushed. Publication refuses
to reuse a head that already has a PR targeting another base branch.

PR creation and read-only CI dispatch recover on the next run even when the
source pin has already advanced. A PR-body marker records the commit for which
GitHub accepted the dispatch; it does not claim tests passed. Unchanged runs
preserve ready status and do not dispatch again. If dispatch succeeds but its
marker cannot be saved, retry may dispatch that commit twice.

The pull request is titled `Update <name>` and says in a few plain sentences what
is left for a person. The full list is `data/upstream/UPDATE.md` on the branch: it
starts with one line of counts, then lists in this order: what the
update needs that Ryoku does not ship, blockers, what changes for people, the
decisions, the files to merge by hand with their lines, and the checks that still
fail. Settled overlaps, new files, shortcut changes and upstream authors are
folded below that. Findings are shortened there; `data/upstream/report.json` and
`conflicts.json` have the full text. `data/upstream/credits.json`
keeps full commit lists across batches; `acceptedRevision` identifies what was
actually imported. Existing licences, NOTICE and original git authors remain.
Maintenance commits do not add co-authorship trailers. `inspect` writes the same
report to a folder without touching the repository, and also runs on a
disabled integration. It does not run the catalogue checks, so `prepare` can list
more `store` entries.

When GitHub only refuses to open the pull request itself (the repository setting
below), the branch is pushed, the run ends green, and one issue, "Upstream
updates ready to open", keeps one row per item: one line of counts (commits,
files, conflicts, problems to fix), the branch, and a link that opens the pull
request with title and base filled in. The bot rewrites that issue in place after
every full run, says once which setting lets it open them itself, and closes it
when no row is left. A real failure opens one issue, "The upstream update bot is
failing", which groups the items by reason; later runs rewrite it, comment when
another item starts to fail, and close it after a run that is green for every
item. Any other refusal stays a failure. Runs for one item or another base leave
both issues alone.

After resolving a PR, run independent/full/mixed/unload checks, both desktop
design sources and palette modes, new native images for changed UI and current
resource measurements. Previous images and measurements are historical, never
relabelled.

## Shortcut ownership and contribution gates

| Default | Owner | Public command |
| --- | --- | --- |
| Super+W | Ryogami | `ryogami wallpaper ui` |
| Super+V | Ryoku clipboard | `ryoku-shell clipboard` |
| Super+Escape | Ryoku control menu | `ryoku-shell quicksettings` |
| Super+, | Ryoku Hub | `ryoku-shell hub open` |
| Super+. | Active subshell's settings | `ryoku-shell subshell-settings` |
| Super+Space | Launcher | `ryoku-shell launcher` |
| Super+K | Kit | `ryoku-shell cheatsheet` |
| Super+Tab | Overview | `ryoku-shell overview` |
| Super+L | Lock screen | `ryoku-shell lock` |

These are platform chords. An item never binds them; Ryoku routes them to the
component the user selected. The first five must appear in every ledger as
`platform` rows. Follow any user remap in Settings. Never install upstream
compositor keymaps. Window-management defaults stay in Ryoku's provider
catalogue. Optional commands use public services/IPC; custom chords are
registered through Ryoku Settings > Windows > Keyboard shortcuts, preserving
user overrides.

Every port includes `data/keybindings.json` and generated
`data/KEYBINDINGS.md`; the subshell template includes the five documented platform
actions. An item with its own `repo` says it under `[access]` instead and needs no ledger. Inventory all upstream definitions and local global-shortcut objects,
including dynamic ones.

Definitions are classed by where they come from:

- A compositor keymap (any source that is not `.qml`, `.js` or `.mjs`) is
  excluded automatically, because Ryoku never installs it. The bot refreshes its
  digest and inventory on its own.
- An in-window `Shortcut` or other script line registers no global chord and
  ships with its file; it is excluded automatically too.
- A QML `GlobalShortcut`, `CustomShortcut` or `IpcHandler` definition needs a
  decision: record a working command or remap, or explain a deliberate
  exclusion. `unported` blocks acceptance. An upstream update keeps the decision
  for every name it already had and asks once, in one entry, about the new ones.
  Wrapper and qualified types count too: any type whose name ends in `GlobalShortcut`, `CustomShortcut` or `IpcHandler`, such as ii's
  `CompositorGlobalShortcut`, `BusIpcHandler` or `Hyprland.GlobalShortcut`.
  Each row records the shortcut's `name` or the IPC `target`, in any
  declaration form, including `property IpcHandler h: IpcHandler { ... }`.

JSON alone is not proof that a command or registration works. Verify both with
native provider tests.

```sh
python3 -B tools/keybindings.py inventory path/to/bindings.lua
python3 -B tools/keybindings.py announce subshells/my-shell
python3 -B tools/keybindings.py check --base origin/unstable-dev
```

Keep relative source paths, exact digests and definition IDs (`sourceId`).
Inventories cover Lua calls, KDL chords, QML shortcut objects, Sway
`bindsym`/`bindcode` and Mango `bind` variants. Unresolved variables and keycodes
retain their raw definitions for review rather than guessing a chord.

## Activation and permissions

Scheduled workflows run from the repository default branch. Publish and merge
this workflow/tooling there to activate daily runs. A manual trial can choose the
implementation branch as both workflow ref and base. Under repository Settings >
Actions > General, turn on "Allow GitHub Actions to create and approve pull
requests"; an organization can force it off. Without it the branch is still
pushed, the run ends green, and the "Upstream updates ready to open" issue links
each one so a person can open the PR. The maintenance job
uses contents, pull-request and workflow-dispatch write permissions, with no
automatic approval or merge. The setting also lets workflows approve pull
requests, but `unstable-dev` needs a code owner's approval, which a workflow
cannot give.

The repository token needs no extra secret. Explicit read-only workflow dispatch
avoids depending on PR-event runs that GitHub may hold for approval. See
[GitHub token behavior](https://docs.github.com/en/actions/concepts/security/github_token)
and [repository workflow settings](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository).

An organization can supply an optional short-lived App token as
`UPSTREAM_BOT_TOKEN` through its existing secret infrastructure. Do not use the
release bot's App for it: that App may push to `main`. No account
password or token belongs in git. Permission errors stop publication without
switching accounts or force-pushing.

## Derived contributions

Widget rosters, colour schemes, presets and component candidates are generated
from upstream sources, not written by hand. `integration.json` `derive` lists the
extractors:

```json
"derive": [
  {"extractor": "serpantinum-widget-registry", "from": "src/quickshell/widgets/WidgetRegistry.qml",
   "translations": "src/assets/languages/en.json", "prefix": "python"},
  {"extractor": "json-palettes", "from": "src/assets/themes/*.json"}
]
```

`from` is an upstream path or glob. The extractor reads the item's own copy,
found through the integration rules, or through `local` when an entry sets it.
That keeps `build.py` offline and deterministic. When the bot runs on upstream
head it reads the checkout instead, and writes nothing, to list what is new in
the PR body. A source the item does not carry yet is a warning; its derived
files stay as they are until the bot materialises it.

| Extractor | Reads | Produces |
| --- | --- | --- |
| `ii-widgets-registry` | ii `WidgetsRegistry.qml` `builtinWidgets` (`widgetId`, `name`, `category`, `qmlPath`, `icon`, `configPage`) | roster |
| `serpantinum-widget-registry` | `WidgetRegistry.qml` `types`; one size per variant; `translations` resolves `I18n.t` keys | roster |
| `inir-widgets-list` | iNiR `widgets.list`, one widget folder per id; name, icon and sizes from its `widget.json` | roster |
| `macshell-widgets` | MacShell `MacWidgets.qml` `typeNames` and `sizeNames` | roster |
| `macshell-accents` | MacShell `MacDock.qml` `accentChoices` and the System Settings tones (`contentSolid`, `card`, `text` as `dark ? ... : ...`); one scheme per accent with a dark and a light palette | `data/colorschemes/<id>.json` |
| `json-palettes` | Serpantinum theme JSON, Omarchy `colors.toml` | `data/colorschemes/<id>.json` |
| `json-presets` | style preset JSON; `settings` maps keys to Ryoku settings, `drop` names dropped keys with a reason | `data/presets/<id>.json` |
| `caelestia-schemes` | Caelestia CLI `data/schemes/<name>/<flavour>/<mode>.txt`; one scheme per name and flavour, the base flavour (`default`, `medium`, `main`) or a single one left out of the id | `data/colorschemes/<id>.json` |
| `scheme-presets` | the source of the colour scheme extractor `schemes` names; one preset per palette that wears that scheme in its mode (`system.mode`, `system.colorscheme`), a scheme's light palette under `<name>-light`. `windows` adds one `system.windows` block to every preset (an upstream whose themes put the accent on window borders); `schemeOptions` passes the scheme extractor its own entry keys | `data/presets/<id>.json` |
| `omarchy-themes` | Omarchy `themes/<name>/colors.toml` (mode, colour scheme) and the window look picking the theme gives: the theme's `hyprland.lua`, else the borders `template` (`default/themed/hyprland.lua.tpl`) renders, over `looknfeel` (`default/hypr/looknfeel.lua`); every preset carries the borders and each window key some theme changes. Other Lua calls are left out with a warning | `data/presets/<id>.json` |
| `iris-looks` | iNiR `IrisThemes.qml` `curated` with `extraPaths`, `excludedPaths` and the fallbacks of `IrisOptions.qml` (`options`) `studioRows`; `prefix` is the store prefix, `design` the dock design, `dock` each dock path's key in it, `drop` names paths left out with a reason | `data/presets/<id>.json` |
| `component-folders` | the folders under `from`; `folders` maps names to kinds, `ignore` gives reasons, `manifest` names a file holding `name` and `description` | component candidates |

The roster goes to the file of the item's `[[provides.desktopWidgets]]` row
(`widgets` picks the row when there are several). Widget prefixes are `prefix`
plus the widget id in camel case. Colour schemes, presets and components get the
id `<item>-<name>`. `data/upstream/contributions.json` records what was derived.
The build turns its `colorscheme`, `preset` and `settings` rows into provides
rows; a hand-written row with the same id wins.

Extractors read source text; they never run it. QML registries are read as
literals, and only `String.fromCodePoint`, `Translation.tr`, `I18n.t`,
`Qt.resolvedUrl` and the `typeof I18n` guard are evaluated. Anything the
extractor needs that is not one of these fails the run, and so do unknown keys
and malformed files. Nothing is dropped silently. These are warnings instead:

- a registry entry without its face file;
- a face folder without a registry entry;
- an upstream folder that is neither mapped nor ignored;
- on a bot run only, a mapped folder that upstream no longer has (the item tree
  carries just the folders it ports, so a build does not warn about the others);
- an empty or wallpaper-generated palette.

Names in `identityExclusions` are left out with a warning. Shima excludes the
`mascot` widget this way, because iNiR does not license Kira.

Palettes map onto the Noctalia roles by inverting each port's own bridge. A
Serpantinum theme is light when its `base` colour is light. Preset settings never
carry palette, light/dark or design keys; a mapped setting that Ryoku protects
fails the run. What an upstream theme changes outside the shell goes to the
preset's `system` block instead ([items.md](items.md#data-kinds)). The
`ambxst-preset-dirs` entry's `system` list (`windows`, `fonts`, `mode`,
`colorscheme`) derives it from each Ambxst preset the way Ambxst applies it:
`compositor.json` with its `sync*` toggles for windows, `theme.json` for fonts
and light, dark or OLED, and `wallpaper.json` `activeColorPreset` for the colour
scheme, resolved to the scheme derived from `assets/colors/<Name>`. An Ambxst
colour role with no Ryoku palette role fails the run. `fontFamilies` maps an
upstream font family to the one the item ships under `[[fonts]]` when the names
differ (0xta: `"Terminus"` to `"Terminus (TTF)"`), in the system fonts and the
item's own `theme.font`/`theme.monoFont` settings alike. The font files are not
derived; update them by hand with their checksums in `PROVENANCE.txt`.

### Overrides

Upstream does not carry Ryoku's labels, Material icon names, Japanese gloss or
prefixes. `data/upstream/contrib-overrides.json` holds them, keyed by id, and
wins over derived values:

```json
{
  "schema": 1,
  "desktopWidgets": {
    "mediaControls": {"prefix": "irisMedia", "label": "Now Playing", "icon": "music_note", "gloss": "音楽", "sizes": ["small", "medium", "large"]},
    "editorial": {"kind": "canvas", "sizes": []}
  },
  "colorscheme": {"python-ayu-dark": {"name": "Ayu Dark", "description": "..."}},
  "preset": {"python-calm": {"name": "Calm"}}
}
```

Widget overrides take `label`, `gloss`, `prefix`, `icon`, `kind` (`face` or
`canvas`), `sizes` and `style` (`ryoku` or `original`, the look the widget starts
in; see `docs/shells.md`). Colour scheme and preset overrides take `name` and
`description`. Any other field fails the run, and an override that matches
nothing is a warning.

Without an override, a widget's label comes from upstream and its icon is
`widgets`.

```sh
python3 -B tools/upstream.py derive python
```
