# Navbar Pets for Ryoku

An original pixel-art companion scene for the **Ryoku** bar and desktop. A tiny
pet sits in the bar; click it to open a full scene with your companions, treat
them, bounce a ball with them, change the sky, or just give them head pats.
Right-click the bar glyph for a quick pat without opening the panel.

This is a native Ryoku plugin: it uses the shell's `Theme` tokens, the shared
panel surface, `pluginApi.saveSetting` for persistence, and the same two-host
dispatch (`topbarGlyph` + `desktopWidget`) used by Coffee and LeetCode Summary.
It is inspired by the Omarchy Navbar Pets idea, but the artwork, QML, and
simulation here are written from scratch — no upstream sprites or code are used.

## Features

- **Eight original species** — cat, dog, panda, fox, rat, frog, bird and dragon,
  drawn as 16×16 pixel sprites with a two-frame walk cycle. Pick one species or
  run the whole menagerie with `MIXED`.
- **Five scenic skies** — Dawn, Meadow, Dusk, Night and Candy, each a QML-painted
  gradient with stars, layered ridges and a ground line. No image files.
- **Treats and chasing** — drop a treat and the matching pet runs toward it,
  eats it, and shows a happy face and crumbs.
- **Physics play** — a bouncing ball with gravity and damped bounce; pets hop
  when patted. `CALM` reduces motion and slows the simulation for quiet desks.
- **Live controls** — treat, ball on/off, pat all, cycle sky, play ball, change
  species, companions (1–4) and sprite pixel size, all from the panel.
- **Two hosts, one state** — the bar glyph and the desktop tile read the same
  service instance, so a treat given on the desktop is reflected in the bar.
- **Privacy by default** — no network hosts, no external commands, no file
  writes, no compositor socket access. Only settings are persisted, through
  the host API.

## Files

| file | role |
| --- | --- |
| `service/Main.qml` | headless simulation: pets, ball, treats, particles, settings |
| `content/Pets.js` | original sprite rect definitions and scenery palettes |
| `content/PetSprite.qml` | Canvas renderer for one 16×16 pet |
| `content/Scene.qml` | reusable scenic background + actors |
| `content/Widget.qml` | host dispatcher: glyph on the bar, card on the desktop |
| `content/Glyph.qml` | bar mark, mood dot, click/right-click actions |
| `content/Card.qml` | desktop tile with scene and four quick actions |
| `content/Panel.qml` | full scene panel and all controls |

## Settings

| key | type | default | description |
| --- | --- | --- | --- |
| `pet` | choice | `mixed` | species, or `mixed` for one of each |
| `theme` | choice | `dawn` | scenic sky palette |
| `companions` | int | `2` | number of pets, 1–4 |
| `pixelScale` | int | `2` | sprite pixel size, 1–4 |
| `ball` | toggle | `true` | bouncing ball on startup |
| `reducedMotion` | toggle | `false` | calm mode (slower, less motion) |

Settings can be changed in the panel or under **Ryoku Settings > Add-ons >
Navbar Pets**.

## Preview

Desktop tile:

![Navbar Pets desktop tile](assets/preview-widget.png)

Bar panel:

![Navbar Pets panel](assets/preview-panel.png)

## Build, check, install

```
ryoku plugin validate .
ryoku plugin add . --bar --yes
```

Then enable the desktop tile under **Ryoku Settings > Add-ons** if you want the
second host. Because this is a QML-only plugin, a shell reload is enough after
changes: `ryoku reload`.

## Author

Manish <159711477+mannish01@users.noreply.github.com>: community-made
(`official` is false). Art and code original; MIT licensed.
