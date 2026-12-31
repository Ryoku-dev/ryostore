"""The maker's community widgets (snowarch/inir-hub, MIT), installed on a click.

Nothing is fetched until a person installs one. The repository's widgets/ folder then comes
once, at the commit named in maker_hub.json, through community_parts.py's checked unpack (the
whole repository is over its file limit), and that widget is copied into Shima's widgets folder
with `import qs` pointed at this port's `inir`.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from . import widgets

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import community_parts  # noqa: E402

# what the maker's widgets are made of, beside the data kinds a pack may hold
KINDS = community_parts.PACK_KINDS | {"", "qml", "js", "mjs", "py", "sh", "frag", "qsb"}
MARK = ".ryoku-maker"  # only a folder that carries it is ever replaced or removed
IMPORT = re.compile(r"^(\s*(?:\.)?import\s+)qs(?=[.\s;]|$)", re.M)


def catalogue() -> dict:
    return json.loads((HERE / "maker_hub.json").read_text())


def _helper(*args: str) -> dict:
    done = subprocess.run([sys.executable, "-B", str(HERE.parent / "community_parts.py"), "iris", *args],
                          capture_output=True, text=True, check=False)
    try:
        reply = json.loads(done.stdout)
    except ValueError:
        reply = {"ok": False, "error": done.stderr.strip() or "The download did not finish."}
    if not reply.get("ok"):
        raise RuntimeError(reply.get("error", "The download did not finish."))
    return reply


def _part() -> Path:
    """Where the downloaded widgets/ folder is kept, inside Shima's own data."""
    return community_parts.home_of("iris") / "maker-hub"


def _download(book: dict) -> Path:
    kept = _part() / book["commit"]
    if kept.is_dir():
        return kept
    home = community_parts.home_of("iris")
    try:
        with community_parts.locked(home / "installing"):
            with tempfile.TemporaryDirectory(prefix=".tmp-", dir=home) as scratch:
                staging = Path(scratch, "widgets")
                staging.mkdir()
                community_parts.unpack(book["repo"], book["commit"], staging, Path(scratch, "git"), "widgets", KINDS)
                shutil.rmtree(_part(), ignore_errors=True)  # an older commit's copy
                _part().mkdir()
                staging.rename(kept)
    except (community_parts.Refused, OSError) as error:
        if str(error).startswith("git "):
            raise RuntimeError("The maker's widgets could not be downloaded. Check the connection and try again.")
        raise RuntimeError(str(error))
    return kept


def _mark(folder: Path) -> dict | None:
    try:
        return json.loads((folder / MARK).read_text())
    except (OSError, ValueError):
        return None


def listing() -> dict:
    book = catalogue()
    root = widgets.widgets_root()
    for item in book["widgets"]:
        mark = _mark(root / item["id"])
        item["installed"] = mark["version"] if mark else ""
    book["agreed"] = bool(_helper("list").get("agreed"))
    return book


def install(name: str, agreed: bool = False) -> None:
    book = catalogue()
    item = next((i for i in book["widgets"] if i["id"] == name), None)
    if item is None:
        raise RuntimeError(f"The maker's hub has no widget called {name}.")
    root = widgets.widgets_root()
    target = root / name
    if (target.exists() or target.is_symlink()) and _mark(target) is None:
        raise RuntimeError(f"You already have your own widget called {name}; it is left as it is.")
    if agreed:
        _helper("agree")
    if not _helper("list").get("agreed"):
        raise RuntimeError("Read and accept the warning first: made by others, not checked by Ryoku.")
    source = _download(book) / name
    if not source.is_dir():
        raise RuntimeError(f"The maker's hub no longer has {name}.")
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".maker-", dir=root) as scratch:
        staged = Path(scratch, name)
        shutil.copytree(source, staged)
        for path in staged.rglob("*"):
            if path.suffix in (".qml", ".js", ".mjs") and path.is_file():
                text = path.read_text(errors="surrogateescape")
                path.write_text(IMPORT.sub(r"\1inir", text), errors="surrogateescape")
        for path in staged.rglob("*"):
            if path.suffix in (".sh", ".py") and path.is_file():
                path.chmod(0o755)  # the unpack writes data modes; the maker's scripts are run by name
        (staged / MARK).write_text(json.dumps({"commit": book["commit"], "version": item["version"]}) + "\n")
        if target.exists():
            target.rename(Path(scratch, "old"))
        staged.rename(target)


def remove(name: str) -> None:
    root = widgets.widgets_root()
    if not widgets.NAME.match(name) or _mark(root / name) is None:
        raise RuntimeError(f"{name} did not come from the maker's hub.")
    shutil.rmtree(root / name)
    if not any(_mark(folder) for folder in root.iterdir()):
        # the last one is gone: so is the download
        shutil.rmtree(_part(), ignore_errors=True)


def cli(args):
    """cli maker-hub list | install <name> [--agreed] | remove <name>"""
    try:
        if args[:1] == ["list"]:
            print(json.dumps(listing()))
        elif args[:1] == ["install"] and len(args) in (2, 3):
            install(args[1], args[2:] == ["--agreed"])
        elif args[:1] == ["remove"] and len(args) == 2:
            remove(args[1])
        else:
            sys.stderr.write("usage: inir cli maker-hub list | install <name> [--agreed] | remove <name>\n")
            return 2
    except RuntimeError as error:
        sys.stderr.write(f"{error}\n")
        return 1
    return 0
