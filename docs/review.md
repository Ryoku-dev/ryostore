# Review

What to look for in someone's work is in [submissions.md](submissions.md). This page is the technical side:
what each check does, and how to run an item natively.

## What CI checks

`.github/workflows/check.yml` runs on every push and pull request:

1. `python3 tools/build.py --check`: validates every item and every rice, and fails when a committed `manifest.json` or `registry.json` differs from what the build would write, or when a measurement record is invalid ([items.md](items.md#resource-measurements)). A missing or older record for a downloadable item is printed as `measurement pending` and does not fail: measuring is the Store's job. Older records for paused or unlisted candidates produce warnings and no resource metadata.
2. `python3 -m unittest discover -s tests -p 'test_*.py'`: the tooling tests.
3. `python3 tools/test.py`: every item's own tests.
4. `qmllint` on changed `.qml` files; only parser errors (`Expected token`, `Unexpected token`, `Syntax error`) fail, because items import modules the runner does not have.

`tools/build.py` checks, per item:

- `item.toml`: known fields only, types, id equals the folder, semantic version, SPDX-style licence, `https://` upstream, colours, `listed`, `downloadPaused` with its reason, `[requires]` values, `[shell]` values including `owns`, `ownsSetting` and `hubEditor`, contribution fields and unique ids;
- the fixed folder layout ([items.md](items.md#folder-layout)); entries and option folders under `qml/`, scripts under `bin/` and executable; every `[shell] modules` root has a `qmldir`;
- `preview.webp` is a 1920x1080 WebP; every referenced file exists inside the item; desktop-widget rosters are arrays of valid records;
- the import gate ([shells.md](shells.md#imports)): every module is one a fresh Ryoku has, the item's own, or a declared one the item loads without, `qs` is never used, relative imports and `.js` includes stay inside the item and point at something it has, and an unqualified `shell.services` import does not collide with a local type;
- the security screen: no symlinks or special files, no compiled executables, no private keys or tokens, no privilege escalation in shell scripts, file count and size limits;
- the behaviour checks below, for subshells;
- `measurements/<id>.json`: a full lab run whose tier matches its delta and whose delta matches its absolute numbers, not newer than the item, with no leftover processes, and no record without an item. A missing or older one is pending, and `tools/stable.py check` refuses a stable pin without one.

Every message names the file and the field or line.

A rice has its own, shorter list in `tools/ryostore_tools/rices.py`: exact `item.toml` fields, only the look in `rice.json` (no keys, rules, startup programs, commands, places, accounts or folders), no file the look doesn't name, pictures at least 1280x720 and all different, and 30 MB in all.

## Behaviour checks

`tools/build.py` reads every QML, JavaScript and script file under `qml/` and `bin/` (comments ignored) and fails on:

- **A direct compositor call** without the matching `requires.windowManager`, outside the `paths` of a part gated on that compositor (or `barPaths`, or `sharedCompositorPaths`; [items.md](items.md#compositor-gates-on-parts)): `hyprctl`, `import Quickshell.Hyprland`, `HYPRLAND_INSTANCE_SIGNATURE` or the Hyprland sockets (`hyprland`); `niri msg` or `NIRI_SOCKET` (`niri`); `WAYFIRE_SOCKET`, `wf-msg` or Wayfire IPC (`wayfire`); `swaymsg`, `SWAYSOCK`, `I3SOCK` or `import Quickshell.I3` (`sway`). One finding per file and compositor.
- **An ungated repeating Timer**: `repeat: true` with `running: true`, or with an interval of 1000 ms or less (Qt's default when unset) whose `running` binding names nothing about visibility or activity (an identifier containing visible, hidden, open, shown, active, hover, playing, focus, pressed, drag, loading, busy, pending, running, count, length, want, pop and similar).
- **A self-restarting Process**: its `onExited`, `onRunningChanged` or `onFinished` starts it again (`running = true`, `<id>.running = true`, `<id>.exec(...)`), directly or through a Timer whose trigger starts it, with no condition except its exit status. A restart behind a pending-work, wanted or retry-count condition passes.

Use the Wm facade instead of a compositor, gate the Timer on what makes it needed, or bound the restart. When the code is right as it is (a call that checks the running compositor first, a clock the bar always shows), add an entry with a reviewed reason to `tools/behaviour-allowlist.json`:

```json
{"item": "subshells/gokko", "check": "compositor", "file": "qml/upstream/MacBar.qml", "key": "hyprland", "reason": "Every hyprctl call checks macWm.provider first."}
```

`check` is `compositor`, `timer` or `process`; `key` is the compositor, or the object's `id` (`Timer@<n>` / `Process@<n>` for the n-th one without an id in that file), exactly as the build message prints it. An entry that matches nothing fails the build, so the list stays current.

## Measuring items

Contributors never measure. A maintainer measures in the Hyperion lab after a version bump lands, and at the latest before pinning it to stable: the `measurement pending` lines at the end of `python3 tools/build.py --check` are the list. The lab is a container with the released Ryoku desktop; [tools/lab/README.md](../tools/lab/README.md) covers building, using and removing it. From this checkout, on the host:

```sh
sudo tools/lab/lab build      # once, and to update Ryoku
sudo tools/lab/lab boot       # serves this checkout, read-only
sudo tools/lab/lab desktop
sudo tools/lab/lab measure <id>...
cp /var/lib/ryoku-lab/captures/measurements/*.json measurements/
python3 tools/build.py && python3 tools/build.py --check
```

`lab measure` runs `tools/measure.py` once per item with no other Store item installed, because the shell's memory grows with everything that is installed. One item takes about six minutes with its Orpheus baseline (`--settle 90 --window 60 --linger 10`). `measure.py` refuses to run outside a container unless given `--allow-host`, and restores the bar style that was active.

For an item that provides only desktop widgets, start with its widgets off. The lab keeps Orpheus as the bar, turns the widgets on, waits for the Store to report the item prepared and in use, and restores the previous widget settings after sampling. This only runs inside the container.

An item whose `requires.windowManager` names one compositor is measured in a session of that compositor, against Orpheus in the same session: the Store does not install it anywhere else, so a niri session would keep measuring an older version. The lab runs niri only, so an item that requires Hyprland as a whole (Imi today) still needs a Hyprland session of its own.

PSS readings move by up to about 15 MB between identical runs, so an item measured near a tier boundary (30 or 80 MB) can change tier from one run to the next without changing.

## What reviewers check

- One focused item with a maintainer who answers.
- A licence that allows redistribution, with upstream credit, notices and provenance kept.
- A preview that shows the submitted item.
- A clear account of processes, files, network access and external dependencies.
- Behaviour on Hyprland, niri and Wayfire, or a declared `windowManager` gate; every allowlist entry's reason checked against the code.
- Nothing runs while the item is not in use: no work outside the Scene and contributions, no second bottom-layer surface.
- Lifecycle scripts that clean up after themselves, and a `[runtime]` only when the item needs its own process.
- Tests for parsing, state and non-obvious integration points.
- A version bump and regenerated files with every update.

A green check is not a security review. Read the source together with what the pull request says it does, and turn down code nobody can understand or maintain.

## Modular Hyperion acceptance

Use [the porting matrix](porting.md#6-run-a-native-acceptance-matrix) for each
entry and [the media checklist](showcases.md) for every final image. Check source
modules from the checkout, not an older deployed Ui module; the shared Desktop
harness stages Ui, Lithic and its relative font directory. Independent parts
must unload without residual layers or resource claims. Test full-only ownership
switches after selecting a foreign bar. Inspect ordinary surfaces in all four
live styles and both light/dark palettes.

Keep native evidence, resource certification and owner acceptance distinct.
No item needs a measurement to be listed on unstable-dev; a stable pin does,
unless it is paused. Existing stale measurement records are
historical, never evidence for a bumped version. No review may rename an old
record to make a release gate pass.
