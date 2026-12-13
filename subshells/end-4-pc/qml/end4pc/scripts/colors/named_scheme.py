#!/usr/bin/env python3
"""Ryoku stand-in for end-4-PC's scripts/colors/named_scheme.py.

Upstream rendered a named scheme through the matugen templates into every
app's colour files. In Ryoku the palette is Ryoku's, so --scheme writes the
scheme as Ryoku colour schemes instead, in Ryoku's scheme library
($XDG_DATA_HOME/ryoku/themes): end-4-pc-<id>-custom (dark) and
end-4-pc-<id>-custom-light, with the chosen primary and secondary accents, and
applies the one for --mode with `ryoku-shell theme` (Ryoku then colours the
desktop and its apps). The roles follow the item's shipped schemes (and the
store's ii-named-schemes extractor): the accents fill primary, secondary and
tertiary, on_accent is the ink on them and on error, and the surface variant is
surface_container_high. --validate, --import-file and --list keep upstream's
behaviour; user schemes live in the item's own config folder.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ITEM = "end-4-pc"
SCHEMES_DIR = Path(__file__).resolve().parents[4] / "data" / "end4pc" / "schemes"
CONFIG_HOME = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
DATA_HOME = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share")
USER_SCHEMES_DIR = CONFIG_HOME / "ryoku" / "subshells" / ITEM / "schemes"
THEMES_DIR = DATA_HOME / "ryoku" / "themes"

HEX = re.compile(r"^#[0-9a-fA-F]{6}$")
SURFACE_KEYS = [
    "surface_dim", "surface", "surface_bright", "surface_container_lowest", "surface_container_low",
    "surface_container", "surface_container_high", "surface_container_highest",
    "on_surface", "on_surface_variant", "outline", "outline_variant", "error", "on_accent",
]
ROLE_MAP = {
    "mOnPrimary": "on_accent", "mOnSecondary": "on_accent", "mOnTertiary": "on_accent",
    "mError": "error", "mOnError": "on_accent", "mSurface": "surface", "mOnSurface": "on_surface",
    "mSurfaceVariant": "surface_container_high", "mOnSurfaceVariant": "on_surface_variant", "mOutline": "outline",
}

parser = argparse.ArgumentParser(description="Apply a named color scheme through Ryoku's palette")
parser.add_argument("--scheme")
parser.add_argument("--list", action="store_true")
parser.add_argument("--validate", metavar="FILE")
parser.add_argument("--import-file", metavar="FILE")
parser.add_argument("--primary", default="")
parser.add_argument("--secondary", default="")
parser.add_argument("--mode", choices=["dark", "light"], default="dark")
args = parser.parse_args()


def validate_scheme(data):
    errors = []
    if not isinstance(data, dict):
        return ["the file must hold a JSON object"]
    if not isinstance(data.get("name"), str) or not data["name"].strip():
        errors.append('"name" must be a non-empty string')
    accent_names = {}
    for mode in ("dark", "light"):
        block = data.get(mode)
        if not isinstance(block, dict):
            errors.append(f'"{mode}" block is missing')
            continue
        for key in SURFACE_KEYS:
            value = block.get(key)
            if not (isinstance(value, str) and HEX.match(value)):
                errors.append(f'{mode}.{key} must be a hex color like "#1e1e2e"')
        accents = block.get("accents")
        if not isinstance(accents, dict) or not accents:
            errors.append(f'{mode}.accents must list at least one accent color')
            accents = {}
        for name, value in accents.items():
            if not (isinstance(value, str) and HEX.match(value)):
                errors.append(f'{mode}.accents.{name} must be a hex color')
        accent_names[mode] = set(accents)
        term = block.get("term")
        if not (isinstance(term, list) and len(term) == 16 and all(isinstance(c, str) and HEX.match(c) for c in term)):
            errors.append(f"{mode}.term must be a list of exactly 16 hex colors")
    defaults = data.get("defaults")
    if not isinstance(defaults, dict):
        errors.append('"defaults" must set primary, secondary and tertiary accent names')
    else:
        for slot in ("primary", "secondary", "tertiary"):
            name = defaults.get(slot)
            for mode, names in accent_names.items():
                if name not in names:
                    errors.append(f'defaults.{slot} "{name}" is not an accent in {mode}.accents')
    return errors


def load_scheme_file(path):
    try:
        data = json.loads(Path(path).read_text())
    except (OSError, json.JSONDecodeError) as exc:
        return None, [f"cannot read JSON: {exc}"]
    errors = validate_scheme(data)
    return (None, errors) if errors else (data, [])


def discover_schemes():
    found = {}
    for source, directory in (("builtin", SCHEMES_DIR), ("user", USER_SCHEMES_DIR)):
        if not directory.is_dir():
            continue
        for file in sorted(directory.glob("*.json")):
            if file.stem.startswith("_"):
                continue
            data, errors = load_scheme_file(file)
            if data is None:
                print(f"[named_scheme] skipping {file}: {'; '.join(errors)}", file=sys.stderr)
                continue
            found[file.stem] = (source, data)
    return found


if args.validate:
    _, errors = load_scheme_file(args.validate)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    print("OK")
    sys.exit(0)

if args.import_file:
    source = Path(args.import_file)
    _, errors = load_scheme_file(source)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        sys.exit(1)
    USER_SCHEMES_DIR.mkdir(parents=True, exist_ok=True)
    target = USER_SCHEMES_DIR / re.sub(r"[^A-Za-z0-9_-]", "_", source.stem).lstrip("_")
    target = target.with_suffix(".json")
    target.write_text(source.read_text())
    print(target.stem)
    sys.exit(0)

if args.list:
    listing = {}
    for scheme_id, (source, data) in discover_schemes().items():
        listing[scheme_id] = {
            "name": data["name"],
            "source": source,
            "defaults": data["defaults"],
            "accents": {mode: data[mode]["accents"] for mode in ("dark", "light")},
        }
    print(json.dumps(listing))
    sys.exit(0)

if not args.scheme:
    parser.error("--scheme is required")

schemes = discover_schemes()
if args.scheme not in schemes:
    print(f"unknown scheme: {args.scheme}", file=sys.stderr)
    sys.exit(1)
_, scheme = schemes[args.scheme]
theme_id = re.sub(r"[^a-z0-9-]", "-", f"{ITEM}-{args.scheme}".lower()) + "-custom"


def block(mode):
    palette = scheme[mode]
    accents = palette["accents"]
    chosen = dict(scheme["defaults"])
    for slot, name in (("primary", args.primary), ("secondary", args.secondary)):
        if name in accents:
            chosen[slot] = name
    out = {f"m{slot.capitalize()}": accents[name] for slot, name in chosen.items()}
    out.update({key: palette[role] for key, role in ROLE_MAP.items()})
    out["mShadow"] = "#000000"
    return out


for mode, suffix in (("dark", ""), ("light", " Light")):
    folder = THEMES_DIR / (theme_id + ("-light" if mode == "light" else ""))
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "scheme.json").write_text(json.dumps({mode: block(mode)}, indent=2) + "\n")
    meta = {"item": f"subshells/{ITEM}", "label": scheme["name"] + suffix, "provider": "end-4-PC"}
    (folder / "meta.json").write_text(json.dumps(meta, indent=2) + "\n")

applied = theme_id + ("-light" if args.mode == "light" else "")
sys.exit(subprocess.run(["ryoku-shell", "theme", applied]).returncode)
