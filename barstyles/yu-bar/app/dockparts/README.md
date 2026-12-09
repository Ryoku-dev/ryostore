# Yu Dock

One dock, three looks. The plank sits on a screen edge, wears the active
yu-panda style and changes with it, without a reload. It is flush with the edge by
default and can float off it.

## Install

RyoStore -> Docks -> **Yu Dock**, then right-click the desktop, Edit desktop ->
Dock -> Dock design & settings, and pick it.

From the repository, while developing: `dev/dock-local.sh yu-dock`
(a ryostore checkout next to the repo, or `RYOSTORE_CHECKOUT`). `Dock.qml`
imports `styles/`, which the script copies into the packaged dock: edit the
repo's `styles/` only, then repack.

## Style and options: Yu Settings

The style and this item's options are chosen in **Yu Settings**. It comes with
**Yu Bar**: install that item and its menu button opens the app. Without the bar,
get the app once from the project's repository:

```sh
git clone https://github.com/satodu/yu-panda ~/.local/share/yu-panda && ~/.local/share/yu-panda/app/install-app.sh
```

It adds **Yu Settings** to the app menu. Keep the folder: the app runs from it.
Without the app the item uses the Oriental Brutalismo style and its default
options.

## Choosing the style

The dock reads `~/.config/yu-panda/style.json`, `{"style":"<id>"}`, where the id
is `oriental-brutalismo`, `galdr` or `shizuka`. The Yu Settings app writes that
file. A missing file or an unknown id means `oriental-brutalismo`.

Colours always come from your colour scheme, through the role names in the style.

## Options per style

Open **Yu Settings** from the app menu, page **Dock**. Every style keeps its own
options. The app writes `~/.config/yu-panda/dock.json`, and the dock follows the
file and the chosen style live:

```json
{
    "floating": true,
    "styles": {
        "galdr": { "floating": false, "media": true }
    }
}
```

For each key (`floating`, `media`, `decor`, `launcherButton`), the value under `styles.<id>` wins.
The top-level key is the fallback for every style (a file written before options
were per style keeps working), then the default. Unknown keys are preserved.
**Restore default** removes the chosen style's own values, so the fallback
applies again.

## Floating

Turn on **Floating dock** in Yu Settings. It sets `"floating"` for the chosen
style. A missing folder or file, bad JSON or any value other than `true` mean
flush.

When floating:

- The plank stands a small gap off the edge (8 px at icon size 44, never under 4).
- Oriental Brutalismo and Shizuka round all four corners with the same radius.
- Galdr keeps its shape: cuts at the top right and bottom left, the other two
  corners square.
- The reserved space (when not hiding) and the menu clearance include the gap.
- With auto-hide on, the strip at the screen edge covers the gap, so the pointer
  can move from the edge to the plank. That strip takes clicks. With auto-hide
  off the gap is click-through.

## Launcher button

Turn on **Launcher button** in Yu Settings. It sets `"launcherButton": true` for
the chosen style. The default is off, and anything other than `true` means off.

The button is the first slot of the plank, before the apps and a little apart
from them: left on the top and bottom edges, at the top on the side edges. A click
opens the launcher you picked in Ryoku Settings, on that monitor; a second click
closes it. It flips the same flag as the shell's launcher shortcut
(`ShellState`), so no command runs.

| Oriental Brutalismo | Galdr | Shizuka |
| --- | --- | --- |
| square seal with the style's kanji, fuller on hover | rune on a solid cut plate, brackets and a light bar on hover | one brush kanji, a pale wash on hover |

It never magnifies and does not magnify the app beside it. Its name tag reads
**Applications**. It follows auto-hide, floating, full screen and the Stage
Editor (where it does nothing). The plank counts its slot, so with many apps the
icons shrink to fit.

## Language

The button's name tag and the music card's **LIVE** follow the language set in
Ryoku (`lib/strings.js`). App names come from the apps.

## Now playing

Turn on **Show music** in Yu Settings. It sets `"media": true` for the chosen
style in the same file; the other keys are kept. The default is off, and
anything other than `true` means off.

While something plays, a **music pill** stands beside the dock: its own surface,
the same thickness as the plank, in the same style, with a clear gap between
them (14 px at icon size 44, never under 8). It sits to the right of the dock on
the top and bottom edges and below it on the side edges. It carries the cover,
title, artist, previous, play/pause and next. On a side edge the title and artist
run down the pill and the buttons are stacked. With nothing playing the pill is
gone. The plank keeps its own length.

