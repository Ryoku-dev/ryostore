# styles

Style definitions and the selector service.

- `<id>/Style.qml`: one style per folder, shape numbers and role names only.
- Shape and motion character, beyond the numbers: `shape` (`rect`, `chamfer`,
  `ink`), `chamferSize`, `chamferCorners` (`all`, `diagonal`), `edgeRoughness`
  (0..1), `motionKind` (`cut`, `settle`, `bloom`) and `glow` (0..1), and decoration: `decor` (tokens `hanko`, `halftone`, `marks`, `ink`), `secondaryRole`, `decorGlyphs`. They
  describe how a part must be drawn and moved; the part does the drawing.
  Full table: `docs/TASKS.md`, "Style contract". Parts must not infer
  character from `radius` alone.
- `YuStyle.qml`: singleton. `YuStyle.current` is the active style object,
  `YuStyle.setStyle(id)` switches and saves, `YuStyle.colorFor(roleName)`
  turns a role name such as `accentRole` into a live scheme colour.
  `YuStyle.accent` and `YuStyle.surface` are the two resolved colours.
- `StyleLoader.qml`: holds the three style objects, resolves an id.
- `prefs.js`: per-style options of `launcher.json`, `dock.json` and `bar.json`,
  shared by the app, the launcher, the dock and the top bar. A style's own value
  (under `styles.<id>`) wins, the top-level key is the fallback, unknown keys are
  preserved. `dock()` and `bar()` check the values and give the defaults. Tests:
  `node --test dev/launcher-lib.test.mjs`.
- `i18n.js`: `tr(catalog, I18n.lang, "English text", [args])`. The English source
  string is the key; a missing language or string shows it, and `pt_PT` falls back
  to `pt_BR`. Each part keeps its own catalog. Test:
  `node --test dev/app-i18n.test.mjs`.
- `qmldir`: registers the singleton. Required; `pragma Singleton` alone is not enough.

Setting: `~/.config/yu-panda/style.json`, `{"style":"<id>"}`. Default and
fallback: `oriental-brutalismo`. Edits to the file apply live.

Use from a part in the overlay: `import "../styles"` (path relative to the
file), then `YuStyle.current.radius`, `YuStyle.accent`.

Role names are Material keys resolved by `Tokens.role()` from
`Ryoku.Ui.Singletons`, so they must be real scheme keys (`primary`, `surface`,
`onSurface`, ...), not `Tokens` property names (`sun`, `paper`).
