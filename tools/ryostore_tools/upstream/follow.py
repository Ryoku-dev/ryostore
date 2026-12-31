"""Moves upstream made that a fixed rule can follow: a folder behind a symlink, and test files nothing uses. A
rule acts only where the result cannot be wrong; every file it touches is listed as settled."""
from __future__ import annotations

import posixpath
import re

from .model import Integration, local_path


_IMPORT = re.compile(r"""(?m)^([ \t]*(?:\.?import[ \t]+|(?:import|export)\b[^'"\n]*?\bfrom[ \t]+))(["'])(?!/)([^"'\n:]+)\2""")
CODE = (".qml", ".js", ".mjs", ".py", ".sh", ".json", ".toml")
_COMMENT = re.compile(r"(?m)^[ \t]*(?://|\*|/\*|#).*$")
def links(integration: Integration, sources: dict) -> dict[tuple[str, str], str]:
    """(repo, upstream path) of each folder symlink at head -> the upstream path of the folder it names."""
    result = {}
    for upstream in integration.upstreams:
        source = sources[upstream.repo]
        files = source.files(source.head)
        for name, target in getattr(source, "links", {}).get(source.head, {}).items():
            path, to = upstream.item_path(name), upstream.item_path(target)
            if path and to and name in files and target not in files:
                result[upstream.repo, path] = to
    return result


def under(integration: Integration, sources: dict, repo: str, folder: str) -> list[str]:
    upstream = integration.upstream(repo)
    source = sources[repo]
    prefix = upstream.repo_path(folder) + "/"
    return [upstream.item_path(p) for p in source.files(source.head) if p.startswith(prefix)]


def link_is_covered(integration: Integration, sources: dict, repo: str, folder: str) -> bool:
    """A folder link needs no file of its own when the files behind it are mapped or all excluded."""
    keys = [integration.key(repo, p) for p in under(integration, sources, repo, folder)]
    return bool(keys) and (any(integration.target(k) for k in keys) or all(integration.excluded(k) is not None for k in keys))


def redirects(item, integration: Integration, sources: dict) -> dict[str, str]:
    """Port folder upstream reaches through a link -> the port folder of the link's target. Only where the port
    holds nothing at the link, so a folder Ryoku filled is left alone."""
    def place(repo: str, folder: str) -> str | None:
        target = integration.target(integration.key(repo, folder + "/probe.qml"))
        return posixpath.dirname(target) if target else None

    result = {}
    for (repo, path), to in links(integration, sources).items():
        here = integration.rule(integration.key(repo, path + "/probe.qml"))
        there = place(repo, to)
        if not here or not there or not any(integration.target(integration.key(repo, p)) for p in under(integration, sources, repo, to)):
            continue
        # the link itself may be excluded by name, so read its place from the rule
        folder = place(repo, path)
        if folder and folder != there and not local_path(item, folder).exists():
            result[folder] = there
    return result


def follow_links(folders: dict[str, str]):
    def rewrite(text: str, target: str) -> str | None:
        base = posixpath.dirname(target)

        def change(match: re.Match) -> str:
            path = posixpath.normpath(posixpath.join(base, match[3]))
            seen = set()
            while at := max((f for f in folders if f not in seen and (path == f or path.startswith(f + "/"))), key=len, default=None):
                seen.add(at)
                path = folders[at] + path[len(at):]
            if not seen:
                return match[0]
            link = posixpath.relpath(path, base or ".")
            return f"{match[1]}{match[2]}{link if link.startswith('.') else './' + link}{match[2]}"

        changed = _IMPORT.sub(change, text)
        return changed if changed != text else None

    return rewrite


def prepare(item, integration: Integration, sources: dict) -> list[tuple[str, set[str]]]:
    """Add this update's rewrites to the integration's transforms. Returns (how, files it rewrote) per rule."""
    applied = []

    def recorded(rewrite, how: str):
        files: set[str] = set()
        applied.append((how, files))

        def run(text: str, target: str) -> str:
            changed = rewrite(text, target)
            if changed is None:
                return text
            files.add(target)
            return changed

        return run

    integration.last.clear()
    if folders := redirects(item, integration, sources):
        integration.last.append(recorded(follow_links(folders), "imports through an upstream folder link point at the folder it names"))
    return applied


def unused_tests(new, others) -> set[str]:
    """The new files under a tests/ folder that no code of the item names. `others` are (path, text) of the rest;
    a comment or a document that mentions a test is not a use."""
    tests = {target for target in new if "tests" in target.split("/")[:-1]}
    for path, text in others if tests else ():
        if not (path.endswith(CODE) or posixpath.basename(path) == "qmldir"):
            continue
        text = _COMMENT.sub("", text)
        # a whole folder: imported, or named as the start of a computed path
        if re.search(r"""["'][^"'\n]*\btests/["']""", text):
            return set()
        for match in _IMPORT.finditer(text):
            folder = posixpath.normpath(posixpath.join(posixpath.dirname(path), match[3]))
            if "tests" in folder.split("/"):
                tests = {t for t in tests if not t.startswith(folder + "/")}
        tests = {t for t in tests if posixpath.basename(t) == "qmldir"
                 or posixpath.basename(t) not in text  # cheap first, for ports with thousands of files
                 or not re.search(rf"(?<![\w.-]){re.escape(posixpath.basename(t))}(?![\w-])", text)}
    return tests
