"""What CONTRIBUTING.md asks of every addition, as far as a machine can check it."""

from __future__ import annotations

import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tomllib
from typing import Any

from .behaviour import _C_LIKE, _HASH_COMMENT, _SCANNED_DIRS, _SHEBANG, _mask_c_like, _strip_hash_comments
from .images import webp_dimensions
from .keybindings import reserved_registrations


KINDS = ("subshell", "widget", "other")
REPO_PATTERN = re.compile(
    r"https://github\.com/(?P<owner>[A-Za-z0-9](?:[A-Za-z0-9-]{0,38}))/ryoku-(?P<kind>subshell|widget|other)-(?P<id>[a-z][a-z0-9-]{1,30})"
)
RYOKU_PATTERN = re.compile(r"[0-9]+\.[0-9]+")

PREVIEWS = 5
PREVIEW_MIN = (1280, 720)
# How far a picture moves when halved and doubled again, at its sharpest pixel. Real captures
# measure 0.46 and up, the same captures blurred or badly enlarged 0.21 and down.
SHARP_ENOUGH = 0.3
README_WORDS = 250
README_HEADINGS = ("What it does", "How you use it", "Why install it")
DESCRIPTION_LENGTH = (80, 600)
PLACEHOLDERS = ("your name", "example subshell", "example widget", "lorem ipsum", "describe your ")
# the starter README's own sentences
README_PLACEHOLDERS = ("say it in two or three sentences", "where it goes, what you click", "what it does better than what people already have")

# [access] keys: (what the Store calls it, what gives it away in code)
ACCESS: dict[str, tuple[str, re.Pattern[str]]] = {
    "keybinds": ("Keybinds", re.compile(r"\b\w*(?:GlobalShortcut|CustomShortcut)\b|\bhl\.bind\b|\bbindsym\b")),
    "network": ("Network", re.compile(r"\bXMLHttpRequest\b|\bcurl\b|\bwget\b|\bWebSocket\b|\burllib\b|\brequests\.(?:get|post)\b|\baiohttp\b|\bimport\s+QtWebSockets\b|\bimport\s+QtWebEngine\b")),
    "commands": ("Runs other programs", re.compile(r"\bProcess\s*\{|\bexecDetached\b|\bsubprocess\b|\bos\.system\b|\bSpawn\.run")),
    "browser": ("Your browser", re.compile(r"\.mozilla\b|\.zen\b|\.config/(?:google-chrome|chromium|BraveSoftware|vivaldi|opera|microsoft-edge|net\.imput\.helium)|\b(?:cookies|places)\.sqlite\b|\bLogin Data\b")),
    "cache": ("Cache", re.compile(r"\bXDG_CACHE_HOME\b|\.cache/")),
    "files": ("Your files", re.compile(r"\bXDG_(?:DOCUMENTS|DOWNLOAD|PICTURES|MUSIC|VIDEOS|DESKTOP)_DIR\b|\bxdg-user-dir\b|\bFolderListModel\b|\$HOME/(?:Documents|Downloads|Pictures|Music|Videos|Desktop)\b|~/(?:Documents|Downloads|Pictures|Music|Videos|Desktop)\b|\bStandardPaths\.")),
    "settings": ("Other settings", re.compile(r"\bshell\.json\b|\blauncher\.json\b|\bwidgets\.json\b|\bgsettings\s+set\b|\bdconf\s+write\b|\bkwriteconfig\d?\b|\.config/(?:hypr|niri|gtk|kitty|fish|zsh)")),
    "clipboard": ("Clipboard", re.compile(r"\bwl-(?:copy|paste)\b|\bcliphist\b|\bclipboardText\b|\b\w+\.Clipboard\b")),
    "notifications": ("Notifications", re.compile(r"\bNotificationServer\b|\b\w+\.Notifs\b")),
    "microphone": ("Microphone", re.compile(r"\bpw-record\b|\bparec(?:ord)?\b|\barecord\b|\bdefaultAudioSource\b|\b\w+\.(?:Dictation|VoiceBars)\b")),
    "camera": ("Camera", re.compile(r"/dev/video|\bv4l2|\bCaptureSession\b|\bCamera\s*\{|\b\w+\.Camera\b")),
    "screen": ("Screen capture", re.compile(r"\bgrim\b|\bwf-recorder\b|\bwl-screenrec\b|\bgpu-screen-recorder\b|\bScreencopyView\b|\b\w+\.(?:Capture|Recorder)\b")),
    "location": ("Location", re.compile(r"\bgeoclue\b|\bipinfo\b|\bip-api\b|\bipapi\b|\bgeoip\b", re.IGNORECASE)),
    "passwords": ("Passwords and keys", re.compile(r"\bsecret-tool\b|\blibsecret\b|\bkwallet\b|\.ssh/|\.gnupg\b|\bgpg\s|\b\w+\.Keyring\b")),
}


