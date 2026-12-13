# Shima

Based on iNiR by snowarch and iNiR contributors (https://github.com/snowarch/iNiR), with the iRiS family from inir-hub (https://github.com/snowarch/inir-hub).

Shima adapts [iNiR](https://github.com/snowarch/iNiR) by snowarch and its contributors to Ryoku. The integrated desktop uses the iRiS island panel family. The public item ID remains `iris`; dock `shima`, launcher `spotlight`, widget collection `inir`, QML imports and daemon-owned `inir.*` settings retain their compatibility names.

Version 2.36.0 is a modular subshell. Choosing the complete desktop sets `subshell = "iris"` and applies the `iris-default` preset, which selects its dock, Spotlight, OSD, session screen, shortcuts sheet and password prompt; Ryoku selects its bar. Choosing only its bar changes `barStyle`. Each contribution also runs with another bar, launcher or subshell. It was measured at this version in the Hyperion lab on 2026-12-01 and downloads are open to Hyperion testers.

## Components and folders

| Path | Responsibility |
|---|---|
| `qml/Scene.qml` | Full-choice extras: policy authentication, cheatsheet, overlay tools, window-close confirmation and region-selector routing. |
| `qml/components/bar/iris/Main.qml` | Independent island bar, frame reservations, side panels, settings, notifications and OSD. |
| `qml/components/dock/shima/Main.qml` | Independent Shima dock and app menu. It paints its own canonical surface without the bar; with the Shima bar it joins that bar's field. |
| `qml/components/launcher/spotlight/Main.qml` | Independent Spotlight surface with `show`, `hide`, `toggle`, `stateDump` and clipboard IPC. |
| `qml/components/desktopWidgets/inir/Widget.qml` | Adapter for the 22 actual widgets in `qml/components/desktopWidgets/inir/roster.json`; options live alongside it. |
| `qml/inir/RyokuRuntime.qml` | Reference-counted shared panels. Bar and full entries compose one notification/OSD renderer; parts chosen on their own boot its state without the panel set, and it hosts the standalone OSD. |
| `qml/components/<kind>/<id>/` | Per-kind wrappers that host one iRiS part unchanged: `osd/iris-onscreendisplay` (`IrisOSD`), `powerMenu/iris-session` (`IrisSessionScreen`), `cheatsheet/iris-cheatsheet` (`Cheatsheet`) and `polkit/iris-polkit` (`IrisPolkit`). Each stands down while the bar's or the complete subshell's panel set already holds that part. |
| `qml/inir/` | Vendored iNiR modules, assets, services and scripts, retaining the `inir.*` import URI. |
| `bin/migrate-settings` | Atomic, no-overwrite legacy private-file copies. |
| `data/runtime/`, `bin/runtime-*` | Pinned, opt-in legacy upstream runtime and its verified installation/start hooks. |
| `tests/`, `screenshots/` | Contract, migration, native and packed checks; actual native media and provenance. |

The full entry does not instantiate its bar, dock, Spotlight or desktop widgets. Ryoku composes the preset and hosts independently selected components. The bar and dock request the selected launcher through `ShellState`; they never create an embedded Spotlight. The full-only policy surfaces remain active when another bar replaces Shima's bar.

The iRiS notification banners, sidebars, control centre and wallpaper picker are not offered on their own yet. The banners are one column window without a separate card, the sidebars are their own edge windows, and the control centre and wallpaper picker grow out of the bar's island field; Ryoku's per-kind hosts expect a card or panel content instead. iNiR's lock screen is not ported.

iNiR's theme presets become colour schemes. `qml/inir/modules/common/ThemePresets.qml` is carried unchanged (imports renamed) as their source for the `inir-theme-presets` extractor; no `qmldir` lists it, so Shima never loads it and never writes a palette. The wallpaper and custom presets are not fixed palettes and give no scheme.

Ordinary surfaces use the shared `shell.barkit.StyleRect`, including canonical content clipping. Colours and logical corner tokens follow `shell.services.Theme` and source Ui tokens live across Lithic, Material, Adwaita and Fluent. The island's fused field, meters, avatars and other geometric/data primitives retain their geometry. Appearance opens Ryoku's global Style settings; Shima does not own a separate desktop palette. Choosing a look also applies its `iris-<look>` preset, and the Studio's Colour theme row applies the colour presets, both with `ryoku-shell shells apply iris <preset>`.

The vendored kit's legacy colour names and widget palette also read canonical
Theme roles. A generated legacy palette can supply terminal data swatches, but
cannot replace the UI palette or light/dark selection.

## Preferences and data

Private configuration now lives in `$XDG_CONFIG_HOME/ryoku/subshells/iris/`; private state lives in `$XDG_STATE_HOME/ryoku/subshells/iris/`. On first use, `bin/migrate-settings` copies missing files from `ryoku/inir/` in those roots, including missing files inside an existing directory. It never replaces a canonical file or deletes the original. The persistent reader waits until that copy finishes.

State also migrates from the old Qt application location,
`$XDG_STATE_HOME/quickshell/ryoku/inir/`. Both the migration and QML reader now
use the same XDG root, without the application-specific `quickshell` suffix.

Daemon-owned settings remain in `shell.json.inir` and the existing `shell.ownsSetting` paths. They identify the preference owner and are deliberately preserved. Settings writes use the daemon socket; an isolated entry can read its last durable settings while that socket is unavailable.

The AI usage module is in `qml/inir/defaults/widgets/ai-usage/`; its [README](qml/inir/defaults/widgets/ai-usage/README.md) explains its collectors. Weather uses Open-Meteo when coordinates are available, with the existing wttr.in fallback. Ryoku owns wallpaper selection, lock/login, global shortcuts and capture helpers.

## Verification and previews

See [tests/README.md](tests/README.md) for reproducible checks and [screenshots/README.md](screenshots/README.md) for the native capture ledger, source hashes and wallpaper credit. The galleries include independent bar panels, dock/menu/compact states, Spotlight searches, full scenes, extras and real widget scenes.

Native checks exercise stock Quickshell on private niri sessions and capture on private Hyprland outputs. They check real layer surfaces, keyboard input, selected-launcher routing, mixed components, replacement while open, unload and helper-process exit. The window-manager snapshot and isolated hardware buses limit these results: they do not certify physical displays, audio/network controls, authentication, resource use or a full daemon session.

## Optional upstream runtime

The pinned full upstream shell is retained as an explicit developer opt-in, separate from the modular integrated entries. `bin/runtime-wanted` succeeds only with `RYOKU_SHIMA_UPSTREAM=1` in its supported session. Normal catalogue selection uses the integrated entries described above.

`bin/runtime-install` verifies the revision, archive, patches and assembled payload recorded in `data/runtime/upstream.json`, then activates a generation below `$XDG_DATA_HOME/ryoku/shima/current`. It supports `verify`, `status`, and `install --archive PATH`. `bin/runtime-start` uses the daemon's managed readiness protocol. The daemon supplies `RYOKU_ITEM_DIR`; developer source/runtime/patch overrides remain optional. This modernization did not download, install or certify that optional runtime.

## Updating the vendored source

Read iNiR from a pinned commit, not from an upstream working tree. The catalogue source is `subshells/iris/qml/inir/`. Preserve `LICENSE`, `NOTICE`, import URIs, public contribution IDs, daemon keys and the independent entry boundaries. Keep source-relative assets, Ryoku service bridges, global settings handoffs and deferred loading when merging upstream changes. Check every affected `qmldir`; rebuild changed fragment shaders with Qt's `qsb`.

If the optional upstream source changes, update its file list, patches, digests, archive metadata and pinned-source tests together. Do not restore upstream setup, login/lock, compositor control, wallpaper selection or branding as Ryoku features.

## License and credit

The vendored iNiR work is GPL-3.0 with the additional terms in [NOTICE](NOTICE). [PROVENANCE.txt](PROVENANCE.txt) records the pinned revision. iNiR and iRiS are the upstream work and panel family; Shima is Ryoku's adaptation. The About page retains the upstream and Ryoku maintainer credits. Preview wallpaper credit is separate from the UI authorship and appears in the capture ledger.

## Protected upstream maintenance

The original source revision described above is historical. Current tracking is
recorded in [data/upstream/integration.json](data/upstream/integration.json).
The [shortcut audit and announcements](data/KEYBINDINGS.md) distinguish working
ports from unported legacy definitions. Daily update PRs preserve local adapters
and contributor history; see the [maintenance guide](../../docs/upstream-maintenance.md).
