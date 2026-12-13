# Eight-bar Hyperion v2 validation, 2026-11-29

The eight items use `qml/components/bar/<id>/Main.qml`, declare `standaloneBar = true`, and
remain paused for new resource measurements and owner testing. No measurement
was carried forward under a new version. There is no full-desktop preset, dock,
or extra Scene in these items.

| Item and version | Actual component boundary | Inspected native states in the item's `screenshots/` |
|---|---|---|
| QS Bar 1.1.0 | Multi-output bar, existing forms/widgets/popouts/settings; Dock is a bar form | `bar.webp`, `settings.webp`, `layout.webp` |
| Ricelin 1.3.0 | Bar/pill and popouts; independently loadable `qml/components/launcher/ricelin/{Main,Content,Preview}.qml` | `bar.webp`, `expanded.webp`, `calendar.webp`, `settings.webp`, `launcher.webp`, `launcher-search.webp` |
| Dynamic Island 1.1.0 | Bar/islands, controls/timer/notifications/settings; independently loadable `qml/components/launcher/dynamic-island/{Main,Content,Preview}.qml` | `bar.webp`, `controls.webp`, `timer.webp`, `settings.webp`, `launcher.webp`, `launcher-search.webp` |
| Karuma 1.1.0 | Bar/side rail, attached popouts and settings | `bar.webp`, `quick.webp`, `settings.webp` |
| Orbit 1.1.0 | Bar trajectory with attached status popouts | `bar.webp`, `network.webp`, `audio.webp` |
| Sukunabikona 1.1.0 | Mutually exclusive rail and compact bar forms | `rail.webp`, `compact.webp` |
| Chroma 1.1.0 | Bar only, no source-provided independent popouts | `bar.webp`, `light.webp`, `workspaces.webp` |
| Lumania 1.1.0 | Integrated frame/notches, controls and settings | `frame.webp`, `controls.webp`, `settings.webp`, `workspaces.webp` |

Lumania's unused partial AppDock and its dead ShellPreview were removed; they
were not instantiated by its frame and did not have a complete settings
contract. Ricelin and Dynamic Island launcher buttons request the platform's
selected launcher. The launcher entries load alone, acquire native exclusive
keyboard focus, accept actual `wtype` input, and do not construct bars.

All styled backgrounds use the single shared `shell.barkit.StyleRect`. Plain
fills/borders use canonical `CutRect`; gradient and optional `clipContent`
masks are instantiated only when needed. Direct child `parent.color`,
`parent.border` and `parent.radius` references remain valid. Native geometric
tracks, markers, masks and data shapes keep their meaningful geometry. Shared
Theme roles and source Ui.Tokens follow live desktop preferences. The old
per-item colour readers and copied compositor shortcut implementation were
removed. Both Ricelin and Dynamic Island media shortcuts use CustomShortcut.

Ricelin telemetry, weather and spectrum, Dynamic Island spectrum and Chroma
spectrum use shared services. The native checks found and fixed Lumania's idle
audio claim, Dynamic Island's last-bar timer/state retention, unavailable
launcher dispatch calls, clipped popout screenshots, and faint settings text.
Ricelin migrates a saved weather city only when no shared location setting
exists, preserving an explicitly selected shared city or automatic location.

## Reproduction

From the Store root, with the current source Ryoku checkout and stock tools:

```sh
export TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/bars
python3 tools/test.py qsbar ricelin dynamic-island karuma orbit sukunabikona chroma lumania
python3 barstyles/qsbar/tests/native_check.py --ryoku-root /home/nero/Work/hyperion \
  --item-root barstyles/ITEM --wallpaper subshells/python/tests/capture-wallpaper.png \
  --palette "$TMPDIR/palette/forest.json" --capture
python3 barstyles/qsbar/tests/install_check.py \
  --ryostore /home/nero/.cache/ryoku-hyperion-catalogue/bin/ryostore \
  --ryoku-root /home/nero/Work/hyperion --item-root barstyles/ITEM
```

