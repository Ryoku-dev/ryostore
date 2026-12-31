from __future__ import annotations

from collections import Counter
from dataclasses import dataclass, field
import difflib
import hashlib
import json
from pathlib import Path
import posixpath
import re
import tomllib

from . import carry, causes, follow, hunks, jsonkeys, loads, moves
from ..imports import _COMMENTS
from .folders import _entry, broken, listings
from .gaps import adapter_gaps
from .model import (ADAPTERS, CONFLICTS, LOCK, UNCARRIED, WATCH_READERS, Integration, UpstreamError, json_bytes, load_conflicts, load_lock, load_uncarried,
                    local_path, lock_value)
from .needs import new_needs
from .shortcuts import OUTSIDE, describe, label, refresh, undecided
from .source import blob_id
from .transform import apply as transform


LEDGER = "data/keybindings.json"
LEDGER_NOTES = "data/KEYBINDINGS.md"
CARRY_DIFF = 400
CARRY_HAS = 20


@dataclass
class UpdatePlan:
    previous: str
    candidate: str
    revision: str
    disabled: bool = False
    pins: dict[str, str] = field(default_factory=dict)
    revisions: dict[str, str] = field(default_factory=dict)
    heads: dict[str, str] = field(default_factory=dict)
    writes: dict[str, bytes | None] = field(default_factory=dict)
    blockers: list[str] = field(default_factory=list)
    conflicts: list[dict] = field(default_factory=list)
    todo: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    adopted: list[str] = field(default_factory=list)
    new: list[str] = field(default_factory=list)
    changes: list[dict] = field(default_factory=list)
    commits: list[dict] = field(default_factory=list)
    binding_changes: list[dict] = field(default_factory=list)
    settled: list[dict] = field(default_factory=list)
    needs: list[dict] = field(default_factory=list)
    uncarried: list[str] = field(default_factory=list)
    media: dict = field(default_factory=dict)
    touched: dict[str, list[str]] = field(default_factory=dict)  # commit -> item paths it changed

    @property
    def advanced(self) -> bool:
        return any(self.revisions.get(repo) != pin for repo, pin in self.pins.items())


@dataclass
class Merge:
    """A merged file, or the `problem` that needs a person. `places` are overlaps still open: `content` holds
    Ryoku's text there and every other upstream change."""
    content: bytes | None = None
    problem: str | None = None
    places: list[dict] = field(default_factory=list)
    settled: list[dict] = field(default_factory=list)


def merge_bytes(base: bytes | None, ours: bytes | None, theirs: bytes | None, path: str = "") -> Merge:
    if ours == theirs or base == theirs:
        return Merge(ours)
    if base == ours:
        return Merge(theirs)
    if ours is None:
        return Merge(None, settled=[{"line": 0, "how": "upstream edited a file Ryoku had removed; it stays out"}])
    if theirs is None:
        return Merge(problem="upstream removed this file and Ryoku had edited it: drop it, or keep it as Ryoku's own")
    if base is None:
        return Merge(problem="upstream and Ryoku both added this file with different content")
    if any(b"\0" in content for content in (base, ours, theirs)):
        return Merge(problem="binary changes require review")
    try:
        content, places, settled = hunks.merge(base, ours, theirs, path)
    except ValueError as error:
        return Merge(problem=f"overlapping upstream and local edits ({error})")
    if path.endswith(".json") and (places or settled) and (keyed := jsonkeys.merge(base, ours, theirs)) is not None:
        return Merge(keyed, settled=[{"line": 0, "how": "both sides' keys are in, merged key by key"}])
    return Merge(content, None, places, settled)


def components(path: str) -> list[str]:
    result = [name for name in ("bar", "dock", "launcher", "desktop", "guide", "settings", "services") if name in path.lower()]
    return result or ["shared"]


def binding_path(path: str) -> bool:
    return any(term in path.lower() for term in ("keybind", "shortcuts", "/bindings/")) and not path.endswith(".md")


def notice_path(path: str) -> bool:
    return path.rsplit("/", 1)[-1].upper().split(".")[0] in ("LICENSE", "COPYING", "NOTICE")


def _said(data: bytes) -> set[bytes]:
    """The lines that say something: no braces, comments or imports, spacing aside."""
    return {b" ".join(line.split()) for line in data.splitlines()
            if len(line.strip()) >= 8 and not line.lstrip().startswith((b"#", b"//", b"--", b"import "))}


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


# what a person sees or hears in a shell, apart from its code: pictures, films, sounds, fonts, colour themes and presets
_MEDIA = re.compile(r"\.(png|jpe?g|webp|gif|svg|avif|bmp|ico|mp4|webm|ogg|oga|opus|wav|mp3|flac|ttf|otf|woff2?)$"
                    r"|(^|/)(themes?|colou?r_?schemes?|schemes|presets)/.*\.(json|toml|ya?ml|conf|theme|colors|txt)$", re.I)