- The pill follows the dock: flush or floating, auto-hide and reveal, full
  screen, and the Stage Editor. Only the plank and the pill take clicks; the gap
  between them is click-through. With auto-hide on, each has its own strip at
  the screen edge.
- While music is on, the dock waits about a third of a second before hiding, so
  the pointer can cross the gap.
- The pill never magnifies.

### Sound source

With two or more players, a click on the player name in the card (`⇄`) goes to
the next one (`Auto` follows the shell). The bar and the launcher follow the same
choice, kept in `~/.local/state/yu-panda/media-source.json`.

### Fitting the edge

The plank stays centred and the pill sits after it. When the edge is too short:

1. The title area narrows (168 down to 96 px at icon size 44; 128 down to 96 on
   a side edge) and long titles end in an ellipsis.
2. The plank then moves towards the start of the edge (left, or up), only as far
   as the pill needs. It glides back when the music stops.
3. Only when plank and pill cannot fit together do the icons shrink.

On a side edge step 2 is common: a 1080 px high screen has little room under a
centred dock.

### The music card

Rest the pointer on the pill and the dock's own card opens beside it (not
Ryoku's music card). It shows a large cover, title (up to two lines), artist,
album, the player's name, progress with elapsed and total time, previous,
play/pause and next. Click or drag the progress to seek, when the player allows
it. A live radio stream shows **LIVE** instead of progress; an unknown length
shows `--:--`.

The card opens after a short moment, stays while the pointer is on the pill, the
card or the strip between them, and closes about 0.3 s after the pointer leaves.
It keeps a hidden dock revealed while open. It is held on screen on all four
edges and shrinks on a screen too low for it. It does not open in the Stage
Editor.

| | Oriental Brutalismo | Galdr | Shizuka |
| --- | --- | --- | --- |
| Pill | straight, a few equal dots, hanko | cut crystal, brackets, runes, short ruler | radius 20, ink washes, spatter, faint kanji |
| Pill comes and goes | straight wipe | 45-degree facet reveal, light bar on entry | slow fade and rise |
| Card cover | square | cut corners with brackets | ink blot over a paler blot |
| Card marks | katakana, dots, hanko | rune column, tick ruler, accent filet | ink drop, washes, spatter, faint kanji |
| Card progress | equal dots, straight playhead | tick marks, cut gem | brush stroke with a drop head |
| Card opens | dry straight wipe from the pill | facet reveal, one light bar | slow settle out of the pill |
| Title | capitals, left | own case, centred | light, centred |

- A button the player cannot use is dimmed and inert.
- With no artist or album the line is left out. With no cover a single character
  stands in.
- Only local cover files are shown, which is what `Music.coverFor` returns.
- The dock uses the shell's `Media` and `Music` services only. It asks `Music`
  for the playback clock while the card is open, and for Galdr's pill ticks.
- Reduced motion and Ryoku's game mode remove every animation; the open and
  close delays remain.

## The three looks

| | Oriental Brutalismo | Galdr | Shizuka |
| --- | --- | --- | --- |
| Plank | straight, small radius, no shadow | crystal cut at 45 degrees, top right and bottom left | straight, soft radius |
| Decoration | dot matrix at the start, hanko at the end | targeting brackets, tick ruler, rune tag | ink washes, spatter, faint kanji |
| Active app | straight bar on the screen edge | bar with slanted ends | ink drop spreading behind the icon |
| Open-app marks | one katakana per window | one rune per window | a single ink drop |
| Hover | flat block rising from the edge | chamfered facet and a light bar | pale wash |
| Entrance | straight wipe | 45-degree facet reveal, then a light bar | slow fade and rise |
| Name tag | accent slab, bold name, straight wipe | rune, bracket, accent filet, facet reveal | ink drop, pale wash, a brush line that draws itself, slow drift |

No style draws a border around the plank, pill, card, icons or tag, and none of
them casts a shadow. The only rim is the one printed on the hanko seal.

## What it does

- Pinned apps first, then running ones.
- Katakana or runes: one per open window, up to four; a "+" fourth means more.
  Shizuka shows one identical accent ink drop under every open app.
- Name tag on hover.
- Click opens or focuses, middle click opens a new window, right click opens the
  Ryoku dock menu.
