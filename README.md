# Ryostore

The subshell catalogue for Ryoku v2 Hyperion. Every item is one folder with its source, metadata, licence, preview, tests and a generated manifest. Ryoku itself ships only the Orpheus and Kairos subshells; everything else lives here.

The `main` branch carries the Ryoku v2 catalogue. The [old branch](https://github.com/Ryoku-dev/ryostore/tree/old)
preserves the v1 catalogue for legacy installations. Submit new subshells and
independent parts against `main`. See the [migration reviews](docs/upstream-reviews/README.md)
for the open upstream proposals carried over with their original contributor credits.

Run `bash tools/install-hooks.sh` in a trusted checkout to install the local
scanner. Each reviewed exception in `security/exceptions.json` names one rule
and one file by path and SHA-256, and expires on its stated date. A changed file
needs a fresh review. Reinstall the hooks after reviewing policy changes.

New here? Start with [the first-item walkthrough](docs/first-item.md),
[CONTRIBUTING.md](CONTRIBUTING.md) and [the acceptance requirements](docs/submissions.md).
You write the code and `item.toml`; the build command generates manifests and the
registry. For independent parts, see [docs/modular-subshells.md](docs/modular-subshells.md).
To run a store of your own, read [docs/host-a-store.md](docs/host-a-store.md).

## Map

| Path | What it is |
|---|---|
| `subshells/<id>/` | one folder per item, with its real bar, dock, launcher, widgets and extras |
| `subshells/registry.json` | the single generated catalogue |
| `customization/` | reserved categories for future customization content; empty apart from Git placeholders |
| `templates/subshell/` | the one starter; `--bar-only` keeps only its independent bar |
| `schema/item.schema.json` | schema for item metadata |
| `schema/preset.schema.json` | schema for preset files, including the `system` block |
| `tools/build.py` | validates items, writes manifests and registries; `--check` requires current generated files and measurements for downloadable items |
| `tools/parts.py` | prints each item part's files and bytes and the loads the build could not follow, so an owner knows what to declare with `include` ([items.md](docs/items.md#parts)) |
| `tools/new.py` | scaffolds an item from a template |
| `tools/test.py` | runs every item's own tests |
| `tools/upstream.py` | inspects and prepares protected upstream update PRs |
| `tools/keybindings.py` | inventories shortcuts and checks porting announcements |
| `tools/submissions.py` | checks PR evidence, classification and content declarations using trusted base tools |
| `tools/measure.py` | measures each installed item against Orpheus inside a Ryoku desktop and writes `measurements/<id>.json` |
| `tools/behaviour-allowlist.json` | reviewed exceptions to the compositor, Timer and Process checks ([review.md](docs/review.md#behaviour-checks)) |
| `tools/platform.json` | the QML modules and `shell.services` names Ryoku provides to items |
| `measurements/` | one resource record per subshell; its tier and delta go into the registry ([items.md](docs/items.md#resource-measurements)) |
| `tests/` | tests for the tooling |
| `docs/` | [items.md](docs/items.md) (`item.toml` and folder layout), [shells.md](docs/shells.md) (component contracts), [paths.md](docs/paths.md), [review.md](docs/review.md), [host-a-store.md](docs/host-a-store.md) (hosting a store users can add) |
| `.github/workflows/check.yml` | catalogue validation and read-only item tests; item-owned workflows are named `<id>-*.yml` |
| `.github/workflows/submissions.yml` | PR evidence and tags; declared/confirmed adult content is closed without running PR code |

The reserved customization categories share one parent:

```text
customization/
├── clipboard/
├── desktop-widgets/
├── notifications/
├── quick-settings/
├── rices/
└── ryogami/
```

`customization/desktop-widgets/` is for standalone desktop widgets. Widgets
provided by a subshell stay inside that subshell's item folder.

## One item, independent parts

```text
subshells/<id>/
├── item.toml
├── README.md
├── LICENSE
├── preview.webp
├── screenshots/
├── qml/
│   ├── bar/
│   ├── dock/          # only when implemented
│   ├── launcher/      # only when implemented
│   ├── extras/        # full-desktop features, when present
│   └── shared/
├── data/              # assets and shortcut ledger
├── bin/               # owned scripts, when needed
└── tests/
```

Full presets and packages supplying only independent components share this tree.
`[shell] componentsOnly = true` marks an item without a full desktop preset;
`standaloneBar = true` makes its bar available in Appearance. Users choose full
presets in Desktop > Subshells and mix individual parts in Appearance. No second
category, duplicate source tree or duplicate starter is needed.

## Paths

| What | Where |
|---|---|
| Shipped subshell (Ryoku package) | `/usr/share/ryoku/config/quickshell/shell/subshells/<id>/`, materialized to `~/.config/quickshell/shell/subshells/<id>/` |
| Installed store item (packed) | `$XDG_DATA_HOME/ryoku/subshells/<id>/bundle.tar.gz` |
| Receipt | `$XDG_STATE_HOME/ryoku/store/subshells/<id>.json` |
| Unpacked while in use | `$XDG_STATE_HOME/ryoku/store/unpacked/subshells/<id>/<digest>/` (mirrors the repo item folder) |
| QML module links while in use | `$XDG_STATE_HOME/ryoku/store/qml/<module>` -> `<unpacked>/qml/<module>` |
| Shells index the shell, Hub and daemon read | `$XDG_STATE_HOME/ryoku/store/shells.json` |
| Selections | `~/.config/ryoku/shell.json` `barStyle`, `dock.design`; `~/.config/ryoku/launcher.json` `variant`; `~/.config/ryoku/widgets.json` desktop widget keys |

`$XDG_DATA_HOME` defaults to `~/.local/share`, `$XDG_STATE_HOME` to `~/.local/state`. The digest is a SHA-256 over the item id, version and every file path and hash, so a new version unpacks to a new folder. `RYOSTORE_SHIPPED_ROOT` overrides the shipped root (`${XDG_CONFIG_HOME:-~/.config}/quickshell/shell`) for tests and labs. [docs/paths.md](docs/paths.md) explains when each path exists.

## From repo folder to Loader

Take `subshells/qsbar/` with `[shell] entry = "qml/bar/Main.qml"`:

1. **Repo folder.** `subshells/qsbar/` holds `item.toml`, `qml/`, `bin/`, `data/` and the rest. `tools/build.py` lists every file in `subshells/qsbar/manifest.json` and adds a row to `subshells/registry.json`.
2. **Packed bundle.** `ryostore install subshells qsbar` downloads the files the manifest lists, checks each hash, stores them as `~/.local/share/ryoku/subshells/qsbar/bundle.tar.gz` and writes the receipt `~/.local/state/ryoku/store/subshells/qsbar.json`. Nothing is unpacked or loaded yet.
3. **Unpacked folder.** Once `shell.json` says `"barStyle": "qsbar"` (or a selection names one of the item's contributions), `ryostore internal shells-sync` verifies the bundle and unpacks it to `~/.local/state/ryoku/store/unpacked/subshells/qsbar/<digest>/`, the same tree as the repo folder. Each `[shell] modules` root gets a link in `~/.local/state/ryoku/store/qml/`.
4. **shells.json.** The same sync writes `~/.local/state/ryoku/store/shells.json`: every installed and shipped item, with `entry` set to `<unpacked>/qml/bar/Main.qml`, `inUse`, `prepared`, its contributions, and the active item's `activeOwns`.
5. **Loader.** The shell's `Shells` singleton reads `shells.json`; the bar Loader's source is the active item's `entry`. Contributions load the same way through `Shells.contributions(kind)`. Switching away restarts the shell under the reload cover and prunes the unpacked folder and links.

Shipped Orpheus and Kairos skip steps 1 to 3: their `shells.json` paths are relative to the shell config root.

## The resource rule

An installed item costs nothing unless it is the active bar style or one of its contributions is selected. It stays packed otherwise, no Ryoku file imports it, and a committed switch restarts the shell so nothing of the previous item keeps running.

## Develop for Hyperion

Start at [CONTRIBUTING.md](CONTRIBUTING.md). The [modular subshell tutorial](docs/modular-subshells.md)
explains the folder tree, full presets and independent bar/dock/launcher entries.
[Porting](docs/porting.md) covers platform services, safe preference migration,
live appearance and native checks. [Showcases](docs/showcases.md) documents real
screenshots, component groups and reproducible capture evidence.
