"""Overlaps in code where both texts have one right place: upstream added around Ryoku's lines, dropped a guard,
or edited only what Ryoku had taken out. Each takes the three texts of one place and returns (text, how) or None."""
from __future__ import annotations

import difflib
import re


NAME = re.compile(r"^(?:(?:default|required|readonly) )*(?:property [\w.<>]+ |function |signal )?([A-Za-z_][\w.]*)\s*[:(]")
GUARD = re.compile(r'typeof [\w.]+ !== "undefined" && ')


def around(ours: str, base: str, theirs: str) -> tuple[str, str] | None:
    """Upstream is the old lines with lines before or after them. Two inserts at one point have no order, so
    an empty base stays open, and so does a line Ryoku has already."""
    if not (base.strip() and ours.strip()):
        return None
    old, new = base.splitlines(keepends=True), theirs.splitlines(keepends=True)
    mine = {line.strip() for line in ours.splitlines()}
    for at in range(len(new) - len(old) + 1):
        if at not in (0, len(new) - len(old)) or new[at:at + len(old)] != old:
            continue
        before, after = "".join(new[:at]), "".join(new[at + len(old):])
        added = before + after
        if not added or any(line.strip() in mine for line in added.splitlines() if re.search(r"\w", line)):
            return None
        # A block upstream opens must close inside what it added, or Ryoku's lines land in it.
        if any(added.count(one) != added.count(other) for one, other in ("{}", "()", "[]")):
            return None
        return before + ours + after, "upstream only added lines beside the ones Ryoku changed; both are in"
    return None


def unguarded(ours: str, base: str, theirs: str) -> tuple[str, str] | None:
    if base != theirs and GUARD.sub("", base) == theirs:
        return ours, "upstream only dropped typeof guards; Ryoku's lines stay"
    return None


def gone(ours: str, base: str, theirs: str, port: set[str], alike) -> tuple[str, str] | None:
    """Every line upstream changed is nowhere in the port and nothing new came with it. A rewrite takes a line
    out too, so this needs Ryoku to have cut more lines than it wrote, and none like the old ones: `alike(a, b)`,
    or the same property or function, is a rewrite, whose upstream fix needs a person."""
    old, new = ([line.strip() for line in text.splitlines() if line.strip()] for text in (base, theirs))
    mine = [line.strip() for line in ours.splitlines() if re.search(r"\w", line)]
    changed = [row for row in difflib.SequenceMatcher(None, old, new, False).get_opcodes() if row[0] != "equal"]
    if not changed or len(mine) >= sum(1 for line in old if re.search(r"\w", line)):
        return None
    names = {found for line in mine for found in NAME.findall(line)}
    for _, start, end, first, last in changed:
        lines = [line for line in old[start:end] if re.search(r"\w", line)]
        if last - first > end - start or not lines or any(
                line in port or names.intersection(NAME.findall(line)) or any(alike(line, m) for m in mine) for line in lines):
            return None
    return ours, "upstream edited only lines that are gone from the port; Ryoku's text stays"
