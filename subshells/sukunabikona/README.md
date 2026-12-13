# Morph

Five distinct designs with a single adaptive Ryoku controller. Empty or floating-only workspaces reveal a desktop command surface; tiled windows contract it into a compact bar. Fullscreen windows hide both.

| Layout | Expanded | Compact |
| --- | --- | --- |
| Default | Original left command rail | Centred glass ribbon |
| Terminal | 96px terminal-inspired command deck | 44px bottom status bar |
| Material 3 | 148px expressive clock and tonal media composition | 48px expressive status capsules |
| Minimal | Minimal editorial clock and media panel | 76px vertical right strip |
| Lithic | Lithic instrument sheet | 42px three-module editorial bar |

## Controls

Open **Styles** on the original expanded rail, right-click its compact Ryoku mark, click Terminal’s Styles button (or right-click its clock or volume block), or use the Styles button on Material 3, Minimal and Lithic. Left-click the Ryoku mark in a compact layout to expand. Select a layout live without restarting Quickshell.

The picker saves the selected layout, manual expansion, reduced motion and optional media/telemetry settings in `$XDG_CONFIG_HOME/ryoku/sukunabikona.json` (default `~/.config/ryoku/sukunabikona.json`). Media visibility applies to all five layouts. Telemetry is available only in Default and Terminal. The original rail retains its outer dimensions and uses native-sized text. All four alternative layouts repack only their enabled modules. Window detection and manual expansion are per output; layout preferences are shared. Saved retired style indices (5 or 6) fall back to Default automatically.

The native bar still uses Ryoku's public Wm, Theme, Audio, AudioBars, Media, Network, Session, Sysinfo and StatsFeed services. No separate compositor or audio process is required. Launcher and quick settings use the selected Ryoku surfaces. Morph is listed under Subshells in Ryostore. Its preset selects the adaptive bar without replacing independent launcher or dock components. The internal package ID, configuration path, preset ID and layer namespaces remain unchanged for existing installations.

## Adaptive motion

Tiling and returning to the desktop trigger a finite exit, layout handoff and entrance. Default folds its glass rail and unfolds its compact ribbon (470ms); Terminal uses a rapid shutter compression (330ms); Material 3 uses an expressive spring-inspired reveal (530ms); Minimal retracts toward the right edge (510ms); Lithic compresses its hero sheet and reveals the three plates in sequence (400ms). Durations are nominal for a complete transition. The existing layout dimensions are preserved at rest.

The compositor surface changes at the handoff rather than being continuously resized. The transition state is interruptible; fullscreen and reduced motion settle immediately. Controls are temporarily disabled during the handoff. No new animation service or continuous animation loop is required. The isolated compositor regression helper is `tests/motion_checks.py`.

## Terminal

Terminal has a dedicated content-sized layer, independent of the shared tile layout. It uses heading-free monospace instrumentation, bracketed workspace selection, segmented system meters, vector media controls, minimal command keys, and live network/volume indicators. Its expanded deck shows six commands; the compact bar retains Apps and Cfg. Media and telemetry groups shrink the entire surface when disabled. Telemetry stays active in compact Terminal while enabled; it is released when hidden or fullscreen. Left-click the clock to toggle expansion. The Styles button opens the layout picker in both modes; right-clicking the clock also works. Selecting a style clears stale manual expansion state; tiling changes clear Terminal’s temporary pin in automatic mode.

For supported niri builds, apply a 4px corner radius and the background effect below to namespace `^sukunabikona-kairo$`. The surface is exactly the size of the deck.

## Material 3

Material 3 uses its own Material 3 Expressive-inspired component. Solid Material tonal surfaces use the shared live Matugen Scheme roles, with Theme roles as fallback when no wallpaper palette is available. A scalloped clock, tonal media card, morphing controls, a connected workspace button group with animated active width and occupancy markers, circular masked album artwork and interactive volume replace the generic telemetry and command deck. The Styles button is available in both modes. Disabling media shrinks the surface and reflows its remaining controls. Material 3 does not claim system telemetry resources or use compositor blur.

## Minimal

A dedicated matte editorial surface with serif clock typography, square expanded artwork, circular masked compact artwork, vector transport controls and a Styles button. No workspace, telemetry, spectrum or quick settings modules. The expanded panel measures 224 × 354px; tiling collapses it into a 76 × 196px vertical strip. Disabling media reduces the height in either mode. Click the clock to toggle expansion. Colours follow Ryoku's shared theme.

## Lithic

A dedicated instrument sheet based on Ryoku's `docs/lithic/design.md` and `motion.md` (reference checkout ce6714b0b). It imports the shared Lithic QML library for CutRect, Geologica / Martian Mono type and the Lithic fallback palette. Registration dots and crosses, registered artwork, a tick ruler, numbered workspace selection and a faint workspace folio replace the former generic boxed modules. Quiet, unoutlined custom plaques follow the documented cut and press/hover durations; the explicit Styles control is a bar-specific exception. Motion is finite and respects the local and Lithic reduced-motion settings. No blur, hardware telemetry or spectrum claims. The expanded hero sheet measures 920 × 236px on wide screens, with a 76px clock, 168px rolling workspace folio, a 148px registered artwork plate and a shared ruler over its lower utility strip. Narrow screens use a smaller composition. Disabling media reduces the sheet to 420 × 184px on wide screens. The compact layout uses three independent 42px miniature sheets: clock, date, folio and workspace index on the left, registered artwork and playback in the centre, volume and Styles on the right. Each sheet has two small registration marks and a fine tick ruler, with compact controls and an 8px top margin. The shared layer reserves space once and masks input outside the visible sheets. The media sheet shrinks when idle, hides when disabled, and is omitted when there is insufficient room between the side sheets. Both modes bind their local surface, ink, selection and accent roles directly to the live Matugen palette, including light palettes, with Lithic roles as fallback. This intentionally bypasses the signature tone ladder for the Lithic layout only; the Hub and other layouts are unaffected.

## Backdrop material

The compact ribbon has workspace, media and system groups, a 62% opaque tint, and collapses its media section when disabled. The compact layer matches the ribbon dimensions. For supported niri builds, use namespace `^sukunabikona-bar$` with a 16px corner radius and the same background effect.

The rail uses a 54% opaque tint over its backdrop, with opaque text. Its layer surface matches the panel dimensions exactly; the outer margins are compositor margins, not part of the blur surface. It is unmapped when compact. On niri builds supporting layer background effects, the user can enable actual compositor blur with a layer rule matching namespace `^sukunabikona-rail$` with `geometry-corner-radius 18` and a `background-effect { blur true; xray false; }` block. The package does not edit compositor settings automatically. Unsupported compositors retain translucency without blur.

## Install and compatibility

Install Morph from the Subshells tab in Ryostore and apply the installed preset. Existing installations retain their saved style indices and receive the rename as an ordinary update. No separate theme or compositor process is required.

Copyright (C) 2026 aethctl. GPL-3.0-only.

## Validation

The obsolete shared generic layout engine and its geometry tests have been removed. Native regression checks cover the five dedicated designs, module reflow, palette reload, selection persistence and migration from retired style indices. The native test wrapper exercises all five layouts with empty, floating, tiled and fullscreen WM frames. The new gallery is captured directly from a private 1920×1080 niri/Xvfb session using real Quickshell rendering with a neutral gradient wallpaper, Matugen palette and software Qt backend. Audio hardware and real multi-output compositor events were not exercised. Current resource consumption has not been benchmarked; the previous version's measurements do not describe this release.
