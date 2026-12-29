# Ryostore

The subshell catalogue for Ryoku v2 Hyperion. Every item is one folder with its source, metadata, licence, preview, tests and a generated manifest. Ryoku itself ships only the Orpheus and Kairos subshells; everything else lives here.

[neur0map](https://github.com/neur0map) is the creator, owner and lead developer of Ryoku, and [dodo986](https://github.com/dodo986) is the top contributor to this store. Each item names the people who made it.

| Branch | What it is | Who gets it |
|---|---|---|
| `unstable-dev` | where every pull request goes, tried here first | Ryoku on the unstable channel |
| `main` | generated: every item at the commit `stable.json` pins it to. Nobody edits it | everyone else, and every Store app already installed |
| [`old`](https://github.com/Ryoku-dev/ryostore/tree/old) | the v1 catalogue, for old installations | Ryoku v1 |

Store apps from before the two tracks read `main/subshells/registry.json` and fetch items from
`main`, so they only see pinned versions, in the fields they accept. Newer apps read
`main/tracks.json`, which lists both versions of each item and the commit each lives at.
Items reach stable one at a time: [docs/submissions.md](docs/submissions.md#from-unstable-to-everyone).
The [migration reviews](docs/upstream-reviews/README.md) hold the open upstream proposals carried over
with their original contributor credits.

Run `bash tools/install-hooks.sh` in a trusted checkout to install the local
scanner. Each reviewed exception in `security/exceptions.json` names one rule
and one file by path and SHA-256, and expires on its stated date. A changed file
needs a fresh review. Reinstall the hooks after reviewing policy changes.

**Made something for Ryoku?** [CONTRIBUTING.md](CONTRIBUTING.md) is the whole guide: the rules, the steps and the three commands (`ryostore new`, `ryostore test`, `ryostore submit`). It also says how to send a rice, which is one button.

**An original belongs to its maker.** Whoever builds on somebody's subshell credits them at the top of the README, and the Store takes no copies passed off as somebody else's own work: [the rule](CONTRIBUTING.md#an-original-belongs-to-its-maker).

To run a store of your own, read [docs/host-a-store.md](docs/host-a-store.md).

## Map

| Path | What it is |
|---|---|
| `subshells/<id>/` | one folder per item, with its real bar, dock, launcher, widgets and extras |
| `subshells/registry.json` | the generated list of subshells and parts |
| `stable.json` | the stable pins: one line per item with its commit and version; `main` is built from it |
| `rices/<id>/`, `rices/registry.json` | saved looks people sent in, and their generated list ([items.md](docs/items.md#rices)) |
| `bundles/<id>/`, `bundles/registry.json` | ready-made setups for one kind of person, like Gamer, and their generated list ([items.md](docs/items.md#bundles)) |
| `templates/` | the starters: a subshell (or one part of it, with `--only bar`, `dock` or `launcher`) and a widget |
| `schema/item.schema.json` | schema for item metadata |
| `schema/preset.schema.json` | schema for preset files, including the `system` block |
| `tools/build.py` | validates items, writes manifests and registries; `--check` requires current generated files and valid measurement records, and lists items whose measurement is pending |
| `tools/parts.py` | prints each item part's files and bytes and the loads the build could not follow, so an owner knows what to declare with `include` ([items.md](docs/items.md#parts)) |
| `tools/contribute.py` | what `ryostore new`, `test` and `submit` run; Ryoku fetches it from here |
| `tools/ryostore_tools/standards.py` | the rules in CONTRIBUTING.md a machine can check |
| `tools/stable.py` | `check` verifies the pins in `stable.json`; `build` writes the stable view `main` carries |
| `tools/new.py` | makes an item from a starter inside this repo |
| `tools/test.py` | runs every item's own tests |
| `tools/upstream.py` | inspects and prepares protected upstream update PRs |
| `tools/keybindings.py` | inventories shortcuts and checks porting announcements |
| `tools/submissions.py` | checks a pull request's form, its repo and its deadline, using the base branch's tools |
| `tools/measure.py` | measures each installed item against Orpheus inside a Ryoku desktop and writes `measurements/<id>.json` |
| `tools/behaviour-allowlist.json` | reviewed exceptions to the compositor, Timer and Process checks ([review.md](docs/review.md#behaviour-checks)) |
| `tools/platform.json` | the Ryoku modules and `shell.services` names items may use |
| `tools/shipped.json` | the QML modules, programs and Python packages every fresh Ryoku has; `tools/shipped.py` measures it |
| `measurements/` | one resource record per subshell; its tier and delta go into the registry ([items.md](docs/items.md#resource-measurements)) |
| `tests/` | tests for the tooling |
| `docs/` | [items.md](docs/items.md) (`item.toml` and folder layout), [shells.md](docs/shells.md) (component contracts), [paths.md](docs/paths.md), [review.md](docs/review.md), [host-a-store.md](docs/host-a-store.md) (hosting a store users can add) |
| `.github/workflows/check.yml` | catalogue validation and read-only item tests; item-owned workflows are named `<id>-*.yml` |
| `.github/workflows/submissions.yml` | the pull request form and labels, without running the contributor's code |
| `.github/workflows/deadlines.yml` | closes a pull request whose checks failed for a week |
| `.github/workflows/stable-view.yml` | rebuilds `main` from `stable.json` on every push to `unstable-dev`, forward only |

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