class _Planner:
    def __init__(self, item: Path, integration: Integration, result: UpdatePlan, sources: dict, held: dict[str, str]):
        self.held = held
        self.item, self.integration, self.result, self.sources = item, integration, result, sources
        self.lock = load_lock(item)
        self.original_lock = json.dumps(self.lock, sort_keys=True)
        self.listed = load_conflicts(item)
        self.previous_conflicts = causes.unfold(self.listed)
        ledger = local_path(item, LEDGER)
        self.ledger = json.loads(ledger.read_text()) if ledger.exists() else None
        self.original_ledger = self.ledger
        self.incoming: dict[str, tuple[list[str], bytes | None]] = {}
        self.refused: dict[str, bytes] = {}
        self.claimed: dict[str, str] = {}
        toml = local_path(item, "item.toml")
        self.modules = tomllib.loads(toml.read_text()).get("shell", {}).get("modules", []) if toml.is_file() else []
        self.resolved: set[str] = set()
        self.carried_qmldirs: dict[str, tuple] = {}
        self.candidates: dict[str, tuple] = {}
        self.unasked = load_uncarried(item)  # left out earlier because nothing named them
        self.still_unasked = set(self.unasked)
        self.adapter_news: list[str] = []  # the lines upstream added to files Ryoku already owns
        self.by_path = {(row["upstream"], row["path"]): target for target, row in self.lock.items()}
        self.pins = {u.repo: u.revision for u in integration.upstreams}
        self.links = follow.links(integration, sources)
        self.before = self.owners(lambda source, upstream: upstream.revision)
        self.before.update({target: (row["upstream"], row["path"]) for target, row in self.lock.items()})
        self.after = self.owners(lambda source, upstream: source.head)

    def owners(self, revision) -> dict[str, tuple[str, str]]:
        """Port file -> the upstream (repo, path) that maps onto it in each upstream's tree at `revision`."""
        result = {}
        for upstream in self.integration.upstreams:
            source = self.sources[upstream.repo]
            for repo_path, (mode, _) in source.files(revision(source, upstream)).items():
                path = upstream.item_path(repo_path)
                target = self.locate(upstream.repo, path) if path and mode in ("100644", "100755") else None
                if target:
                    result.setdefault(target, (upstream.repo, path))
        return result

    def base_of(self, repo: str, status: str, old: str, target_old: str | None, target: str | None) -> tuple[str, str, str] | None:
        """(repo, revision, path) the port file was derived from: its lock entry, else the same upstream path at the
        pin, else, for a path new to the port, whichever upstream file mapped onto that port file at the pins."""
        entry = self.lock.get(target_old or target or "")
        if entry:
            return entry["upstream"], entry["since"], entry["path"]
        if status != "A" and target_old is not None:
            return repo, self.pins[repo], old
        owner = self.before.get(target or "")
        return (owner[0], self.pins[owner[0]], owner[1]) if owner else None

    def read_base(self, ref) -> bytes | None:
        if ref is None:
            return None
        repo, revision, path = ref
        return self.sources[repo].read(revision, self.integration.upstream(repo).repo_path(path))

    def conflict(self, key: str, target: str | None, reason: str, kind: str = "other", **details) -> None:
        self.result.conflicts.append({"path": key, "target": target, "reason": reason, "kind": kind, **details})

    def locate(self, repo: str, path: str) -> str | None:
        key = self.integration.key(repo, path)
        if self.integration.excluded(key) is not None:
            return None
        return self.by_path.get((repo, path)) or self.integration.target(key)

    def relevant(self, repo: str, old: str, new: str) -> bool:
        """Mapped files and shortcut sources are read; everything else is listed without fetching it."""
        keys = {self.integration.key(repo, old), self.integration.key(repo, new)}
        return bool(self.locate(repo, old) or self.locate(repo, new)) or binding_path(old) or binding_path(new) or any(
            self.integration.binding_source(key) for key in keys) or (
            self.ledger is not None and any(s.get("path") in keys for s in self.ledger["sources"]))

    def bindings(self, row: dict, key_old: str, key_new: str, base: bytes | None, theirs: bytes | None) -> None:
        """Report changed shortcut definitions, and keep the ledger's record of a source the port does not merge."""
        from ..keybindings import binding_inventory
        before, after = binding_inventory(key_old, base or b""), binding_inventory(key_new, theirs or b"")
        if base == theirs and key_old == key_new or not before and not after:
            return
        self.result.binding_changes.append(row)
        row["previousInventory"], row["incomingInventory"] = before, after
        target = row["local"]
        if self.ledger is None or (target and not self.integration.adapter(target)):
            return
        if self.integration.binding_source(key_new) or any(s["path"] in (key_old, key_new) for s in self.ledger["sources"]):
            if key_old != key_new:
                self.ledger = refresh(self.ledger, key_old, None)
            self.ledger = refresh(self.ledger, key_new, theirs, [key_old], None if target else ("excluded", OUTSIDE))

    def shortcuts(self) -> None:
        """Read the ledger again for every merged file. A name nobody has decided on is one conflict for the whole
        update: the merged file is right either way, and what is missing is a line in the ledger."""
        from ..keybindings import binding_inventory, needs_decision
        waiting = []
        for target, data in sorted(self.result.writes.items()):
            if not target.endswith((".qml", ".js", ".mjs")):
                continue
            keys, theirs = self.incoming.get(target, ([], None))
            if self.ledger is None:
                path = local_path(self.item, target)
                shipped = {label(row) for row in binding_inventory(target, path.read_bytes() if path.is_file() else b"")}
                waiting += [describe(row) for row in binding_inventory(target, data or b"")
                            if needs_decision(target, row["definition"]) and label(row) not in shipped]
                continue
            listed = {source["path"] for source in self.ledger["sources"]}
            if data is None and target not in listed or data is not None and not binding_inventory(target, data) and target not in listed:
                continue
            self.ledger = refresh(self.ledger, target, data, keys)
            for key in {k for k in keys if k in listed and k != target}:
                self.ledger = refresh(self.ledger, key, theirs if key == keys[-1] else None, (), ("excluded", f"Decided under {target}."))
        if self.ledger is not None:
            waiting = undecided(self.ledger)
        self.result.conflicts = [c for c in self.result.conflicts if c["target"] != LEDGER]
        self.previous_conflicts = [c for c in self.previous_conflicts if c.get("target") != LEDGER]
        if waiting:
            self.conflict(LEDGER, LEDGER, f"{len(waiting)} new global shortcut or IPC name(s) need a decision", "shortcut", items=waiting)

    def upstream(self, upstream, source) -> None:
        result, integration = self.result, self.integration
        result.heads[upstream.repo] = source.head
        if not source.ancestor(upstream.revision, source.head):
            result.blockers.append(f"{upstream.repo}: upstream history was rewritten or diverged from the pin")
            return
        if upstream.revision == source.head:
            return
        result.commits += source.commits(upstream.revision, source.head)
        for sha, files in source.touched(upstream.revision, source.head).items():
            result.touched[sha] = [integration.key(upstream.repo, path) if (path := upstream.item_path(name)) else name for name in files]
        changes = []
        for change in source.changes(upstream.revision, source.head):
            status, old, new = change["status"], upstream.item_path(change["old"]), upstream.item_path(change["new"])
            if old is None and new is None:
                continue
            if status.startswith("C") or old is None:
                status, old = "A", new
            elif new is None:
                status, new = "D", old
            changes.append((status, old, new))
        reads: dict[tuple[str, str], set[str]] = {}
        for status, old, new in changes:
            if not self.relevant(upstream.repo, old, new):
                continue
            target_old = self.locate(upstream.repo, old)
            ref = self.base_of(upstream.repo, status, old, target_old, self.locate(upstream.repo, new))
            if ref:
                reads.setdefault(ref[:2], set()).add(self.integration.upstream(ref[0]).repo_path(ref[2]))
            if status != "D":
                reads.setdefault((upstream.repo, source.head), set()).add(upstream.repo_path(new))
        missing = self.missing(upstream)
        reads.setdefault((upstream.repo, source.head), set()).update(upstream.repo_path(path) for path, _ in missing)
        for (repo, revision), paths in reads.items():
            self.sources[repo].prefetch(revision, paths)
        self.step = changes
        for status, old, new in changes:
            self.change(upstream, source, status, old, new)
        for path, target in missing:
            self.materialise(upstream, source, path, target)
        result.revisions[upstream.repo] = source.head

    def missing(self, upstream) -> list[tuple[str, str]]:
        """Mapped upstream files the port has never shipped (no lock entry, no local file): a new rule or a
        dropped exclusion adopts them even when upstream did not touch them."""
        return [(path, target) for target, (repo, path) in sorted(self.after.items()) if repo == upstream.repo
                and target not in self.lock and not self.integration.adapter(target) and not local_path(self.item, target).exists()]

    def materialise(self, upstream, source, path: str, target: str) -> None:
        key = self.integration.key(upstream.repo, path)
        if target in self.claimed or target in self.result.writes:
            return
        self.claimed[target] = key
        try:
            theirs = source.read(source.head, upstream.repo_path(path))
        except UpstreamError as error:
            self.conflict(key, target, str(error), "source")
            return
        if theirs is None:
            return
        from ..keybindings import reserved_registrations
        row = {"status": "A", "old": key, "new": key, "local": target, "components": components(target), "disposition": "adopted"}
        self.result.changes.append(row)
        transforms = self.integration.transforms(key)
        merged = transform(transforms, target, theirs)
        self.bindings(row, key, key, None, theirs)
        problem = self.held.get(target)
        if problem:
            self.refused[target] = theirs
        if not problem and (chords := reserved_registrations(target, merged)):
            problem = "item must not register Ryoku platform chords " + ", ".join(chords)
        if problem:
            row["disposition"] = "conflict"
            self.conflict(key, target, kind="store", **causes.split(problem))
            return
        self.incoming[target] = ([key], theirs)
        self.result.writes[target] = merged
        self.result.adopted.append(target)
        self.record(None, target, upstream, source, path, theirs, transforms)

    def change(self, upstream, source, status: str, old: str, new: str) -> None:
        result, integration, repo = self.result, self.integration, upstream.repo
        key_old, key_new = integration.key(repo, old), integration.key(repo, new)
        renamed = status.startswith("R")
        target_old = self.locate(repo, old)
        target = self.locate(repo, new) if renamed else target_old
        if renamed and target is None and target_old and integration.excluded(key_new) is None:
            target = target_old
        row = {"status": status, "old": key_old, "new": key_new, "local": target, "components": components(target or new), "disposition": "outside port"}
        result.changes.append(row)
        if notice_path(new):
            self.conflict(key_new, None, "upstream licence/notice changed; review and preserve credit", "licence")
        mapped = target is not None
        if not self.relevant(repo, old, new):
            reason = integration.excluded(key_new) or integration.excluded(key_old)
            if reason:
                row["disposition"] = "excluded: " + reason
            return
        ref = self.base_of(repo, status, old, target_old, target)
        try:
            base = self.read_base(ref)
            theirs = source.read(source.head, upstream.repo_path(new)) if status != "D" else None
        except UpstreamError as error:
            folder = self.links.get((repo, new))
            if folder and follow.link_is_covered(integration, self.sources, repo, folder):
                row["disposition"] = "folder link followed"
                if mapped:
                    result.settled.append({"file": target, "line": 0, "how": "upstream's folder link; the files behind it are mapped or excluded"})
                    self.resolved.add(target)
                return
            if mapped:
                row["disposition"] = "manual review"
                self.conflict(key_new, target, str(error), "link" if self.link(repo, new) else "source")
            return
        self.bindings(row, key_old, key_new, base, theirs)
        held = self.held.get(target or "") or self.held.get(target_old or "")
        if not mapped:
            reason = integration.excluded(key_new) or integration.excluded(key_old)
            if reason:
                row["disposition"] = "excluded: " + reason
            return
        owner = self.after.get(target)
        if theirs is None and owner and owner != (repo, new):
            row["disposition"] = "moved to " + integration.key(*owner)
            self.keep(target_old, ref, base)
            return
        adapter = integration.adapter(target)
        if adapter:
            row["disposition"] = "Ryoku adapter"
            if base != theirs:
                seen = (target_old, target, upstream, source, new, theirs, integration.transforms(key_new))
                is_qmldir = target.endswith("qmldir")
                unasked = target in self.unasked or target_old in self.unasked
                if ((unasked or status == "A" and ref is None) and not is_qmldir and "*" in adapter["target"]
                        and not local_path(self.item, target).exists() and not local_path(self.item, f"{ADAPTERS}/{target}").exists()):
                    if theirs is not None:  # else upstream removed a file the port never had
                        self.candidates[target] = (key_new, None, theirs, row)
                    return
                if theirs is not None and not is_qmldir:
                    old_lines = set((base or b"").splitlines())
                    self.adapter_news.append(b"\n".join(line for line in theirs.splitlines() if line not in old_lines).decode(errors="replace"))
                if is_qmldir and theirs is not None:
                    self.carried_qmldirs[target] = (key_new, ref, base, seen)
                elif not self.already_carried(base, seen):
                    self.adapter_carry(target, key_new, ref, base, theirs)
                return
            if owner in (None, (repo, new)):
                self.record(target_old, target, upstream, source, new, theirs, integration.transforms(key_new))
            return
        if self.claimed.setdefault(target, key_new) != key_new:
            row["disposition"] = "conflict"
            self.conflict(key_new, target, f"also mapped from {self.claimed[target]}", "source")
            return
        path_old = local_path(self.item, target_old) if target_old else None
        path = local_path(self.item, target)
        for candidate in (path_old, path):
            if candidate is not None and candidate.exists() and not candidate.is_file():
                raise UpstreamError(f"Not a regular local source file: {target}")
        if target != target_old and path.exists():
            row["disposition"] = "conflict"
            self.conflict(key_new, target, f"upstream file would replace the existing local file {target}", "source")
            self.keep(target_old, ref, base)
            return
        transforms = integration.transforms(key_new)
        ours = path_old.read_bytes() if path_old is not None and path_old.exists() else None
        shipped = base
        if ours is None and target_old not in self.lock:
            base = None  # never shipped, so there is nothing of Ryoku's to merge with
        incoming = transform(transforms, target, theirs)
        was = transform(transforms, target_old or target, base)
        mine = ours
        if ours is not None and was is not None and target_old and target != target_old:
            mine = moves.rebase_imports(ours, was, target_old, target, lambda place: local_path(self.item, place).exists())
        merge = merge_bytes(was, mine, incoming, target)
        if held:
            self.refused[target] = theirs or b""
            row["disposition"] = "conflict"
            # the file keeps its old text, so upstream's change is still to be merged: say so, with the overlaps
            lost = {}
            if mine is not None and (merge.places or merge.problem or merge.content != mine):
                lost = {"unmerged": True, **({"places": merge.places} if merge.places else {})}
            self.conflict(key_new, target_old or target, kind="store", **causes.split(held), **lost)
            self.keep(target_old, ref, shipped)
            return
        merged, problem = merge.content, merge.problem
        mixed = bool(ours and merged and merged not in (mine, incoming))
        if merge.places and target != target_old:
            problem = f"{len(merge.places)} overlapping edit(s) in a file upstream also moved to {target}"
        elif mixed and not hunks.fits(target, mine, merged):
            problem = f"{len(merge.places)} overlapping edit(s), and the rest does not fit without them, so the file is as Ryoku had it"
        elif mixed and (twice := loads.repeats(target, merged, mine, incoming)):
            problem = f"the merge declares {', '.join(twice[:3])} twice, so the file would not load and is as Ryoku had it"
        if problem:
            row["disposition"] = "conflict"
            self.conflict(key_new, target_old or target, problem, "removed" if theirs is None else "merge", **({"kept": merge.places} if merge.places else {}))
            self.keep(target_old, ref, base)
            return
        from ..keybindings import reserved_registrations
        if merged is not None and (chords := reserved_registrations(target, merged)):
            row["disposition"] = "conflict"
            self.conflict(key_new, target, "item must not register Ryoku platform chords " + ", ".join(chords), "store")
            self.keep(target_old, ref, base)
            return
        if theirs is None and merged is None and ours is not None and (home := self.new_home(upstream, source, old, base)):
            row["disposition"] = "conflict"
            self.conflict(key_new, target, f"upstream removed this file and its values are now in {home}", "moved")
            self.keep(target_old, ref, base)
            return
        result.settled += [{"file": target, **settled} for settled in merge.settled]
        self.incoming[target] = ([k for k in dict.fromkeys((target_old, key_old, key_new)) if k], theirs)
        if target_old and target != target_old and ours is not None:
            result.writes[target_old] = None
        if merged != ours or target != target_old:
            result.writes[target] = merged
        if merge.places:
            row["disposition"] = f"merged but for {len(merge.places)} place(s)"
            self.conflict(key_new, target, f"{len(merge.places)} place(s) where both sides changed the same lines", "merge", places=merge.places)
            self.keep(target_old, ref, base)
            return
        if ours is None and merged is None:
            row["disposition"] = "stays out of the port"
        elif base is None and ours is None:
            row["disposition"] = "adopted"
            result.adopted.append(target)
        elif merged is None:
            row["disposition"] = "deleted upstream"
        else:
            row["disposition"] = "merged; local changes preserved"
        self.resolved.update({target, target_old or target})
        self.record(target_old, target, upstream, source, new, theirs, transforms)

    def new_home(self, upstream, source, old: str, base: bytes | None) -> str | None:
        """The file beside a removed one that upstream added or changed and that holds half of what it said."""
        said = _said(base or b"")
        for status, _, new in self.step:
            if status != "D" and len(said) >= 4 and new.rpartition("/")[0] == old.rpartition("/")[0]:
                if len(said & _said(source.read(source.head, upstream.repo_path(new)) or b"")) * 2 >= len(said):
                    return new
        return None

    def listed_before(self, target: str) -> bool:
        """An earlier carry row may hold changes older than this run's base, so only a person closes it."""
        return any(row.get("target") == target for row in self.previous_conflicts)

    def settle(self, seen: tuple, how: str) -> None:
        """List an adapter's change as settled and move its merge base on."""
        self.result.settled.append({"file": seen[1], "line": 0, "how": how})
        self.record(*seen)

    def already_carried(self, base, seen) -> bool:
        """Ryoku's copy already holds upstream's change. A copy equal to upstream stays listed: it could be merged."""
        _, target, _, _, _, theirs, transforms = seen
        path = local_path(self.item, target)
        if theirs is None or self.listed_before(target) or not path.is_file():
            return False
        ours, new = path.read_bytes(), transform(transforms, target, theirs)
        old = None if base is None else transform(transforms, target, base)
        if ours == new or not carry.applied(old, new, ours):
            return False
        self.settle(seen, "the Ryoku adapter already has upstream's change")
        return True

    def present(self, path: str) -> bool:
        """Whether the port holds `path` once this update is written."""
        return self.result.writes[path] is not None if path in self.result.writes else (self.item / path).is_file()

    def current(self, path: str) -> str | None:
        if not self.present(path):
            return None
        data = self.result.writes.get(path)
        return (data if data is not None else local_path(self.item, path).read_bytes()).decode()

    def qmldirs(self) -> None:
        """Upstream's new `qmldir` lines for files the port holds. Runs after the bot's own upkeep of those files."""
        for target, (key, ref, base, seen) in sorted(self.carried_qmldirs.items()):
            _, _, upstream, _, new, theirs, transforms = seen
            folder, there = posixpath.dirname(target), posixpath.dirname(new)

            def excluded(file, upstream=upstream, folder=folder, there=there):
                path = posixpath.normpath(posixpath.join(there, posixpath.relpath(file, folder or ".")))
                return not self.present(file) and self.integration.excluded(self.integration.key(upstream.repo, path)) is not None

            ours = self.current(target)
            done = carry.qmldir(None if base is None else transform(transforms, target, base), transform(transforms, target, theirs),
                                ours, folder, self.present, excluded)
            if done and done[0] != ours:
                self.result.writes[target] = done[0].encode()
            if not done or done[3] or self.listed_before(target):
                self.adapter_carry(target, key, ref, base, theirs)
                if done and done[1]:
                    self.result.settled.append({"file": target, "line": 0, "how": "upstream's new qmldir lines for files the port has were added; the rest is listed"})
                continue
            left = f"; left out with their excluded files: {', '.join(carry.type_name(line) for line in done[2])}" if done[2] else ""
            self.settle(seen, "the qmldir has upstream's new lines" + left)

    def uncarried(self) -> None:
        """A new file in a folder Ryoku owns, that nothing Ryoku has or gets would load, is listed and not asked about.
        It is remembered, so a later change that starts naming it gets it asked about."""
        for target in sorted(self.unasked - set(self.candidates)):
            owner = self.after.get(target)
            if not owner or not self.integration.adapter(target) or local_path(self.item, target).exists():
                continue
            source = self.sources[owner[0]]
            theirs = source.read(source.head, self.integration.upstream(owner[0]).repo_path(owner[1]))
            if theirs is not None:
                self.candidates[target] = (self.integration.key(*owner), None, theirs, {})
        self.still_unasked = set()
        if not self.candidates:
            return
        texts = [path.read_text(errors="replace") for path in self.item.rglob("*") if path.is_file() and not path.is_symlink()
                 and path.stat().st_size < 1 << 20 and "data/upstream" not in path.as_posix()]
        texts += [data.decode(errors="replace") for data in list(self.result.writes.values()) + list(self.refused.values()) if data]
        texts += self.adapter_news
        for row in self.result.conflicts:
            texts += [place["upstream"] for place in row.get("places", []) + row.get("kept", [])]
        skipped = carry.unnamed({target: found[2] for target, found in self.candidates.items()}, texts)
        for target, (key, base, theirs, row) in sorted(self.candidates.items()):
            if target in skipped:
                row["disposition"] = "not carried"
                self.still_unasked.add(target)
                if target not in self.unasked:
                    self.result.uncarried.append(target)
            else:
                self.adapter_carry(target, key, None, base, theirs)

    def adapter_carry(self, target, key, ref, base, theirs) -> None:
        """Upstream changed a file's text while Ryoku owns the port copy: list the change every run until a
        person runs resolve, and say which of the added lines the adapter already has."""
        lines = lambda data: (data or b"").decode(errors="replace").splitlines()
        diff = [line for line in difflib.unified_diff(lines(base), lines(theirs), lineterm="", n=3)][2:]
        added = [line[1:].strip().rstrip(",") for line in diff if line.startswith("+") and not line.startswith("+++")]
        path = local_path(self.item, target)
        ours = self.current(target) if target.endswith("qmldir") else path.read_bytes().decode(errors="replace") if path.is_file() else None
        ours = ours or ""
        has = [line for line in added if line and line in ours]
        merged = theirs is not None and transform(self.integration.transforms(key), target, theirs) == (path.read_bytes() if path.is_file() else None)
        note = (f"upstream changed the source of Ryoku adapter {target} since {ref[1][:12] if ref else 'the first look'}: "
                f"{_count(len(added), 'line')} added, {_count(sum(1 for line in diff if line.startswith('-') and not line.startswith('---')), 'line')} removed; "
                f"the adapter already has {len(has)} of the added lines")
        if merged:
            note += "; its text equals upstream's after transforms, so it could be a merged file"
        details = {"since": ref[1] if ref else "", "diff": diff[:CARRY_DIFF], "has": has[:CARRY_HAS], "added": len(added)}
        if len(diff) > CARRY_DIFF:
            details["diffMore"] = len(diff) - CARRY_DIFF
        self.conflict(key, target, note, "carry", **details)

    def record(self, target_old, target, upstream, source, new, theirs, transforms) -> None:
        if target_old:
            self.lock.pop(target_old, None)
        if theirs is None:
            self.lock.pop(target, None)
            return
        oid = source.files(source.head)[upstream.repo_path(new)][1]
        self.lock[target] = {"upstream": upstream.repo, "path": new, "since": source.head, "blob": oid,
                             "sha256": sha256(theirs), "transformed": sha256(transform(transforms, target, theirs))}

    def link(self, repo: str, path: str) -> str | None:
        """The folder a mapped upstream link names."""
        source = self.sources[repo]
        return getattr(source, "links", {}).get(source.head, {}).get(self.integration.upstream(repo).repo_path(path))

    def media(self) -> None:
        """How many pictures, sounds, fonts and themes the maker has, how many the item has, and each new one it
        does not have, with why. None is left out without a line."""
        have = {blob_id(data) for data in self.result.writes.values() if data is not None}
        have |= {blob_id(path.read_bytes()) for path in self.item.rglob("*") if path.is_file() and not path.is_symlink()}
        theirs = here = 0
        left = []
        for upstream in self.integration.upstreams:
            source = self.sources[upstream.repo]
            old = {oid for _, oid in source.files(upstream.revision).values()}
            for path, (_, oid) in sorted(source.files(source.head).items()):
                if not _MEDIA.search(path):
                    continue
                theirs += 1
                inside = upstream.item_path(path)
                key = self.integration.key(upstream.repo, path if inside is None else inside)
                target = inside and self.locate(upstream.repo, inside)
                # by content, so a copy under another name counts; by place, so Ryoku's edited copy does
                if oid in have or target and (self.result.writes[target] is not None if target in self.result.writes
                                              else local_path(self.item, target).exists()):
                    here += 1
                elif oid not in old:
                    left.append(f"{key}: {self.integration.excluded(key) or 'no place in the port yet'}")
        self.result.media = {"theirs": theirs, "here": here, "left": left}

    def owned_listings(self) -> dict[str, bytes]:
        """Upstream's text, as the port would read it, of each `qmldir` Ryoku keeps."""
        owned = {target: owner for target, owner in self.after.items() if target.endswith("qmldir") and self.integration.adapter(target)}
        for upstream in self.integration.upstreams:
            source = self.sources[upstream.repo]
            source.prefetch(source.head, {upstream.repo_path(p) for r, p in owned.values() if r == upstream.repo})
        result = {}
        for target, (repo, path) in owned.items():
            source = self.sources[repo]
            data = source.read(source.head, self.integration.upstream(repo).repo_path(path))
            result[target] = transform(self.integration.transforms(self.integration.key(repo, path)), target, data) or b""
        return result

    def tests(self) -> None:
        """New files under a tests/ folder that nothing names stay out of the port."""
        result = self.result
        new = {row["local"]: row for row in result.changes if row.get("local") and "tests" in row["local"].split("/")[:-1]
               and not local_path(self.item, row["local"]).exists()}
        if not new:
            return
        def texts():
            for path, data in (self.refused | result.writes).items():
                if data is not None and "tests" not in path.split("/")[:-1]:
                    yield path, data.decode(errors="replace")
            for path in (p for root in ("qml", "data", "bin", "tests") for p in sorted((self.item / root).rglob("*"))):
                name = path.relative_to(self.item).as_posix()
                # only what could name a test is read; the item's own tests/ counts, tests folders inside the port do not
                if (name not in result.writes and not name.startswith("data/upstream/") and "tests" not in name.split("/")[1:-1]
                        and (name.endswith(follow.CODE) or path.name == "qmldir") and path.is_file()):
                    yield name, path.read_text(errors="replace")
            if (self.item / "item.toml").is_file():
                yield "item.toml", local_path(self.item, "item.toml").read_text()

        out = follow.unused_tests(new, texts())
        for target in sorted(out):
            for store in (result.writes, self.refused, self.lock, self.incoming):
                store.pop(target, None)
            new[target]["disposition"] = "excluded: a test file nothing refers to"
            result.settled.append({"file": target, "line": 0, "how": "upstream's test file, which nothing in the item refers to, stays out"})
        result.adopted = [t for t in result.adopted if t not in out]
        result.conflicts = [c for c in result.conflicts if c["target"] not in out]
        self.resolved.update(out)

    def drops(self) -> None:
        """A file upstream removed goes too when Ryoku's copy changed nothing of substance and nothing names it."""
        rows = {}
        for row in self.result.conflicts:
            entry = self.lock.get(row["target"] or "")
            if row["kind"] != "removed" or not entry:
                continue
            path = local_path(self.item, row["target"])
            base = self.read_base((entry["upstream"], entry["since"], entry["path"]))
            if path.is_file() and base is not None and moves.cosmetic(transform(self.integration.transforms(row["path"]), row["target"], base), path.read_bytes()):
                rows[row["target"]] = row
        if not rows:
            return
        gone = moves.unused(self.item, set(rows), self.result.writes)
        if not gone:
            return
        for target in sorted(gone):
            self.result.writes[target] = None
            self.lock.pop(target)
            self.resolved.add(target)
            self.incoming[target] = ([target, rows[target]["path"]], None)
            self.result.conflicts.remove(rows[target])
            self.result.settled.append({"file": target, "line": 0, "how": "upstream removed it, nothing uses it and Ryoku had only changed imports or spelling; it is gone"})
        for change in self.result.changes:
            if change["local"] in gone:
                change["disposition"] = "deleted upstream"
        # listings() rewrites only Ryoku's own qmldir files, so the others lose the line here.
        for found in sorted((self.item / "qml").rglob("qmldir")):
            name = found.relative_to(self.item).as_posix()
            if self.integration.adapter(name):
                continue
            text = (self.result.writes.get(name) or found.read_bytes()).decode()
            kept = "".join(line for line in text.splitlines(keepends=True) if _entry(line, name.rsplit("/", 1)[0]) not in gone)
            if kept != text:
                self.result.writes[name] = kept.encode()

    def folders(self) -> None:
        """Ryoku's `qmldir` files follow the types that came, moved and went; a file that lost one is a conflict."""
        self.result.writes.update(listings(self.item, self.result.writes, lambda path: bool(self.integration.adapter(path)), self.owned_listings))
        self.qmldirs()
        for path, name, place in broken(self.item, self.result.writes, self.modules):
            said = f"uses {name}, which upstream {'moved to ' + place if place else 'removed'}"
            if row := self.waiting_row(path, name):
                row.setdefault("also", []).append(f"its old copy {said}, so it is broken until this is done")
                continue
            self.conflict(path, path, said, "broken")

    def waiting_row(self, path: str, name: str) -> dict | None:
        """The row of a held or removed file whose update no longer names the type, so it needs no row of its own."""
        held = path in self.refused
        theirs = self.refused[path].decode(errors="replace") if held else ""
        if re.search(rf"\b{re.escape(name)}\b", _COMMENTS.sub("", theirs)):
            return None
        return next((row for row in self.result.conflicts if row["target"] == path and (held or row["kind"] == "removed")), None)

    def keep(self, target, ref, base) -> None:
        """A conflicted or moved file keeps its old content, so its merge base stays where it was."""
        if not target or ref is None or base is None or target in self.lock:
            return
        repo, revision, path = ref
        oid = self.sources[repo].files(revision)[self.integration.upstream(repo).repo_path(path)][1]
        self.lock[target] = {"upstream": repo, "path": path, "since": revision, "blob": oid, "sha256": sha256(base)}

    def adapters(self) -> None:
        folder = local_path(self.item, ADAPTERS)
        if not folder.is_dir():
            return
        for overlay in sorted(p for p in folder.rglob("*") if p.is_file() or p.is_symlink()):
            relative = overlay.relative_to(folder).as_posix()
            local_path(folder, relative)
            if not self.integration.adapter(relative):
                self.result.warnings.append(f"{ADAPTERS}/{relative} is not listed in the integration's adapters")
                continue
            data = overlay.read_bytes()
            target = local_path(self.item, relative)
            if not target.is_file() or target.read_bytes() != data:
                self.result.writes[relative] = data

    def needs(self) -> None:
        """Everything that arrives, also what still waits for a person: merged files, open places, refused files."""
        incoming = {path: [data.decode(errors="replace")] for path, data in (self.result.writes | self.refused).items() if data}
        for row in self.result.conflicts:
            incoming.setdefault(row["target"] or "", []).extend(place["upstream"] for place in row.get("places", []) + row.get("kept", []))
        self.result.needs = new_needs(self.item, incoming, self.modules)

    def adapter_gaps(self) -> None:
        """Merged files that start using something upstream has in a file Ryoku keeps different and that file lacks."""
        def text(data: bytes | None) -> str:
            return (data or b"").decode(errors="replace")

        def local(target: str) -> bytes | None:
            path = local_path(self.item, target)
            return path.read_bytes() if path.is_file() else None

        files = {target: (text(local(target)), text(data)) for target, data in self.result.writes.items()
                 if data is not None and target.endswith((".qml", ".js", ".mjs"))}
        # a type name two files share could mean either, so only adapters are trusted by name then
        names = Counter(target.rsplit("/", 1)[-1] for target in self.after)
        mentioned = {word for _, after in files.values() for word in re.findall(r"\w+", after)}
        owners = {target: owner for target, owner in self.after.items() if target.endswith(".qml") and (
            self.integration.adapter(target) or (names[target.rsplit("/", 1)[-1]] == 1 and local_path(self.item, target).is_file()
                                                 and target.rsplit("/", 1)[-1][:-4] in mentioned))}
        if not files or not owners:
            return
        for upstream in self.integration.upstreams:
            self.sources[upstream.repo].prefetch(self.sources[upstream.repo].head, {upstream.repo_path(p) for r, p in owners.values() if r == upstream.repo})
        kept, own = {}, {target for target in owners if self.integration.adapter(target)}
        for target, (repo, path) in owners.items():
            ours = self.result.writes.get(target) or local(target)
            try:
                theirs = self.sources[repo].read(self.sources[repo].head, self.integration.upstream(repo).repo_path(path))
            except UpstreamError:
                continue
            if ours is not None and theirs is not None and ours != theirs:
                kept[target] = (text(ours), text(theirs))
        for target, members in sorted(adapter_gaps(kept, files, own).items()):
            who = "the Ryoku adapter" if target in own else "Ryoku's copy"
            self.conflict(self.integration.key(*self.after[target]), target, f"{who} lacks {len(members)} member(s) that merged files now use", "adapter",
                          items=[f"{member} (used by {', '.join(sorted(paths)[:3])}{' and more' if len(paths) > 3 else ''})" for member, paths in sorted(members.items())])

    def watches(self) -> None:
        """Upstream's watch lists against the ledgers the item keeps: one conflict per watch for names without a
        row, warnings for rows upstream no longer has. The scans read upstream text at head; nothing runs."""
        entries = self.integration.raw.get("watch", [])
        if not entries:
            return
        from . import watchers
        self.result.conflicts = [c for c in self.result.conflicts if c.get("kind") not in WATCH_READERS]
        self.previous_conflicts = [c for c in self.previous_conflicts if c.get("kind") not in WATCH_READERS]
        mapped = sorted(set(self.after.values()))
        for entry in entries:
            reader = entry["watch"]
            found, warns = (watchers.scan_options(self.integration, self.sources, self.item) if reader == "inir-options" else
                            watchers.scan_helper_verbs(self.integration, self.sources, self.item, mapped) if reader == "inir-helper-verbs" else
                            watchers.scan_folders(self.integration, self.sources, entry))
            for row in found:
                self.conflict(row["ledger"], None, row["reason"], reader, items=row["items"])
            self.result.warnings += warns

    def finish(self) -> None:
        result = self.result
        # A new row says how the file stands now, so it replaces the one an earlier update left.
        rows = {(row["path"], row.get("target")): row for row in self.previous_conflicts if row.get("target") not in self.resolved}
        rows |= {(row["path"], row["target"]): row for row in result.conflicts}
        conflicts = list(rows.values())
        result.conflicts = conflicts
        conflicts = result.conflicts = causes.fold(conflicts)
        if conflicts != self.listed:
            result.writes[CONFLICTS] = json_bytes({"schema": 1, "conflicts": conflicts}) if conflicts else None
        if self.still_unasked != self.unasked:
            result.writes[UNCARRIED] = json_bytes({"schema": 1, "files": sorted(self.still_unasked)}) if self.still_unasked else None
        if json.dumps(self.lock, sort_keys=True) != self.original_lock:
            result.writes[LOCK] = json_bytes(lock_value(self.lock))
        if self.ledger != self.original_ledger:
            from ..keybinding_review import render_ledger
            result.writes[LEDGER] = json_bytes(self.ledger)
            result.writes[LEDGER_NOTES] = render_ledger(self.ledger).encode()


