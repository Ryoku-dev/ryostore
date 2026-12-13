# Capture useful showcase images

Previews show the submitted code running natively on the current Hyperion
platform. Capture the actual surface; do not reconstruct UI, generate a mockup,
reuse another item's image or label an empty wallpaper as a component preview.

Every product PR must embed at least **four distinct real screenshots**, even
for an update or a paused/unlisted candidate. Cover the actual independent parts
and useful interactions; four copies or names for one image do not qualify.
Machine review and maintainer visual inspection remain mandatory.

## Compose the scene

Choose a redistributable wallpaper that suits the layout and palette. Record
its source, licence and SHA256. Use one consistent wallpaper/palette per set,
unless an image explicitly demonstrates a different supported style. Match the
sample application window to the reader's style, including its window corners;
a half-clipped or mismatched sample window distracts from the design.

Show the complete desktop at 1920×1080 for `preview.webp`. Add several full-shell
states: normal desktop, a real panel open, and the design's distinctive extras.
Include a close view of each independent component. Capture a bar with useful
popouts, a dock with apps and hover/menus where relevant, and an app launcher
with actual input and readable results. Ensure the whole component is visible,
then use direct native capture regions for detailed views. Avoid large empty
margins, tiny distant UI, clipped phones and hover tooltips covering key content.

## Capture privately

Use a private native compositor with isolated HOME, XDG directories, bus and
controls. The shared `tools/ryostore_tools/desktop.py` provides that foundation;
existing item `tests/capture_check.py` scripts add their real interactions and
fixtures. Run `--help` on the item's capture tool to see its exact modes and
wallpaper arguments. Keep capture assets under `tests/` when they are fixtures,
and shipped runtime assets under `data/`.

For example, a capture tool may call `Desktop.screenshot(path, region)` using a
native `grim -g 'x,y widthxheight'` region. This captures a detail directly rather
than stretching UI pixels. Wait until image assets, transitions, text and panels
have settled; inspect the native log for QML errors and binding loops. Do not
capture a loading frame and present it as the finished design.

Convert a native PNG to lossless WebP when useful. Do not alter the captured
surface, composite fake controls, recolour it or hide a broken element during
postprocessing. A region capture and an honest full scene serve different jobs.

## Store the images by their actual subject

```text
screenshots/
├── subshell/{desktop,controls,widgets}.webp
├── bar/{overview,calendar,media}.webp
├── dock/{apps,menu}.webp
└── launcher/{apps,search}.webp
```

Keep only folders that apply. Declare top-level `screenshots` for the full
subshell, `shell.barScreenshots` for the bar, and contribution `screenshots` for
each dock/launcher. The launcher's `preview` stays a visual QML entry; photographs
do not replace it. Full-only widgets can appear in the full-subshell gallery
with their scene identified in README; do not declare a nonexistent dock.

Hub and Store read these media groups from catalogue metadata without running
the package. Hub opens a fitted-image modal with keyboard navigation, fitted/100% views, panning and Escape;
Store's lightbox supports groups and zoom. Check the same groups before and
after installation so private path resolution does not break previews.

## Keep reproducible evidence

In a small text/JSON record under `tests/`, retain:

- source commit/version and source-file hashes;
- relevant platform QML hashes (`Theme`, `StylePalette`, `Tokens`, `StyleRect`, Lithic);
- wallpaper source/licence/hash, resolution, application style, palette source and mode;
- desktop design source (`theme.subshellDesign`: `system` or `original`), including any explicit scoped shape overrides;
- compositor/tool versions and the command/capture mode;
- native runtime/log locations and the image SHA256 values.

Fixtures such as a terminal, app catalogue and local sample media should be
clearly named as test fixtures. Do not expose private messages, tokens or host
paths in public screenshots. Capture evidence is specific to the final source;
regenerate it after a visible change. Do not copy an old checksum record or
measurement version onto a new image.

Visually inspect every final image at normal size and in the modal. A successful
PNG write does not prove the surface is visible. Reject wallpaper-only images,
blank component crops, mismatched styles, unreadable text, clipped surfaces and
unsettled transitions. Report unsupported native/hardware features separately
from the image evidence.