# NixOS has only /bin/sh and /usr/bin/env, so any other fixed interpreter path fails there
FIXED_INTERPRETER = re.compile(rb"#![ \t]*(/(?:usr/)?bin/(bash|zsh|fish|python3?|node|perl))(?=[ \t\r\n]|$)")


def interpreter_problems(item: Path) -> list[str]:
    found = []
    for path in sorted(item.rglob("*")):
        if path.is_symlink() or not path.is_file() or ".git" in path.relative_to(item).parts:
            continue
        with path.open("rb") as file:
            match = FIXED_INTERPRETER.match(file.readline(256))
        if match:
            found.append(f"{path.relative_to(item).as_posix()}:1: start it with #!/usr/bin/env {match[2].decode()}; {match[1].decode()} is missing on NixOS")
    return found


def access_text(access: dict[str, str]) -> str:
    """The lines the Store shows under an item's description."""
    if not access:
        return ""
    return "What it touches\n" + "\n".join(f"{ACCESS[key][0]}: {access[key].strip()}" for key in ACCESS if key in access)


def code(path: Path, text: str) -> str | None:
    """A source file without its comments, or None for a file that holds no code."""
    suffix = path.suffix.lower()
    if suffix in _C_LIKE:
        return _mask_c_like(text)[0]
    if suffix in _HASH_COMMENT or (not suffix and _SHEBANG.match(text)):
        return _strip_hash_comments(text)
    return None


