# Strata

A Quickshell subshell for Ryoku. Docks on any screen edge (top, bottom, left, right) and stays out of the way until you open the tray, media pane, or settings.

![Strata preview](preview.webp)

## What's in here

- **Bar** (`StrataVerticalBar.qml`, `StrataHorizontalBar.qml`): Separate static-anchor `PanelWindow`s swapped by `Main.qml` depending on the active edge. Includes workspaces, clock, and battery. Optional auto-hide.
- **Tray & Media** (`StrataTrayCard.qml`, `StrataOverview.qml`, `StrataMedia.qml`): Lazily loaded so idle memory stays flat. Session timeline, quick controls, MPRIS player switching, and audio sliders.
- **Settings** (`StrataSettingsApp.qml`): Layout, edge selection, palettes, and custom logo options with `Ctrl+F` search.
- **Launcher** (`qml/components/launcher/strata-launcher/`): App launcher matching the bar styling.

## Layout

```text
item.toml
manifest.json
data/
  KEYBINDINGS.md
  keybindings.json
  presets/strata-default.json
qml/
  components/bar/strata/
    Main.qml
    StrataVerticalBar.qml
    StrataHorizontalBar.qml
    StrataTrayCard.qml
    StrataOverview.qml
    StrataMedia.qml
    StrataMediaPeek.qml
    StrataSettingsApp.qml
    StrataConfig.qml
    StrataStyle.qml
    ...
  components/launcher/strata-launcher/
  shared/
tests/
  preview.qml
aether i see you
