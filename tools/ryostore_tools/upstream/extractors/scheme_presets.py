"""Upstream colour themes to Ryoku `preset` data that apply them desktop-wide.

Picking a colour theme upstream recolours the whole desktop (shell, GTK and Qt
apps, terminals) and sets light or dark from the theme. `schemes` names the
colour scheme extractor that reads the same `from`/`local` source; every palette
it derives becomes one preset whose `system` block wears that colour scheme in
the palette's mode, named by the scheme's upstream name so a `rename` of either
entry keeps the link. The theme carries no shell setting of its own, so the
preset's settings are empty; derive gives it the entry's `components`.

A scheme with both a dark and a light palette gives two presets: the dark one
under the scheme's stem and the light one with `-light` appended.

`windows` (optional) is the `system.windows` block every derived preset carries,
for an upstream whose theme also recolours the window borders the same way for
every theme (the accent on the focused window, for example), in palette roles.
`schemeOptions` (optional) holds the colour scheme extractor's own entry keys.
"""
from __future__ import annotations

from ...datakinds import system_problems
from .model import DeriveError, Extraction, Preset, text

OUTPUT = "preset"
ENTRY_KEYS = {"schemes", "windows", "schemeOptions"}


def extract(source, entry: dict) -> Extraction:
    from . import EXTRACTORS

    name = text(entry.get("schemes"), "derive.schemes")
    module = EXTRACTORS.get(name)
    if module is None or module.OUTPUT != "colorscheme":
        raise DeriveError(f"derive.schemes: {name!r} is not a colour scheme extractor")
    inner = {key: entry[key] for key in ("extractor", "from", "local") if key in entry}
    options = entry.get("schemeOptions", {})
    if not isinstance(options, dict) or set(options) - set(module.ENTRY_KEYS):
        raise DeriveError(f"derive.schemeOptions: expected an object of {name} entry keys ({', '.join(sorted(module.ENTRY_KEYS)) or 'none'})")
    inner.update(options)
    inner["extractor"] = name
    windows = entry.get("windows")
    if windows is not None:
        problems = system_problems({"windows": windows})
        if problems:
            raise DeriveError(f"derive.windows: {problems[0]}")
    found = module.extract(source, inner)
    modes: dict[str, set[str]] = {}
    for palette in found.palettes or []:
        modes.setdefault(palette.stem, set()).add(palette.mode)
    result = Extraction(presets=[], warnings=list(found.warnings))
    for palette in found.palettes or []:
        both = len(modes[palette.stem]) > 1
        stem = f"{palette.stem}-light" if both and palette.mode == "light" else palette.stem
        label = f"{palette.name} Light" if both and palette.mode == "light" else palette.name
        description = f"The {palette.name} theme in {palette.mode} mode: its colours across the desktop."
        system = {"mode": palette.mode, "colorscheme": palette.name}
        if windows is not None:
            system["windows"] = dict(windows)
        result.presets.append(Preset(stem, label, {}, description, system=system))
    return result
