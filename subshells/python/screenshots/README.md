# Python 1.1.1 native images

All 13 images show current native UI with Lithic, Ryoku colours, standard
contrast, tint off and dark mode. Other appearances are verified by the live
96-state matrix. Captures use actual output/direct grim regions; there is no
compositing or retouching. Imi's WebP files and each preview.webp are lossless
format encodings of the native PNG output.

Python retains its existing generated forest fixture. Settings is fully framed at 1400x880; native keyboard input opens Bar > General. The Notes capture keeps the actual panel hovered while its asynchronous content loads. The independent bar shows its real populated calendar and clock; the disconnected weather service remains Unknown.

[capture.json](capture.json) records every final image path, original capture time,
native scene/output hashes, QML/JS source identity and the five shared platform
source hashes. Papirus-Dark supplies installed application icons. Private
hardware/system buses and audio are disconnected; off/unknown readings are
actual fixture states. These are rendering evidence, not resource measurements
or owner acceptance.

## Subshell

- [desktop](subshell/desktop.png)
- [quick actions](subshell/quick-actions.png)
- [launcher](subshell/launcher.png)
- [settings](subshell/settings.png)

## Bar

- [desktop](bar/desktop.png)
- [calendar](bar/calendar.png)
- [volume](bar/volume.png)

## Dock

- [desktop](dock/desktop.png)
- [app menu](dock/app-menu.png)
- [compact](dock/compact.png)

## Launcher

- [applications](launcher/applications.png)
- [search](launcher/search.png)
- [calculator](launcher/calculator.png)

## Wallpaper provenance

Generated with the built-in imagegen tool for these previews, then loaded as a
real desktop background before capture. The shell, menus and windows are actual
rendered UI; they are not generated or added to the image afterward. This test
asset does not change an installed desktop's wallpaper.

Final generation prompt:

> Use case: stylized-concept. Asset type: Linux desktop wallpaper, landscape 16:9,
> ideally 1920x1080 or larger. Create an original elegant dark atmospheric forest
> landscape for a desktop shell with charcoal pill-shaped panels, muted sage green
> and warm sand-gold typography. Layers of tall conifer silhouettes, distant
> mist-covered ridges and a calm shadowed foreground. Restrained painterly detail
> with fine natural texture; dark graphite, deep desaturated pine and sage, a very
> subtle warm sand glow through the fog. Quiet uninterrupted dark space across the
> top edge for a readable status bar; a balanced spacious composition that stays
> beautiful behind windows. Rich and cohesive, not a flat vector placeholder or
> gradient wallpaper. No text, letters, logos, watermarks, UI, windows, panels,
> dock, computer, animals or characters. Wallpaper artwork only.