- Follows the shared settings: edge, icon size, auto-hide, magnification.
- Hidden, it leaves a 3 px sliver on the edge. For a full-screen window it leaves
  nothing and takes no input.
- With many apps the icons shrink so the plank fits the edge.
- Reduced motion removes every animation.

## What it runs and touches

`mkdir` for its settings folder, nothing else. It reads `~/.config/yu-panda/`
(`style.json`, `dock.json`) and Ryoku's flags file (game mode), and writes
`~/.local/state/yu-panda/media-source.json` when you choose a sound source. No
network requests of its own.

## Sizes

The style numbers are sized for notification cards. At an icon size of 44 the
dock scales them as follows, then scales everything with the icon size.

| Dock measure | Rule | OB | Galdr | Shizuka |
| --- | --- | --- | --- | --- |
| Plank padding | `padding` x 0.25 | 7 | 7 | 8 |
| Gap per icon | `gap` x 0.75 (ink: x 0.375), rounded | 12 | 12 | 8 |
| Corner radius | `radius` x 1 | 4 | 0 | 20 |
| Chamfer | `chamferSize` x 1 | 0 | 14 | 0 |
| Strip on the edge side | fixed | 11 | 11 | 11 |
| Thickness | padding + icon + strip | 62 | 62 | 63 |
| Floating gap | fixed, at least 4 | 8 | 8 | 8 |

The pill is as thick as the plank. The card is drawn at 288 x 448 and scaled with
the icon size, between 0.9 and 1.2, less on a low screen. Its corner radius is the
style's `radius`; Galdr cuts it 28 px.

Radius is capped at 45% of the thickness and the chamfer at 35%. `motionScale`
multiplies each base duration and every result is capped, so Shizuka's slow
settle stays under 1.2 s.

## Files

| File | Role |
| --- | --- |
| `Dock.qml` | host contract, window, input mask, hide and reveal, pill and card placement |
| `Look.qml` | sizes, colours, type and motion taken from the style |
| `Prefs.qml` | reads `dock.json` live, for the active style (`styles/prefs.js`) |
| `LauncherButton.qml` | the optional launcher button |
| `Plank.qml` | app row and entrance |
| `PlankSkin.qml` | the plank's body and decoration |
| `Tile.qml` | one app: icon, hover, indicator, open-app marks, clicks |
| `NameTag.qml` | the hover tag |
| `Track.qml` | the song as shown, from `Media` and `Music` |
| `NowPlaying.qml` | the music pill |
| `MusicCard.qml` | the card that opens over the pill |
| `Cover.qml`, `MediaButton.qml`, `SeekBar.qml` | sleeve, transport button, progress |
| `Slab.qml`, `Hanko.qml`, `Brackets.qml`, `LightBar.qml` | shared style pieces |
| `Entrance.qml` | how pill and card come and go |
| `lib/shapes.js` | polygon clipping and ink shapes |
| `lib/strings.js` | the dock's words per language |

Yu Settings draws its dock preview with `Look.qml`, `PlankSkin.qml`, `Slab.qml`
and `LauncherButton.qml` (through the `app/dockparts` link), so those must not
import `styles/` or the shell's services.

## Limitations

- A dot, nail or other `indicator` value draws the bar; only `ink` is different.
- The input mask is rectangular, so the cut and rounded corners also take clicks.
- A magnified icon grows past the plank; only the part on the plank takes clicks.
- No separator between pinned and running apps, and no drag to reorder.
- No shuffle or repeat control, and no lyrics, on the card.

## End decorations

`"decor": false` in `~/.config/yu-panda/dock.json` (per style, see above) hides
the decorations at the two ends of the plank (dot matrix, hanko, kanji, rune tag, ruler, brackets) and
shortens those ends. The ink washes and spatter stay. Default is `true`; the
Yu Settings app has the switch **Side decorations**. The music pill is not affected:
it keeps its lead decoration and ends plainly (Galdr keeps its ruler).

## Maintenance

Maintained by Panda (GitHub: [satodu](https://github.com/satodu)). Report
problems at <https://github.com/satodu/yu-panda/issues>. Updates follow Ryoku's
releases; if this item can no longer be maintained, that will be said here so it
can be retired instead of breaking desktops.

## Licence

GPL-3.0-or-later; see `LICENSE`.
