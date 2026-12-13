"""Submission declarations are evidence to review, never a substitute for machine or visual review."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import PurePosixPath
import re
from urllib.parse import unquote, urlsplit


CUSTOMIZATION = {"clipboard", "desktop-widgets", "notifications", "quick-settings", "rices", "ryogami"}
MAINTENANCE = {".github", "docs", "tools", "tests", "schema", "templates"}
IMAGE_SUFFIXES = {".png", ".webp", ".jpg", ".jpeg"}


@dataclass(frozen=True)
class Decision:
    origin: str
    products: tuple[str, ...]
    problems: tuple[str, ...]
    adult: bool
    sensitive: bool


def visible_text(body: str) -> str:
    body = body.replace("\r\n", "\n")
    body = re.sub(r"<!--.*?-->", "", body, flags=re.S)
    return re.sub(r"(?ms)^\s*(`{3,}|~{3,})[^\n]*\n.*?^\s*\1\s*$", "", body)


def screenshot_references(body: str) -> list[str]:
    body = visible_text(body)
    refs = re.findall(r'!\[[^\]\n]*\]\(\s*<?([^\s)>]+)>?(?:\s+"[^"\n]*")?\s*\)', body)
    refs += re.findall(r'<img\b[^>]*\bsrc=["\']([^"\']+)["\']', body, flags=re.I)
    return refs


def repository_image(ref: str, repository: str, head: str) -> str | None:
    """Resolve only repo-local images or GitHub URLs pinned to this head; never fetch arbitrary URLs."""
    parsed = urlsplit(ref)
    if parsed.scheme:
        parts = parsed.path.strip("/").split("/")
        if parsed.scheme != "https" or parsed.query or parsed.fragment:
            return None
        if parsed.netloc == "github.com" and parts[:3] == repository.split("/") + ["blob"] and len(parts) > 4 and parts[3] == head:
            path = "/".join(parts[4:])
        elif parsed.netloc == "raw.githubusercontent.com" and parts[:2] == repository.split("/") and len(parts) > 3 and parts[2] == head:
            path = "/".join(parts[3:])
        else:
            return None
    elif not parsed.netloc and not parsed.query and not parsed.fragment:
        path = parsed.path
    else:
        return None
    path = unquote(path)
    parts = PurePosixPath(path).parts
    if not path or path.startswith("/") or ".." in parts or "\\" in path or any(ord(c) < 32 for c in path):
        return None
    if not parts or parts[0] not in {"subshells", "customization"} or PurePosixPath(path).suffix.lower() not in IMAGE_SUFFIXES:
        return None
    return path


def _uploaded_image(ref: str) -> bool:
    parsed = urlsplit(ref)
    return parsed.scheme == "https" and not parsed.query and not parsed.fragment and (
        parsed.netloc == "github.com" and parsed.path.startswith("/user-attachments/assets/") and len(parsed.path.split("/")) == 4
        or parsed.netloc == "user-images.githubusercontent.com" and PurePosixPath(parsed.path).suffix.lower() in IMAGE_SUFFIXES
    )


def _sections(body: str, problems: list[str]) -> dict[str, str]:
    found: dict[str, str] = {}
    matches = list(re.finditer(r"(?m)^##[ \t]+([^\n]+)\n?", body))
    for i, match in enumerate(matches):
        name = match[1].strip().casefold()
        if name in found:
            problems.append(f"Duplicate PR section: {match[1].strip()}")
        found[name] = body[match.end():matches[i + 1].start() if i + 1 < len(matches) else len(body)].strip()
    return found


def _fields(text: str, problems: list[str]) -> dict[str, str]:
    fields: dict[str, str] = {}
    for name, value in re.findall(r"(?m)^([A-Za-z][A-Za-z ]+):[ \t]*(.*)$", text):
        key = name.strip().casefold()
        if key in fields:
            problems.append(f"Duplicate declaration: {name}")
        fields[key] = value.strip().strip("`")
    return fields


def _filled(value: str) -> bool:
    return bool(value.strip()) and not re.search(r"\bTODO\b|replace me|fill (?:this|in)|<[^>]+>|^\.\.\.$", value, flags=re.I)


def evaluate(
    body: str, head: str, author: str, changed_paths: list[str], *, official_allowed: bool = False,
    official_promotions: tuple[str, ...] = (), screenshot_ids: dict[str, str | None] | None = None,
) -> Decision:
    problems: list[str] = []
    products: set[str] = set()
    for path in changed_paths:
        parts = PurePosixPath(path).parts
        if ".." in parts or path.startswith("/") or "\\" in path or any(ord(c) < 32 for c in path):
            problems.append("Invalid changed-file path")
        elif len(parts) >= 3 and parts[0] == "subshells":
            products.add("/".join(parts[:2]))
        elif len(parts) == 2 and parts[0] == "measurements" and re.fullmatch(r"[a-z][a-z0-9-]{1,30}\.json", parts[1]):
            products.add("subshells/" + PurePosixPath(parts[1]).stem)
        elif parts and parts[0] == "customization":
            if len(parts) >= 3 and parts[2] != ".gitkeep":
                products.add("/".join(parts[:3]))
                problems.append(f"{path}: this reserved category needs reviewed category support before accepting payloads")
            elif len(parts) > 1 and parts[1] not in CUSTOMIZATION:
                problems.append(f"{path}: unknown customization category")
        elif parts and (parts[0] in MAINTENANCE or len(parts) == 1 and (path.endswith(".md") or path in {"LICENSE", "NOTICE", ".gitignore", ".gitattributes"}) or path == "subshells/registry.json"):
            continue
        else:
            problems.append(f"{path}: put products in a supported catalogue category")
    visible = visible_text(body)
    sections = _sections(visible, problems)
    requested = sections.get("classification", "").strip().casefold()
    if requested not in {"community", "official"}:
        problems.append("Classification must be exactly community or official")
    origin = "official" if requested == "official" and official_allowed else "community"
    if requested == "official" and not official_allowed:
        problems.append("Official status requires a maintainer's authorization; contributors start as community")
    if official_promotions and (not official_allowed or requested != "official"):
        problems.append("New official = true claims require an authorized Official contribution")
    content = _fields(sections.get("content declaration", ""), problems)
    adult = bool(re.search(r"(?im)^[ \t]*Adult content[ \t]*:[ \t`]*yes\b", visible))
    sensitive = content.get("extreme hate content", "").casefold() == "review"
    if content.get("adult content", "").casefold() not in {"no", "yes"}:
        problems.append("Content declaration needs Adult content: no or yes")
    if adult:
        problems.append("18+ content is not accepted; this submission is automatically declined")
    if content.get("extreme hate content", "").casefold() not in {"none", "review"}:
        problems.append("Content declaration needs Extreme hate content: none or review")
    if products:
        for name in ("Community benefit", "Distinctiveness", "Default replacement"):
            if not _filled(sections.get(name.casefold(), "")):
                problems.append(f"Complete the {name} section with a concrete explanation")
        refs = screenshot_references(sections.get("screenshots", ""))
        identities: set[str] = set()
        for ref in refs:
            if screenshot_ids is not None:
                identity = screenshot_ids.get(ref)
            else:
                identity = ref if _uploaded_image(ref) or repository_image(ref, "example/repo", head) else None
            if identity:
                identities.add(identity)
            else:
                problems.append("Screenshots must be existing repository images pinned to this commit or GitHub image uploads")
        if len(identities) < 4:
            problems.append("Include at least four distinct screenshots in the PR Screenshots section")
        machine = _fields(sections.get("machine testing", ""), problems)
        if machine.get("commit") != head:
            problems.append("Machine testing Commit must name the current commit SHA")
        for field in ("Machine", "Commands", "Results", "Evidence", "Tester", "Reviewer"):
            if not _filled(machine.get(field.casefold(), "")):
                problems.append(f"Machine testing needs {field}")
        evidence = urlsplit(machine.get("evidence", ""))
        if evidence.scheme != "https" or not evidence.netloc:
            problems.append("Evidence must link to accessible machine test logs or a review record over HTTPS")
        tester, reviewer = machine.get("tester", ""), machine.get("reviewer", "")
        if not re.fullmatch(r"@[A-Za-z0-9][A-Za-z0-9-]{0,38}", tester) or not re.fullmatch(r"@[A-Za-z0-9][A-Za-z0-9-]{0,38}", reviewer):
            problems.append("Tester and Reviewer must name GitHub accounts")
        if reviewer.casefold() in {tester.casefold(), "@" + author.casefold()}:
            problems.append("Machine review must be independent of the author and tester")
        settings = _fields(sections.get("settings impact", ""), problems)
        mode = settings.get("mode")
        if mode not in {"none", "opt-in"}:
            problems.append("Settings impact Mode must be none or opt-in; forced overrides are not accepted")
        required = ("Disclosure", "Uninstall") + (("Paths", "Toggle", "Restore", "Cleanup") if mode == "opt-in" else ())
        for field in required:
            if not _filled(settings.get(field.casefold(), "")):
                problems.append(f"Settings impact needs {field}")
    return Decision(origin, tuple(sorted(products)), tuple(problems), adult, sensitive)
