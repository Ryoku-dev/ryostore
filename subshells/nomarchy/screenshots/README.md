# Nomarchy native previews

These real captures show the modular 1.1.0 candidate on 2026-11-29. Installed stock Quickshell 0.3.2 rendered its actual components on a private 1920×1080 Hyprland 0.57.2 output. Images are whole-output or direct `grim` regions. No UI pixels were generated, composited or retouched. `preview.webp` losslessly encodes the composed scene with its launcher open; decoded pixels are checked against that PNG.

| Gallery | Actual scene |
|---|---|
| `subshell/` | Independent full extras, bar and launcher composed: desktop, open menu and real bar settings. |
| `bar/` | Only the bar: the whole header, actual audio panel and calendar panel, captured as direct regions. |
| `launcher/` | Only the menu: root actions, Apps submenu and native keyboard search for `fire`. |
| `extras/` | Full-only entry: a real notification on the private bus and the OSD's normal summon interface. No bar or application menu is loaded. |

All scenes load the same original forest backdrop as the real desktop background. This is the catalogue's [Python capture fixture](../../python/tests/capture-wallpaper.png), originally generated as wallpaper artwork with imagegen. Its [wallpaper ledger](../../python/screenshots/README.md#wallpaper-provenance) preserves the prompt. Only the backdrop is generated; the visible shell and menu are actual native UI.

`capture.json` records original/exported image hashes, dimensions, native capture groups/layers/teardown and SHA-256 for this item's QML/helpers and authoritative core files. The core set includes `Theme.qml`, `Ui/Singletons/StylePalette.qml`, `Tokens.qml`, `StyleRect.qml`, `CutRect.qml` and `Lithic.qml`. Export requires all captured item source snapshots to match. The shared helper stages current source Ui/Lithic and canonical fonts before installed compiled modules.

Each native image retains its actual capture timestamp. The base export
timestamp and its capture-time helper hashes remain unchanged; replacement
closeups retain the prior image records under `framingUpdates`.
`postCaptureChanges` separately records the shared nested-socket alias and the
removal of this item's redundant helper workaround, plus tighter direct native
capture regions; archived original helpers
are named under `sourceSnapshots`. Production QML/helpers are unchanged since
these captures. Later packed checks use the current shared harness.

The audio, calendar and three independent menu closeups were recaptured with
regions sized to their actual contents. `framingUpdates` records that separate
native run, its true export timestamp, regions, source hashes and replaced image
records. The full scenes and `preview.webp` retain their original pixels and
timestamps; each replaced closeup records its own new native capture time.

Commands are in [tests/README.md](../tests/README.md). The fixture reuses shared Desktop/Imi native harnesses with private homes/sockets, a D-Bus session without activation and production-equivalent local file reads. It leaves the running desktop and its configuration untouched.

The hardware/system buses and host audio sockets are isolated. Empty device panels are expected; outputs/workspaces use an explicit snapshot. The stock package emits its existing Qt 6.12.0/6.12.1 build/runtime warning. These captures do not certify hardware actions, multiple real displays, resource usage or a complete daemon session. Downloads stay paused until fresh resource measurements and owner testing.
