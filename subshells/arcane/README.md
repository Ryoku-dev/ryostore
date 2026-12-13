# Arcane

An antique tarot-inspired desktop for Ryoku Hyperion, designed and maintained by
[aethctl](https://github.com/aethctl). Arcane combines an interactive tarot deck,
a configurable bar, an application launcher and optional desktop instruments.
Reliquary uses warm parchment; Nocturne uses dark vellum and restrained pigments.

![Arcane desktop preview](preview.webp)

## Installation

Requires a current Ryoku v2 Hyperion installation with the contributed component
and desktop widget APIs. Arcane is a standalone bar and component collection,
not an operating system or compositor.

The first release candidate is visible in RyoStore but downloads remain paused
until current resource measurements and independent machine review are complete.

Once downloads are enabled, select Arcane in RyoStore. Choose only the parts
you want, or install them together:

```sh
ryostore install subshells arcane --part bar --part launcher/arcane-grimoire --part wallpaperPicker/arcane-wallpapers --part notification/arcane-letters --part settings/arcane-settings --part desktopWidgets/arcane-widgets
ryoku-shell shells commit
ryoku-shell shells sync
```

Select Arcane as your bar in Ryoku settings, then select the optional designs
in their respective settings. Desktop widgets are enabled separately through
the native desktop editor. Installation does not enable widgets or replace
your notification sounds automatically.

## The deck

Click Arcane to open the deck. Scroll, use the arrow controls or press the
left and right arrow keys to browse. Click the centre card or press Enter to
open its controls. Escape returns or closes the deck.

| Card | Instrument |
| --- | --- |
| The Magician | Grimoire application launcher |
| The High Priestess | Notifications |
| The Hermit | Focus, keep awake and night light |
| Wheel of Fortune | System and power |
| Temperance | Volume and mute |
| The Star | Connectivity |
| The Moon | Media playback |
| The Sun | Date, time and weather |
| The Chariot | Workspaces |

The bar supports framed and pill styles, spread and fit arrangements, per-module
visibility, ordering and placement. In fit mode, alignment applies to the whole
group. The deck cog opens Arcane Settings, including theme and animation options.

## Optional components

- Grimoire: searchable desktop entries, pins and recent applications.
- Wallpapers: landscape preview and scrollable collection from Ryogami's
  configured wallpaper directory. Applies the selected image through Ryogami.
- Letters: tarot-inspired notification banners with native actions and dismissal.
- Instruments: Astrarium clock, Muse media player, Wheel system gauges,
  Deck Quick Access, Weather Almanac, nine decorative tarot faces and the
  Celestial Visualiser. The rail can be placed at a monitor edge in the native
  editor. Right-click the visualiser in edit mode to select one of nine faces.

The visualiser renders only the selected tarot artwork and mirrored spectrum
on a transparent background. It follows the default playback sink monitor and
shares AudioBars when that service targets the same sink. A scoped CavaFeed
otherwise supplies the spectrum. Audio analysis respects performance policy.

## Settings, dependencies and recovery

Arcane uses Hyperion's Quickshell, Qt Quick, native audio, media, weather,
workspace, notification and desktop widget services, plus Ryogami. It needs
no separate weather API key, notification server or external download at
runtime. Network-backed weather is handled by Ryoku's existing service.

Arcane stores its own preferences in
`~/.config/ryoku/subshells/arcane/settings.json`, and launcher history in
`~/.config/ryoku/arcane-grimoire.json`. Placement and per-monitor tarot selection
are stored by Ryoku's widget editor. XDG directory overrides are respected.

Notification chimes are opt-in through Arcane Settings. This copies two bundled
WAV files into the XDG data directory under `ryoku/arcane/sounds` and changes
only the normal and critical notification sound file paths through Ryoku's
settings API. Restore returns the recorded prior paths when the current value
still belongs to Arcane, leaving later user edits alone. Volume, enabled flags
and Do Not Disturb remain under Ryoku's control. Restore sounds before removing
Arcane, or select your preferred sounds in Ryoku settings afterwards.

To switch away, choose your previous bar and component designs, and disable
Arcane widgets through the editor. Remove Arcane through RyoStore after
switching. Personal settings are not deleted automatically.

## Development and review

From the catalogue root:

```sh
python3 tools/test.py subshells/arcane
python3 tools/build.py subshells/arcane
python3 tools/build.py --check
```

The implementation lives under `qml/components/`, shared palette and controls
under `qml/shared/`, and Hub settings descriptors under `data/settings/`.
`qml/LayoutCheck.qml` exercises the card control layouts at several sizes.

Development has been performed on NixOS with Niri and Hyperion. Unit and native
component checks are not a substitute for an independent review, clean installed
session, removal/restore testing and the store's resource measurement run.
Download activation remains gated on these checks.

See [PROVENANCE.txt](PROVENANCE.txt) for the original Rider–Waite–Smith artwork
and scan sources. The original tarot artwork is by Pamela Colman Smith.
The weather dial takes visual inspiration from diinki's Linux Antiquity;
Arcane's implementation is independent. Original code and assets are covered
by [LICENSE](LICENSE), with historical artwork attribution retained separately.

**Designer, Creator and Maintainer:** [aethctl](https://github.com/aethctl)