def _count(n: int, one: str) -> str:
    return f"{n} {one if n == 1 else one + 's'}"


def plan_update(item: Path, integration: Integration, sources: dict, held: dict[str, str] | None = None) -> UpdatePlan:
    """Per-file merge of every upstream into the port. Conflicts keep the old local file and are listed;
    the pins advance regardless, unless an upstream's history was rewritten. `held` maps port files that must not
    change to the reason, which is listed as their conflict."""
    result = UpdatePlan(integration.revision, sources[integration.repository].head, integration.revision)
    result.pins = {u.repo: u.revision for u in integration.upstreams}
    result.revisions = dict(result.pins)
    if not integration.enabled:
        result.disabled = True
        result.blockers.append(integration.raw["reason"])
        return result
    moves = follow.prepare(item, integration, sources)
    planner = _Planner(item, integration, result, sources, held or {})
    for upstream in integration.upstreams:
        planner.upstream(upstream, sources[upstream.repo])
    planner.tests()
    result.settled += [{"file": file, "line": 0, "how": how} for how, files in moves for file in sorted(files)
                       if result.writes.get(file) is not None]
    planner.adapters()
    planner.drops()
    planner.folders()
    planner.uncarried()
    planner.shortcuts()
    planner.needs()
    planner.adapter_gaps()
    planner.media()
    planner.watches()
    planner.finish()
    result.revision = result.revisions[integration.repository]
    return result
