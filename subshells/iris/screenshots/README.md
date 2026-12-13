# Shima native previews

These are real captures of the modular 2.34.0 candidate on 2026-11-29. The UI was rendered by installed stock Quickshell 0.3.2 on a private 1920×1080 Hyprland 0.57.2 output. `grim` captured the output or a direct region; no captured pixels were composited, retouched or generated. `preview.webp` is a lossless encoding of the full widget scene, with decoded pixels checked against the original PNG.

| Gallery | Actual scene |
|---|---|
| `subshell/` | Separate full extras, bar, dock and launcher composed; desktop, open Spotlight, Shima settings and real desktop widgets. |
| `bar/` | Only `qml/components/bar/iris/Main.qml`: island/frame, Today sidebar and expanded tools island, captured as direct regions. |
| `dock/` | Only the Shima dock: default, real Firefox app menu and compact size. The default size is 44; compact uses the actual size setting at 32. |
| `launcher/` | Only Spotlight: suggestions, actual keyboard search for `fire`, and the actual result of `2+3*4`. |
| `widgets/` | Actual roster entries: clock/calendar/world clocks/date; tasks/notes/timers/vitals; Japanese type/uptime/battery/profile. No sibling bar is loaded. |
| `extras/` | Full-only entry without the bar/dock/launcher: a real notification sent on the private bus and the cheatsheet. |

The same original forest image is loaded as the real desktop background in every scene. It is the catalogue's [Python capture fixture](../../python/tests/capture-wallpaper.png), originally generated as wallpaper artwork with the imagegen tool. The [Python wallpaper ledger](../../python/screenshots/README.md#wallpaper-provenance) records its prompt. Only that backdrop is generated artwork; all shell/widget pixels are actual native output.

`capture.json` records exported and original image hashes, image dimensions, capture groups, per-mode native layers and teardown results, and SHA-256 for the rendered item source and authoritative core files. It includes `Theme.qml`, `Ui/Singletons/StylePalette.qml`, `Tokens.qml`, `StyleRect.qml`, `CutRect.qml` and `Lithic.qml`. The helper stages current source Ui/Lithic plus canonical fonts before installed compiled QML modules. The item source snapshots must match at every captured mode before media is exported.

Image timestamps and helper hashes describe the actual capture runs. Later
helper-only changes, if any, are listed separately under `postCaptureChanges`.
Settings media is captured after the morph warm-frame clipping fix; native
first-open/reopen pixel checks cover all four live designs.

After capture, the native verification helper gained fixed niri output geometry
and a strict first-buffer pixel check after the actual morph's settled state
and rendered-frame acknowledgement, with failed PPM diagnostics. These changes
are listed under `postCaptureChanges`; the original capture helper is archived
under `sourceSnapshots`. Image timestamps, capture-time hashes and rendered
item source remain unchanged.

Reproduce from the catalogue root with the commands in [tests/README.md](../tests/README.md). The fixture uses private homes, sockets and a D-Bus session without activation, with `QML_XHR_ALLOW_FILE_READ=1` as in production. It reuses the shared Desktop and Imi native capture harnesses. Capture state is private; the running desktop/configuration is untouched.

The system and audio buses are isolated; empty hardware states are intentional. Time, weather, process/memory data and available applications come from the actual services visible to that private session. WM outputs/workspaces come from an explicit snapshot. The native stock package emits its existing Qt 6.12.0/6.12.1 build/runtime warning. These images and load checks do not certify resource use, device controls, multiple physical displays, authentication, a complete daemon session or the opt-in upstream runtime. Downloads remain paused for fresh measurements and owner testing.
