"""What a font file says about its own licence: the copyright and licence fields of its `name` table.

A repository's licence does not relicense a font somebody else drew. A font passes when its own
fields name a licence that lets the Store pass it on, or when the item has a licence file for it in
the same folder, named after the font: `LICENSE-OpenRunde.txt` or `OFL-GoogleSansFlex.txt`. A font
in a `[[fonts]]` row already has its licence file named there.
"""
from __future__ import annotations

from pathlib import Path
import re
import struct
import zlib

SUFFIXES = (".ttf", ".otf", ".ttc", ".woff", ".woff2")
_FREE = re.compile(r"open\s*font\s*licen[cs]e|\bOFL\b|openfontlicense|scripts\.sil\.org/OFL|apache\s*licen[cs]e|apache\.org/licenses"
                   r"|ubuntu\s*font\s*licen[cs]e|\bMIT\b|\b[AL]?GPL\b|GNU (lesser )?general public|\bCC0\b|public\s*domain|bitstream vera"
                   r"|creativecommons\.org/(publicdomain|licenses/by(-sa)?/)", re.I)
_LIMITED = re.compile(r"personal\s*(\(?non.?commercial\)?\s*)?use|non.?commercial|not for commercial|desktop use|end.user licen[cs]e"
                      r"|\bEULA\b|\b(demo|trial) (version|font)|by-nc", re.I)


def _table(data: bytes) -> bytes | None:
    """The `name` table of a TrueType, OpenType, collection or WOFF file."""
    if data[:4] == b"wOFF":
        for i in range(struct.unpack_from(">H", data, 12)[0]):
            tag, offset, packed, size = struct.unpack_from(">4sIII", data, 44 + 20 * i)
            if tag == b"name":
                body = data[offset:offset + packed]
                return zlib.decompress(body) if packed < size else body
        return None
    base = struct.unpack_from(">I", data, 12)[0] if data[:4] == b"ttcf" else 0
    for i in range(struct.unpack_from(">H", data, base + 4)[0]):
        tag, _, offset, size = struct.unpack_from(">4sIII", data, base + 12 + 16 * i)
        if tag == b"name":
            return data[offset:offset + size]
    return None


def fields(data: bytes) -> dict[int, str] | None:
    """Name ID -> text for copyright (0), licence (13) and licence address (14); None when it cannot be read."""
    try:
        table = _table(data)
        if table is None:
            return None
        count, strings = struct.unpack_from(">HH", table, 2)
        found: dict[int, str] = {}
        for i in range(count):
            platform, _, _, name, size, offset = struct.unpack_from(">6H", table, 6 + 12 * i)
            if name in (0, 13, 14):
                raw = table[strings + offset:strings + offset + size]
                text = raw.decode("mac_roman" if platform == 1 else "utf-16-be", "replace").strip("\0 \n\r\t")
                if text and text not in found.get(name, ""):
                    found[name] = f"{found[name]} {text}" if name in found else text
        return found
    except (struct.error, zlib.error, IndexError):
        return None


def problem(data: bytes) -> str | None:
    """Why the font's own fields do not let the Store pass it on, or None."""
    found = fields(data)
    if found is None:
        return "its licence fields cannot be read"
    licence = " ".join(found.get(name, "") for name in (13, 14))
    said = f"{found.get(0, '')} {licence}".strip()
    short = lambda text: " ".join(text.split())[:100]
    if limit := _LIMITED.search(said):
        return f"it limits the use ({short(said[max(0, limit.start() - 30):])!r})"
    if _FREE.search(said):
        return None
    if re.search(r"all\s*rights\s*reserved", said, re.I):
        return f"it says all rights reserved and names no open licence ({short(said)!r})"
    return f"it names no licence ({short(said)!r})" if said else "it has no copyright or licence field"


def _plain(name: str) -> str:
    return re.sub(r"[^a-z0-9]", "", name.lower())


def licence_file(font: Path) -> Path | None:
    """A licence file beside the font that is named after it, or after the start of its name."""
    wanted = _plain(font.stem)
    for path in sorted(font.parent.iterdir()):
        name = _plain(path.stem if path.suffix.lower() in (".txt", ".md") else path.name)
        rest = re.sub(r"licen[cs]e|copying|^ofl|ofl$", "", name)
        if path.is_file() and path != font and rest != name and len(rest) >= 4 and wanted.startswith(rest):
            return path
    return None


def unlicensed(paths) -> list[tuple[Path, str]]:
    """Of these files, each font that neither names an open licence nor has a licence file of its own."""
    hits = []
    for path in paths:
        if path.suffix.lower() in SUFFIXES and not licence_file(path):
            if why := problem(path.read_bytes()):
                hits.append((path, why))
    return hits


def advice(path: Path) -> str:
    """What the contributor has to do, in plain words."""
    family = path.stem.split("-")[0].replace(" ", "")
    return (f"If its licence lets others pass it on, put that licence text in the same folder, in a file named after "
            f"the font, for example LICENSE-{family}.txt. If it does not, take the font out.")
