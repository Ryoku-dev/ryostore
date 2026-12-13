# Imi 2.1.1 native images

All 10 images show current native UI with Lithic, Ryoku colours, standard
contrast, tint off and dark mode. Other appearances are verified by the live
96-state matrix. Captures use actual output/direct grim regions; there is no
compositing or retouching. Imi's WebP files and each preview.webp are lossless
format encodings of the native PNG output.

Imi retains the Python forest fixture already used for its previews. Captures run on a native headless output; Settings is floated at 1400x900. The notification and dock menu are actual native interactions.

[capture.json](capture.json) records every final image path, original capture time,
native scene/output hashes, QML/JS source identity and the five shared platform
source hashes. Papirus-Dark supplies installed application icons. Private
hardware/system buses and audio are disconnected; off/unknown readings are
actual fixture states. These are rendering evidence, not resource measurements
or owner acceptance.

## Subshell

- [desktop](subshell/desktop.webp)
- [dashboard](subshell/dashboard.webp)
- [session](subshell/session.webp)
- [settings](subshell/settings.webp)

## Bar

- [vertical](bar/vertical.webp)
- [horizontal](bar/horizontal.webp)
- [notification](bar/notification.webp)

## Dock

- [desktop](dock/desktop.webp)
- [app menu](dock/app-menu.webp)
- [islands](dock/islands.webp)

Wallpaper provenance and the original generation prompt are retained in
[Python’s capture notes](../../python/screenshots/README.md#wallpaper-provenance).
