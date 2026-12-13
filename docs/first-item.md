# Make your first Store item

You do not write a file manifest by hand. You describe your item in `item.toml`,
write its actual code and documentation, and let the build tool calculate the
file list, sizes and hashes. Start by reading [what we accept](submissions.md).

## 1. Start from the working example

Fork the repo, clone your fork and work in a contribution branch. From the repo
root, with Python 3.11 or newer:

```sh
python3 tools/new.py subshell my-desktop
```

For an independent bar instead of a complete desktop:

```sh
python3 tools/new.py subshell my-bar --bar-only
```

Pick one command, not both for the same item. The tool creates an item under
`subshells/`, starting with `listed = false` and `origin = "ryoku-original"`.
It puts the dock and launcher in `qml/components/<kind>/<id>/` folders, which the
build finds on its own, and adds a settings page for the bar and a default
preset that selects every part. It gives each part a unique ID, shortening long
IDs safely. Keep those IDs stable after release. Remove parts your design does
not implement; never advertise a placeholder.

Porting someone else's desktop? Add `--upstream owner/repo --revision <commit>`
(and `--branch` when it is not `main`). The item then names its `upstream` and
gets a `data/upstream/integration.json` for the update bot; see
[porting.md](porting.md).

`customization/` currently contains reserved categories only. Do not copy a
subshell manifest into one and expect it to install. Discuss and implement its
category contract with maintainers first.

## 2. Know which files are yours

| File | What you do |
|---|---|
| `item.toml` | Edit the name, ID, version, author, summary, licence, supported parts and paths. This is the item's description, not its file list. |
| `qml/`, `bin/`, `data/` | Write the actual UI, necessary scripts and shipped assets. Keep each component independent in its `qml/components/<kind>/<id>/` folder and shared services in one place. Presets, colour schemes and settings pages are JSON under `data/`. |
| `README.md` | Explain use, components, dependencies, settings impact, recovery controls, testing and maintenance. Include the folder map. |
| `LICENSE` | Preserve the actual redistribution licence text, not just its short ID. Keep upstream NOTICE files and credit each contributor. |
| `preview.webp` | Replace the example with a real 1920×1080 native capture. |
| `screenshots/` | Add real screenshots and provenance. Put the correct paths in the corresponding `item.toml` galleries. |
| `tests/` | Add checks for real state/behavior and keep native test/capture evidence. |
| `data/keybindings.json` | Inventory and port shortcuts; preserve Ryoku-owned actions. Generate its human announcement with `tools/keybindings.py announce subshells/my-desktop`. |
| `manifest.json` | **Generated.** Never edit its file list, hashes, sizes or modes yourself. |
| `subshells/registry.json` | **Generated.** Never add or edit an item row by hand. |
| `measurements/<id>.json` | Produced by a real maintainer measurement run before releasing downloads. Never invent numbers or bump an old record's version. |

For the fields in `item.toml`, see [items.md](items.md). For a step-by-step port
and the independent bar/dock/launcher contracts, see
[modular-subshells.md](modular-subshells.md) and [porting.md](porting.md).

## 3. Generate the complicated files

After editing your item, run:

```sh
python3 tools/build.py subshells/my-desktop
```

It validates the source and generates:

```text
subshells/my-desktop/manifest.json
subshells/registry.json
```

The manifest is the shipping inventory: every item-relative path with its
SHA-256, size and mode. The registry is the shop list: display information,
component IDs and the manifest's hash. A changed file changes its hash, so run
the build again after your last edit, including README, tests or screenshots.
The command rebuilds the category together so the registry stays consistent.

An error names the file and field. Fix the source file, then run the same build
command again. Do not fix a generated-file error by hand-editing its JSON.

## 4. Run the checks and test the actual desktop

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/test.py subshells/my-desktop
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -p 'test_*.py'
python3 tools/build.py --check
```

`tools/test.py` runs the item's Node tests, Python `tests/test_*.py` files and
shell `tests/*.sh` checks. It must finish with zero failures. Test behavior that
could break: settings migrations, unknown-key preservation, state parsing,
component selection and cleanup. Existing migration tests in
`subshells/tansu/tests/test_settings_migration.py` show a useful example.

`--check` writes nothing. Success prints `catalogue is current`. If it reports
stale generated files, run the build again and commit its output. A paused or
unlisted item can warn about an older historical resource record; a downloadable
item cannot pass with missing or stale measurements.

These commands do not launch your desktop. Before opening the PR, use the
[native acceptance matrix](porting.md#6-run-a-native-acceptance-matrix) in an
isolated Ryoku Hyperion machine/lab. Exercise each part alone, mixed with other
parts, in supported styles and both palettes. Test settings enable/disable,
restore, cleanup and removal. Have another person review it running. Record
the exact commit with `git rev-parse HEAD`, the commands and native results;
keep accessible logs. State hardware limits instead of claiming untested support.

## 5. Prepare the PR

Capture at least four distinct screenshots of that version, including actual
interactions. Follow [showcases.md](showcases.md), then embed the images in the
PR body as well as referencing the item's galleries. Uploads dragged into a
GitHub PR work; repository image URLs must be pinned to the tested head SHA in
your fork. Do not use `main` URLs for files that are not merged yet.

Commit the source and generated files together:

```sh
git add subshells/my-desktop subshells/registry.json
```

Bump the item version for subsequent updates. Rebuild and retest the final
commit, then fill in the PR template. `Machine testing` needs the full current
head SHA, a named tester, a different independent reviewer and accessible logs.
Do not write a reviewer's name unless they actually reviewed it on a machine.

You can check the body before opening the PR:

```sh
cp .github/PULL_REQUEST_TEMPLATE.md /tmp/ryostore-pr.md
# Edit /tmp/ryostore-pr.md with your evidence and screenshot links.
python3 tools/submissions.py check --body /tmp/ryostore-pr.md --base origin/main --author YOUR_GITHUB_LOGIN
```

The local command checks declarations without contacting GitHub. It cannot
grant Official status or certify screenshots, machine tests or quality. Select
`community`; the workflow applies that label, so you do not need label access.
An authorized maintainer may grant Official status after review. Both types
must meet [the same requirements](submissions.md).

Leave new work unlisted or keep downloads paused until a maintainer certifies
the current resources and release readiness. A green check is one requirement,
not permission to remove a release pause or skip human review.
