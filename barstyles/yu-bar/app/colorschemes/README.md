# Colour schemes

One Ryoku colour scheme per art concept. Each file holds a complete `dark` and
`light` block (all sixteen roles plus `terminal`).

| id | Folder | Primary | Native mode |
| --- | --- | --- | --- |
| `yu-oriental-brutalismo` | `Yu Oriental Brutalismo/` | red `#A31C1B` | dark |
| `yu-galdr` | `Yu Galdr/` | ice `#8FF3FF` | dark |
| `yu-shizuka` | `Yu Shizuka/` | shu `#A8473A` | light |

The numbers come from `<concept>/tokens/tokens.json` and the master reference in
the sibling `art-concept` repo. Hex values are expected here: a scheme file is
palette data. The rule against hardcoded colours applies to the QML parts.

The format is described in `colorschemes/AUTHORING.md` of the `ryostore`
checkout.

## Install locally

```sh
dev/scheme-local.sh all            # or one id
dev/scheme-local.sh all remove     # uninstall
```

The script copies the folders into the `ryostore` checkout (`../ryostore`, or
`RYOSTORE_CHECKOUT`), writes their registry rows, points
`~/.config/ryoku/ryostore-base` at the checkout and runs
`ryostore install colorschemes <id>`. It publishes nothing and applies no theme.
Remove `~/.config/ryoku/ryostore-base` when you are done testing, so the store
tracks the real catalogue again.

## Apply and go back

GUI first: pick the scheme in the `Super+W` colour-scheme belt or in the Hub
colour-scheme picker. From a terminal:

```sh
ryoku-shell theme yu-galdr                              # apply
ryoku-shell theme Wallpaper                             # follow the wallpaper again
jq -r '.theme.theme // "Wallpaper"' ~/.config/ryoku/shell.json   # active scheme
```

## Where a concept and a scheme disagree

A concept allows one primary colour. A scheme needs four accents and sixteen ANSI
colours, so the extra ones are muted and derived.

- **All three.** The light or dark block that the concept does not define is
  derived. Terminal colours are tuned to reach 4.5:1 on their background (bright
  black on dark: 3:1; ANSI black on dark is left dim).
- **Oriental Brutalismo.** `#A31C1B` reaches only 2.3:1 on the `#171717` canvas.
  It is kept exact as the primary (fills, seal, cursor). Text-size reds use the
  lighter error and terminal red. The light block is derived: the concept is dark.
- **Galdr.** The ice primary is never used on bone paper, so the light block uses
  ink as the primary with ice text on it. The violet spectrum is not used. The
  "never red" rule gives an amber error role; ANSI red stays a muted ember so
  that diffs and errors remain readable.
- **Shizuka.** The dark block follows the concept's fallback (`#1C1B19` canvas,
  `#E4DFD0` text, lighter primary). The primary is `#C8695B`, light enough for
  4.5:1 with ink on it. In the light block the primary reaches 4.35:1 on the
  paper, which the concept limits to large text.

## Shizuka is always paper

Owner change (2026-11-27): the `dark` block of Yu Shizuka is a copy of the
`light` block, so the washed paper white stays in both modes.
