# Galdr style notes

Source files (in `../art-concept/galdr/`): `tokens/tokens.json` (T),
`GALDR.md` (G, by section), `MANUAL.md` (M).

| Property | Value | Source |
| --- | --- | --- |
| `id` | `galdr` | T `slug` |
| `name` | `Galdr` | T `name` |
| `radius` | 0 | G s1 and s5: "chamfered 45 degree corners, never rounded". T `geometry.chamfer` is 14, but a radius cannot draw a chamfer, so 0 keeps the corners square. A chamfer needs a Shape in the part. |
| `radiusSmall` | 0 | Same rule. G s5 gives chip and tag chamfer 8. |
| `borderWidth` | 1 | T `geometry.border` (G s2 `hairline` 1px divider, `hairlineStrong` panel border) |
| `shadowLevel` | 0 | G s6: "No hard shadow. Depth through light", no offset box-shadow |
| `padding` | 28 | T `space.pad` (G s5 panel padding 28) |
| `gap` | 16 | T `space.gap` |
| `iconScale` | 1.0 | No token. Neutral default. |
| `fontFamily` | `Inter` | T `font.body` (G s4 "UI" role). Display `Big Shoulders Display` (`font.display`) and `IBM Plex Mono` (`font.mono`) are alternatives for labels. |
| `fontWeight` | 500 | G s4 UI weight 400/500, upper value |
| `letterSpacing` | 2.0 | G s4: display and mono caps labels use `letter-spacing: 2px` |
| `uppercaseLabels` | true | G s4: display and mono labels are uppercase |
| `motionScale` | 1.0 | T `motion.quick` 140, `medium` 260, `slow` 420. Neutral multiplier on `Tokens.dur(ms)`; no token maps to a ratio. |
| `accentRole` | `primary` | T `color.primary` (ice `#8FF3FF`, role "focus, active, facet seal, leader lines"). Shell role `Theme.primary`. Concept hex is design intent only. |
| `surfaceRole` | `surface` | T `color.ink` / `ink2` (near-black surfaces). Shell role `Theme.surface`. |
| `shape` | `chamfer` | G s1 and s5: panels are chamfered, never rounded; G s7.1 draws it with clip-path |
| `chamferSize` | 14 | T `geometry.chamfer` (G s5: panel 14, chip and tag 8, button 16). Card is a panel: 14. Small parts: caller uses 8 |
| `chamferCorners` | `diagonal` | G s5: "Two corners cut at 45 degrees: top right and bottom left" (clip-path polygon in G s7.1) |
| `edgeRoughness` | 0 | Not applicable: edges are exact |
| `motionKind` | `cut` | docs/08: "Every reveal is diagonal (chamfer), never a pure fade"; precise, no bounce or glitch |
| `glow` | 0.35 | T `color.primaryGlow` = primary at 35%; G s6 "inner glow ... active item only", restrained. docs/08: no pulsing neon |
| `indicator` | `bar` | G s6 "Sweep": 2px primary bar; T `geometry.filet` 2 (filet-marked active panels) |

## Not expressible in the contract

- Drawing the chamfer: a radius cannot, so the part draws it (Shape or
  clip polygon) from `shape`, `chamferSize`, `chamferCorners`. The hairline
  needs a two-layer or Shape outline because clip-path clips the border
  (docs/03).
- `glow` is a strength only; the part draws the halo with the accent role at
  low alpha (inner glow on the active item, G s6).
- Easing `cubic-bezier(0.3,0,0,1)` (T `motion.easing`) and slide 10 (T `motion.slide`).
- `Tokens` role names are an assumption: `Theme.primary` and `Theme.surface`
  exist in the shipped shell (seen in `notifications/`). Confirm they resolve
  the same way through `Tokens`.

## Stage 3 decoration
`decor` "" (none), `secondaryRole` `secondary`, `decorGlyphs` "". Owner feedback: the 4px inner facet hairline made a second border around the text; removed. One chamfered outline plus the accent glow remain.

## Owner change (2026-11-27): line work

`decor` is `brackets ruler runes` and `decorGlyphs` is `ᚷᚨᛚᛞᚱ`, from
GALDR.md 6.1 "Panel edge details". Replaces the earlier empty values.

## Owner change (2026-11-27): no card border

`borderWidth` is 0, overriding the earlier value.
`glow` is 0, overriding 0.35: the halo read as a border.
`motionKind` is `facet` (owner change, 2026-11-27), overriding `cut`.
