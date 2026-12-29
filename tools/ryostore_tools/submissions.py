"""Submission declarations are evidence to review, never a substitute for machine or visual review."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import PurePosixPath
import re
from urllib.parse import unquote, urlsplit

from .rices import PICTURES
from .standards import PREVIEWS, REPO_PATTERN


PROMISES = 3
SHELVES = ("subshells", "rices")
MAINTENANCE = {".github", "docs", "tools", "tests", "schema", "templates"}
IMAGE_SUFFIXES = {".png", ".webp", ".jpg", ".jpeg"}
OFFICIAL_CLASS = "Official status needs a Ryoku organization member or maintainer approval. Promoting a community item requires a maintainer."
SUPPORT_LOOK = "Support link: a person must look, because GitHub did not prove whose page it is. A maintainer checks the page and approves this commit"
SUPPORT_REFUSED = "Support link: [support] does not follow the rules in docs/items.md#support-link; the log of the support job says why"
OFFICIAL_CLAIM = "New official = true claims require an authorized Official contribution"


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
    if not parts or parts[0] not in SHELVES or PurePosixPath(path).suffix.lower() not in IMAGE_SUFFIXES:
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


def repo_section(body: str) -> tuple[str, str]:
    """The author's repo and the commit the Store's copy was taken from."""
    text = _sections(visible_text(body), []).get("repo", "")
    commit = re.search(r"(?m)^Commit:[ \t]*`?([0-9a-f]{40})`?[ \t]*$", text)
    return (text.splitlines() or [""])[0].strip().rstrip("/"), commit[1] if commit else ""


def own_repo_problems(title: str, body: str, products: tuple[str, ...], repos: dict[str, str | None]) -> list[str]:
    """`repos` holds each changed item's `repo`: a link, "" for a new item without one, None for an
    item that was in the Store before additions had their own repos."""
    looks = [product for product in products if product.startswith("rices/")]
    if looks:
        if len(products) > 1:
            return ["Send one rice per pull request"]
        return [] if re.fullmatch(r"\[ryoku-rice\] \S.*", title) else ["Title: start with [ryoku-rice] and then the name"]
    problems = [f"{product}: every addition has its own repo; set repo in item.toml" for product in products if repos.get(product) == ""]
    own = [product for product in products if repos.get(product)]
    if not own:
        return problems
    if len(products) > 1:
        return problems + ["Send one addition per pull request"]
    repo = repos[own[0]]
    match = REPO_PATTERN.fullmatch(repo)
    if match is None:
        return problems + ["item.toml: repo is not a ryoku-subshell, ryoku-widget or ryoku-other repo on GitHub"]
    if not re.fullmatch(re.escape(f"[ryoku-{match['kind']}] ") + r"\S.*", title):
        problems.append(f"Title: start with [ryoku-{match['kind']}] and then the name")
    link, commit = repo_section(body)
    if link.casefold() != repo.casefold():
        problems.append("Repo: give the same link as repo in item.toml")
    if not commit:
        problems.append("Repo: add \"Commit: \" with the full commit the copy was taken from")
    return problems


def evaluate(
    body: str, head: str, author: str, changed_paths: list[str], *, official_allowed: bool = False,
    official_promotions: tuple[str, ...] = (), screenshot_ids: dict[str, str | None] | None = None,
    title: str = "", repos: dict[str, str | None] | None = None,
) -> Decision:
    problems: list[str] = []
    products: set[str] = set()
    for path in changed_paths:
        parts = PurePosixPath(path).parts
        if ".." in parts or path.startswith("/") or "\\" in path or any(ord(c) < 32 for c in path):
            problems.append("Invalid changed-file path")
        elif len(parts) >= 3 and parts[0] in SHELVES:
            products.add("/".join(parts[:2]))
        elif len(parts) == 2 and parts[0] == "measurements" and re.fullmatch(r"[a-z][a-z0-9-]{1,30}\.json", parts[1]):
            products.add("subshells/" + PurePosixPath(parts[1]).stem)
        elif parts and (parts[0] in MAINTENANCE or len(parts) == 1 and (path.endswith(".md") or path in {"LICENSE", "NOTICE", ".gitignore", ".gitattributes", "support.json"}) or len(parts) == 2 and parts[0] in SHELVES and parts[1] == "registry.json"):
            continue
        else:
            problems.append(f"{path}: an addition goes in one folder, subshells/<id>/, and a rice in rices/<id>/")
    visible = visible_text(body)
    sections = _sections(visible, problems)
    requested = sections.get("classification", "").strip().casefold()
    if requested not in {"community", "official"}:
        problems.append("Classification must be exactly community or official")
    origin = "official" if requested == "official" and official_allowed else "community"
    if requested == "official" and not official_allowed:
        problems.append(OFFICIAL_CLASS)
    if official_promotions and (not official_allowed or requested != "official"):
        problems.append(OFFICIAL_CLAIM)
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
        rice = any(product.startswith("rices/") for product in products)
        needed = 1 + PICTURES[0] if rice else PREVIEWS
        for name in ("What it looks like", "Wallpaper", "What it changes") if rice else ("What it does", "What it touches"):
            if not _filled(sections.get(name.casefold(), "")):
                problems.append(f"Fill in {name}")
        refs = screenshot_references(sections.get("previews", ""))
        identities: set[str] = set()
        for ref in refs:
            if screenshot_ids is not None:
                identity = screenshot_ids.get(ref)
            else:
                identity = ref if _uploaded_image(ref) or repository_image(ref, "example/repo", head) else None
            if identity:
                identities.add(identity)
            else:
                problems.append("Previews must be images in this pull request's newest commit, or GitHub image uploads")
        if len(identities) < needed:
            problems.append(f"Previews: show at least {needed} different pictures")
        tested = _fields(sections.get("tested", ""), problems)
        for field in ("Ryoku", "Machine", "Result"):
            if not _filled(tested.get(field.casefold(), "")):
                problems.append(f"Tested needs {field}")
        promises = re.findall(r"(?m)^[-*][ \t]+\[([ xX])\]", sections.get("promises", ""))
        if len(promises) < PROMISES or " " in promises:
            problems.append(f"Tick all {PROMISES} promises")
        repos = repos or {}
        problems.extend(own_repo_problems(title, body, tuple(sorted(products)), repos))
        if not rice and any(not repos.get(product) for product in products) and tested.get("commit") != head:
            problems.append("Tested needs \"Commit: \" with this pull request's newest commit")
    return Decision(origin, tuple(sorted(products)), tuple(problems), adult, sensitive)
