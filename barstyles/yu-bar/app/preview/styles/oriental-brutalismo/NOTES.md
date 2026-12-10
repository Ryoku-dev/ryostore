# Oriental Brutalismo: value sources

Source dir: `../art-concept/oriental-brutalismo/`. `tokens.json` = `tokens/tokens.json`.
`MASTER` = `ORIENTAL BRUTALISMO.md`.

| Property | Value | Source |
| --- | --- | --- |
| `id` | `oriental-brutalismo` | `tokens.json` key `slug` |
| `name` | `Oriental Brutalismo` | `tokens.json` key `name` |
| `radius` | 4 | `tokens.json` key `radius.card` (4) |
| `radiusSmall` | 4 | `tokens.json` keys `radius.control`, `radius.chip` (both 4). `radius.pill` (999) is toggle track only; `radius.inner` (0) unused |
| `borderWidth` | 1 | `MANUAL.md` sec. 01/03 "1px hairline borders"; MASTER `--border: 1px solid ...` |
| `shadowLevel` | 2 | Task T1.1 brief (hard offset shadow). Not in tokens. See conflict below |
| `padding` | 28 | `tokens.json` key `space.pad` |
| `gap` | 16 | `tokens.json` key `space.gap` (`space.gapLg` 24 is the default Bento gap, unused) |
| `iconScale` | 1.0 | No source token. Neutral: icons stay at shared size |
| `fontFamily` | `Space Grotesk` | `tokens.json` key `font.body`. Alternatives: `font.display` Archivo Black, `font.mono` JetBrains Mono |
| `fontWeight` | 500 | MASTER sec. 4 Typography, Body/UI weights 400, 500 |
| `letterSpacing` | 1.3 | MASTER sec. 4, Mono "letter-spacing: 0.1em" at the 13px mono label size (13 x 0.1) |
| `uppercaseLabels` | true | MASTER sec. 4 (mono uppercase on labels); `MANUAL.md` voice "uppercase titles" |
| `motionScale` | 0.5 | `tokens.json` keys `motion.quick` 120 / `motion.medium` 240 / `motion.slow` 360; MASTER sec. 13 hover 120-140ms. No fixed base for `Tokens.dur`, so 0.5 = minimal, assumed. Easing `motion.easing` is not part of the contract |
| `accentRole` | `primary` | `tokens.json` key `color.primary` (role: hanko, active status). Concept hex not used; scheme role `Theme.primary` |
| `surfaceRole` | `surface` | `tokens.json` keys `color.surface1` / `color.canvas` (graphite panels). Scheme role `Theme.surface` |
| `shape` | `rect` | MASTER: square, 4px radius; no chamfer or ink edge |
| `chamferSize` | 0 | Not applicable |
| `chamferCorners` | `all` | Neutral; ignored for `rect` |
| `edgeRoughness` | 0 | Not applicable: dry, exact edges |
| `motionKind` | `cut` | MASTER sec. 13 "Signature: dry and hard. Mask wipes, no slow fade"; card entrance is a clip-path inset wipe from the left plus 24px slide; numbers and bars move in steps; bounce, elastic, blur forbidden |
| `glow` | 0 | MASTER: "No diffuse shadow, no glow" (sec. 6 hover note); `primaryGlow` is a rare halo only |
| `indicator` | `bar` | Task T1.1 brief (editorial, dry). MASTER sec. 5 uses hard bars/rules; no token |

## Notes

- Conflict: source says "drop shadows" are avoided (MASTER sec. 3: "never a shadow", `MANUAL.md` Avoid list). The task contract asks for `shadowLevel` 2 (hard offset), so the task wins. Use no blur, no glow, offset only; set to 0 if the owner prefers the source.
- `padding` 28 and `gap` 16 are the literal `tokens.json` values. They are card-sized; a dock may want the 4-scale from MASTER sec. 3 (`--sp-3` 12, `--sp-2` 8). Ask the owner.
- Role strings (`primary`, `surface`) match names used in the shipped shell (`Theme.primary`, `Theme.surface`). Verify against `Tokens` in T1.4.
- No hex values appear in `Style.qml`.

## Stage 3 decoration
`decor` "hanko halftone marks": Hanko per master 7.9 (2x2 of 間/禅, -3 degrees, primary border, soft fill; scaled to 28px, low alpha), halftone dots ("dot matrix grid", MANUAL ornaments) top right, `+` crosses in the corners. `secondaryRole` `secondary`, `decorGlyphs` "間禅". The seal sits behind the text at bottom right and can pass under the last line or a button corner; alpha tuned by eye.

## Owner change (2026-11-27): no card border

`borderWidth` is 0, overriding the earlier value.