def used_access(item: Path) -> dict[str, str]:
    """Each [access] key the item's code needs, with the first `file:line` that needs it."""
    found: dict[str, str] = {}
    own = f"ryoku/subshells/{item.name}/"
    for folder in sorted(_SCANNED_DIRS):
        for path in sorted((item / folder).rglob("*")):
            if not path.is_file() or path.is_symlink():
                continue
            try:
                text = code(path, path.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            for number, line in enumerate((text or "").splitlines(), start=1):
                # its own settings and state are not somebody else's
                if own in line:
                    continue
                for key, (_, pattern) in ACCESS.items():
                    if key not in found and pattern.search(line):
                        found[key] = f"{path.relative_to(item).as_posix()}:{number}"
    return found


def sharpness(path: Path) -> float | None:
    """None when ImageMagick is missing, so nothing is claimed about the picture."""
    magick = shutil.which("magick") or shutil.which("convert")
    if magick is None:
        return None
    result = subprocess.run(
        [magick, f"webp:{path}", "-colorspace", "Gray", "-alpha", "off",
         "(", "+clone", "-resize", "50%", "-resize", "200%", ")",
         "-gravity", "northwest", "-compose", "difference", "-composite", "-format", "%[fx:maxima]", "info:"],
        capture_output=True, text=True, timeout=60,
    )
    try:
        return float(result.stdout)
    except ValueError:
        return None


def preview_problems(item: Path, metadata: dict[str, Any]) -> list[str]:
    names = [metadata.get("preview", "preview.webp"), *metadata.get("screenshots", [])]
    problems: list[str] = []
    seen: dict[str, str] = {}
    large = 0
    starter = Path(__file__).resolve().parents[2] / "templates/subshell/preview.webp"
    if starter.is_file():
        seen[hashlib.sha256(starter.read_bytes()).hexdigest()] = "the starter's, so take your own"
    for name in names:
        path = item / name
        try:
            width, height = webp_dimensions(path)
        except (OSError, ValueError):
            problems.append(f"{name}: save it as a WebP image (magick shot.png -quality 92 {Path(name).stem}.webp)")
            continue
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest in seen:
            problems.append(f"{name}: the same picture as {seen[digest]}")
            continue
        seen[digest] = name
        sharp = sharpness(path)
        if sharp is not None and sharp < SHARP_ENOUGH:
            problems.append(f"{name}: looks blurry; capture it again at full size instead of enlarging it")
            continue
        large += width >= PREVIEW_MIN[0] and height >= PREVIEW_MIN[1]
    if large < PREVIEWS:
        problems.append(
            f"previews: {large} of the {PREVIEWS} you need. Put {PREVIEWS} different pictures of at least "
            f"{PREVIEW_MIN[0]}x{PREVIEW_MIN[1]} in preview.webp and screenshots/, and list them in item.toml"
        )
    return problems


def readme_problems(item: Path) -> list[str]:
    try:
        text = (item / "README.md").read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return ["README.md: missing"]
    headings = {match.strip().casefold() for match in re.findall(r"(?m)^#{1,3}[ \t]+(.+)$", text)}
    problems = [f"README.md: add a \"{heading}\" section" for heading in README_HEADINGS if heading.casefold() not in headings]
    # credits belong to other people and may run as long as they need
    body = re.split(r"(?im)^#{1,3}[ \t]+credits\b", text)[0]
    body = re.sub(r"(?m)^Based on .+ by .+https://.*$", " ", body)
    body = re.sub(r"(?s)```.*?```|!\[[^\]]*\]\([^)]*\)", " ", body)
    if any(line in text.casefold() for line in README_PLACEHOLDERS):
        problems.append("README.md: still has the starter's sentences; write your own")
    words = len(body.split())
    if words > README_WORDS:
        problems.append(f"README.md: {words} words; keep it under {README_WORDS}")
    return problems


def kind_of(metadata: dict[str, Any], provides: dict[str, Any] | None = None) -> str:
    """subshell: a whole desktop. widget: desktop widgets and nothing else. other: any other part."""
    shell = metadata.get("shell", {})
    if not shell.get("componentsOnly", False):
        return "subshell"
    parts = set(metadata.get("provides", {}) if provides is None else provides) - {"settings", "colorscheme", "preset"}
    return "widget" if parts == {"desktopWidgets"} and not shell.get("standaloneBar", False) else "other"


def notice_problems(item: Path, licence: str) -> list[str]:
    """The starter's NOTICE names its maker and adds terms to the GPL, so it needs both to be true."""
    path = item / "NOTICE"
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    found = []
    if "Your Name" in text or "/your-github/" in text:
        found.append("NOTICE: put in your name and your repo")
    if "GNU GPL version 3, section 7" in text and "GPL-3.0" not in licence:
        found.append(f"NOTICE: its terms only work with the GPL, and item.toml says {licence}; delete NOTICE or go back to the GPL")
    return found


def problems(item: Path, provides: dict[str, Any] | None = None) -> list[str]:
    """Everything to fix before the item can be submitted. `provides` is the built item's parts,
    which also holds the ones found from their folders."""
    metadata = tomllib.loads((item / "item.toml").read_text(encoding="utf-8"))
    found: list[str] = []
    kind = kind_of(metadata, provides)
    repo = REPO_PATTERN.fullmatch(str(metadata.get("repo", "")))
    if not repo or repo["owner"] == "your-github":
        found.append(f"item.toml: set repo = \"https://github.com/<you>/ryoku-{kind}-{item.name}\"")
    elif repo["kind"] != kind:
        found.append(f"item.toml: this is a {kind}, so the repo is named ryoku-{kind}-{item.name}" if kind != "other"
                     else f"item.toml: this is neither a whole subshell nor only a widget, so the repo is named ryoku-other-{item.name}")
    if not metadata.get("ryoku"):
        found.append("item.toml: set ryoku to the Ryoku version you tested on, such as \"2.0\"")
    description = str(metadata.get("description", "")).strip()
    low, high = DESCRIPTION_LENGTH
    if not low <= len(description) <= high:
        found.append(f"item.toml: description is {len(description)} characters; say what it is and does in {low} to {high}")
    if description.casefold() == str(metadata.get("summary", "")).strip().casefold():
        found.append("item.toml: description repeats the summary")
    text = " ".join([description, str(metadata.get("name", "")), str(metadata.get("summary", "")), *map(str, metadata.get("authors", []))]).casefold()
    found.extend(f"item.toml: still has the starter's text \"{word.strip()}\"" for word in PLACEHOLDERS if word in text)
    declared = metadata.get("access", {})
    found.extend(
        f"{where}: touches {ACCESS[key][0].lower()}; say why under [access] in item.toml: {key} = \"...\""
        for key, where in used_access(item).items() if key not in declared
    )
    for path in sorted((item / "qml").rglob("*.qml")):
        where = path.relative_to(item).as_posix()
        found.extend(f"{where}: takes {chord}, which belongs to Ryoku" for chord in reserved_registrations(where, path.read_bytes()))
    found.extend(interpreter_problems(item))
    found.extend(readme_problems(item))
    found.extend(notice_problems(item, str(metadata.get("license", ""))))
    found.extend(preview_problems(item, metadata))
    return found
