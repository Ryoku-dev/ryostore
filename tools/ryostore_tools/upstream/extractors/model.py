"""What extractors return, and the shared strict checks they use."""
from __future__ import annotations

from dataclasses import dataclass, field
import json
from pathlib import Path
import re

from ..model import UpstreamError
from .jsliteral import LiteralError, read_property

# Roster icon for widgets whose upstream icon is not a Material Symbols name
# (Nerd Font glyphs, none at all). contrib-overrides.json replaces it.
DEFAULT_ICON = "widgets"
COLOR = re.compile(r"#[0-9A-Fa-f]{6}(?:[0-9A-Fa-f]{2})?")


class DeriveError(UpstreamError):
    pass


class NotMaterialised(DeriveError):
    """A derive source the item tree does not carry yet (offline only)."""


@dataclass
class Widget:
    id: str
    label: str
    icon: str
    sizes: list[str]
    path: str
    extra: dict = field(default_factory=dict)


@dataclass
class Palette:
    stem: str
    name: str
    mode: str  # dark | light
    colors: dict[str, str]


@dataclass
class Preset:
    stem: str
    name: str
    settings: dict
    description: str = ""
    components: dict = field(default_factory=dict)  # set by derive from the entry's `components`
    # The preset's `system` block. `colorscheme` holds the upstream scheme name
    # until derive resolves it to the colorscheme contribution id.
    system: dict = field(default_factory=dict)


@dataclass
class Settings:
    """One settings descriptor (`data/settings/<id>.json`)."""
    stem: str
    name: str
    descriptor: dict


@dataclass
class Component:
    folder: str
    kind: str
    name: str
    description: str
    path: str


@dataclass
class Extraction:
    widgets: list[Widget] | None = None
    palettes: list[Palette] | None = None
    presets: list[Preset] | None = None
    components: list[Component] | None = None
    settings: list[Settings] | None = None
    warnings: list[str] = field(default_factory=list)


def check_keys(value: object, allowed: set[str], label: str, required: set[str] = frozenset()) -> dict:
    if not isinstance(value, dict):
        raise DeriveError(f"{label}: expected an object")
    unknown = sorted(set(value) - allowed)
    if unknown:
        raise DeriveError(f"{label}: unrecognised key {unknown[0]!r}")
    missing = sorted(required - set(value))
    if missing:
        raise DeriveError(f"{label}: missing {missing[0]!r}")
    return value


def text(value: object, label: str) -> str:
    if not isinstance(value, str):
        raise DeriveError(f"{label}: expected a string literal, found {value!r}")
    return value


def literal(path: Path, name: str, label: str) -> object:
    try:
        return read_property(path.read_text(encoding="utf-8"), name)
    except (OSError, UnicodeDecodeError, LiteralError) as error:
        raise DeriveError(f"{label}: {error}") from error


def load_json(path: Path, label: str) -> object:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DeriveError(f"{label}: {error}") from error


def color(value: object, label: str) -> str:
    if not isinstance(value, str) or not COLOR.fullmatch(value):
        raise DeriveError(f"{label}: expected #rrggbb, found {value!r}")
    return value.lower()


def slug(value: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")


def sentence(identifier: str) -> str:
    """`worldClock` / `world-clock` -> `World clock`."""
    words = re.sub(r"([a-z0-9])([A-Z])", r"\1 \2", identifier).replace("_", " ").replace("-", " ").split()
    return " ".join(words).capitalize()


def parent(path: str) -> str:
    return path.rsplit("/", 1)[0] if "/" in path else ""


def join(base: str, relative: str) -> str:
    return f"{base}/{relative}" if base else relative