Run the native command for each table row; additionally run it with
`--launcher-only` for Ricelin and Dynamic Island. The palette is the unmodified
output of `matugen --dry-run -j hex --source-color-index 0 image
subshells/python/tests/capture-wallpaper.png`.

The shared Desktop harness stages source `Ryoku/Ui`, `Lithic` and Lithic font
modules ahead of installed modules, and permits the canonical file readers.
Each isolated session changes actual shell/matugen preference files through
all four styles and light Ryoku colours, renders the native item, switches to
an unrelated sentinel surface, switches back, and unloads. Final unload must
leave only the test wallpaper, no resource claims, and no item helper processes.
These are functional checks, not resource-tier measurements.

The packed check generates manifests and a one-item registry only in scratch.
It proves paused-install rejection, inactive packed storage, exact installed
payload hashes, launcher-only preparation where provided, no full-desktop
preset, and selection/removal preserving unrelated component choices and
settings. The repository's generated manifests and registries are coordinator
work and are not updated by these tests.

The source-backed fatal QML lint passes for all eight `qml/` directories with
private source imports, core shell imports and installed native modules on
`RYOKU_QML_IMPORTS`. `tools/test.py` reports eight passed and zero failed,
including workspace isolation, weather migration and Karuma calendar/schema
checks. The older QS Bar size-probe skips without its PipeWire/session setup;
the separate native bar harness runs successfully.

From the core root:

```sh
TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/bars \
  python3 tests/ui/style-rect-check.py --store-root /home/nero/Work/ryostore
```

This passes plain fill, border, real gradient, direct child parent references,
per-corner geometry, clipping overflow and four distinct live design renders.
Its explicit design-API test is separate from the file-preference checks above.

## Evidence and limits

Every `preview.webp` is a real 1920×1080 output capture. All focused WebPs are
direct native grim regions, encoded losslessly without retouching or compositing.
The wallpaper SHA-256 is
`5284474963857d64aa196ac0fed737a9c73d03f1d0719de10cff7e20d6235014`.
The main bars and useful popouts/settings/launcher searches were visually
inspected; Dynamic Island's clock/timer crops were tightened after inspection.

Each item's `screenshots/capture.json` and optional `launcher-capture.json`
record capture time, exact regions, real compositor layers, live preference
reports, unload/helper assertions, raw artifact paths and source/harness hashes.
The platform hashes include Theme, StyleRect, StylePalette and Tokens. Original
native PNGs, logs and private test settings remain at those artifact paths.
The consolidated scratch index is
`/home/nero/.cache/ryoku-hyperion-catalogue/bars/final-validation.json`.
Superseded disposable cases are removed to bound disk usage.

The private desktop has no system bus services or audio device. Network,
Bluetooth, battery and audio controls therefore show honest unavailable/idle
states. No fake songs, hardware, notifications or spectrum data were injected.
Native shortcuts are capability-gated; dispatch on a compositor offering the
global-shortcuts capability is not exercised by the private niri session.
Stock qs warns that it was built against Qt 6.12.0 while Qt 6.12.1 is installed;
the recorded rendering and lifecycle checks pass in that environment.
Hardware actions, fresh resource measurements and owner acceptance remain
release gates. No packages were installed, and no live desktop or config was
changed. No commit, push or merge was performed.

### Coordinator visual follow-up

The final gallery review found the Layout image duplicated Bar settings. A fresh
native QS Bar run now navigates both pages through the public `qsbar settings`
IPC, and the Layout direct region fits its actual shorter window. The distinct
populated pages and four live designs/load/switch/unload pass in the follow-up
record referenced by `bars/final-validation.json`. The shared native helper also
reuses Desktop's runtime alias rather than creating another one. Other items'
original capture timestamps/helper hashes remain unchanged, with exact prior
helper source archived by their `sourceSnapshots`; their product/core hashes
still match. No other images were relabelled as recaptured.
