# Shizuka style: value sources

Sources, relative to `art-concept/shizuka/`: `tokens/tokens.json` (T),
`SHIZUKA.md` (S, by section), `MANUAL.md` (M).

| Property | Value | Source |
| --- | --- | --- |
| `id` | `shizuka` | T `slug` |
| `name` | `Shizuka` | T `name` |
| `radius` | 40 | T `radius.card` |
| `radiusSmall` | 24 | T `radius.control` |
| `borderWidth` | 1 | S 5 and 6 (1px hairline); M ("1px hairline") |
| `shadowLevel` | 0 | T `shadow.note` (no diffuse shadow); S 6 |
| `padding` | 32 | T `space.pad` |
| `gap` | 20 | T `space.gap` |
| `iconScale` | 1.0 | S 11 (24px icon, 1.25px stroke): no scaling |
| `fontFamily` | `Inter` | T `font.body` |
| `fontWeight` | 300 | S 4 (body weight 300) |
| `letterSpacing` | 3.0 | S 4 (labels: 3px tracking) |
| `uppercaseLabels` | true | S 4 (labels uppercase) |
| `motionScale` | 2.5 | S 13 and T `motion.medium` (520ms) |
| `accentRole` | `primary` | T `color.primary` (one faded red mark) |
| `surfaceRole` | `surface` | T `color.canvas` / `color.card` |
| `shape` | `ink` | S 1 "Discomfort: imperfection, ink that escapes control"; S 7.9 bloom has wisps at the edges (displacement). Brief: irregular brush-like edge. Radii 40/24 remain the base the edge deviates from |
| `chamferSize` | 0 | Not applicable |
| `chamferCorners` | `all` | Neutral; ignored for `ink` |
| `edgeRoughness` | 0.5 | No token. Assumed mid value: visibly hand-made, card stays readable. Retune on screen |
| `motionKind` | `settle` | S 13 and prompt s16: "blur to sharp + 14px, 520-1200ms, ease(.25,.1,.25,1); no shake, no hard wipe, no bounce". T `motion.medium` 520, `slow` 1200 |
| `glow` | 0 | T `shadow.note`: no diffuse shadow; ink, not light |
| `indicator` | `ink` | S 13 (ink drifts, grows); S 11 (ink bloom) |

## Judgement calls

- `shadowLevel` 0: the concept allows a tiny contact shadow
  (T `shadow.contact`), but the contract has only none, soft, hard. Chose none.
- `motionScale` 2.5: assumes `Tokens.dur(ms)` is about 200ms. Shizuka's
  medium is 520ms, so 520 / 200 is about 2.5. Retune if the base differs.
- `letterSpacing` 3.0 is the label value. Body text in S 4 has no tracking;
  callers should apply it to labels and tags only.
- `fontFamily`: body family. Display (`Inter Tight`) and mono (`IBM Plex Mono`)
  do not fit one property.
- `surfaceRole` `surface` is a role name already used in this repo. A lighter
  role for cards (paper over canvas) may suit better; verify against `Theme`.
- Irregular edge: now carried by `shape` `ink` and `edgeRoughness`; the part
  draws it (Shape path with noise-displaced edge). `radius` stays the base.
- The ink-spreading indicator grows from 0.25 to 1 over about 5s when loading
  (S 13); that duration is a part concern. `motionKind` `bloom` is defined in
  the contract but unused by any style yet.
- Colours are intentionally absent. Concept primary stays design intent only.

## Stage 3 decoration
`decor` "ink": secondary-colour ink wash, sumi spatter (accent and secondary), ghost glyphs 静 and 墨 (S 4 ghost kanji, ~10% alpha). `decorGlyphs` "静墨", `secondaryRole` `secondary`. `edgeRoughness` lowered 0.5 to 0.16 (retuned by eye); the card also caps the edge bite at 0.4 x padding so it never reaches the text. Countdown ink drop untouched.

## Owner change (2026-11-27): straight card

`shape` is `rect`, `edgeRoughness` 0 and `radius` 8: the brush edge read as
broken. This overrides the concept's radius 40 and the earlier values above.
The ink indicator, decorations and `settle` motion are unchanged.

## Owner change (2026-11-27): no card border

`borderWidth` is 0, overriding the earlier value.
`radius` is 20, overriding 8.
