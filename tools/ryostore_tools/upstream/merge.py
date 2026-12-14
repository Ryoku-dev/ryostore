from __future__ import annotations

from dataclasses import dataclass, field
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

from .gaps import adapter_gaps
from .model import ADAPTERS, CONFLICTS, LOCK, Integration, UpstreamError, json_bytes, load_conflicts, load_lock, local_path, lock_value
from .transform import apply as transform


LEDGER = "data/keybindings.json"
LEDGER_NOTES = "data/KEYBINDINGS.md"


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

    @property
    def advanced(self) -> bool:
        return any(self.revisions.get(repo) != pin for repo, pin in self.pins.items())


def merge_bytes(base: bytes | None, ours: bytes | None, theirs: bytes | None) -> tuple[bytes | None, str | None]:
    if ours == theirs or base == theirs:
        return ours, None
    if base == ours:
        return theirs, None
    if base is None or ours is None or theirs is None:
        return None, "add/delete conflicts with local contribution"
    if any(b"\0" in content for content in (base, ours, theirs)):
        return None, "binary changes require review"
    with tempfile.TemporaryDirectory(prefix="ryoku-merge-") as directory:
        files = [Path(directory) / name for name in ("ours", "base", "upstream")]
        for path, content in zip(files, (ours, base, theirs)):
            path.write_bytes(content)
        result = subprocess.run(["git", "merge-file", "-p", *(str(p) for p in files)], capture_output=True)
    if result.returncode:
        return None, "overlapping upstream and local edits" if result.returncode > 0 else "merge failed"
    return result.stdout, None


def components(path: str) -> list[str]:
    result = [name for name in ("bar", "dock", "launcher", "desktop", "guide", "settings", "services") if name in path.lower()]
    return result or ["shared"]


def binding_path(path: str) -> bool:
    return any(term in path.lower() for term in ("keybind", "shortcuts", "/bindings/")) and not path.endswith(".md")


def notice_path(path: str) -> bool:
    return path.rsplit("/", 1)[-1].upper().split(".")[0] in ("LICENSE", "COPYING", "NOTICE")


def sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


class _Planner:
    def __init__(self, item: Path, integration: Integration, result: UpdatePlan, sources: dict, held: dict[str, str]):
        self.held = held
        self.item, self.integration, self.result, self.sources = item, integration, result, sources
        self.lock = load_lock(item)
        self.original_lock = json.dumps(self.lock, sort_keys=True)
        self.previous_conflicts = load_conflicts(item)
        ledger = local_path(item, LEDGER)
        self.ledger = json.loads(ledger.read_text()) if ledger.exists() else None
        self.ledger_changed = False
        self.claimed: dict[str, str] = {}
        self.resolved: set[str] = set()
        self.by_path = {(row["upstream"], row["path"]): target for target, row in self.lock.items()}
        self.pins = {u.repo: u.revision for u in integration.upstreams}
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

    def conflict(self, key: str, target: str | None, reason: str) -> None:
        self.result.conflicts.append({"path": key, "target": target, "reason": reason})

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

    def ported(self, definition_id: str) -> bool:
        return any(r.get("sourceId") == definition_id and r.get("status") != "unported" for r in self.ledger["bindings"])

    def bindings(self, row: dict, key_old: str, key_new: str, base: bytes | None, theirs: bytes | None, mapped: bool) -> str | None:
        from ..keybindings import binding_inventory, needs_decision
        before = binding_inventory(key_old, base or b"")
        after = binding_inventory(key_new, theirs or b"")
        known = self.ledger is not None and any(s.get("path") in (key_old, key_new) for s in self.ledger["sources"])
        if not before and not after and not known:
            return None
        if base == theirs and key_old == key_new:
            return None
        self.result.binding_changes.append(row)
        row["previousInventory"], row["incomingInventory"] = before, after
        decisions = [r for r in after if needs_decision(key_new, r["definition"])]
        if self.ledger is None:
            return "global shortcut definitions need data/keybindings.json" if decisions and mapped else None
        unresolved = [r for r in decisions if not self.ported(r["id"])]
        if unresolved:
            return f"{len(unresolved)} global shortcut/IPC definition(s) need a ported or excluded decision in {LEDGER}" if mapped else None
        sources = [s for s in self.ledger["sources"] if s.get("path") not in (key_old, key_new)]
        if theirs is not None and (after or known or self.integration.binding_source(key_new)):
            sources.append({"path": key_new, "sha256": sha256(theirs), "inventory": after})
        if sources != self.ledger["sources"]:
            self.ledger = dict(self.ledger, sources=sources)
            self.ledger_changed = True
        return None

    def upstream(self, upstream, source) -> None:
        result, integration = self.result, self.integration
        result.heads[upstream.repo] = source.head
        if not source.ancestor(upstream.revision, source.head):
            result.blockers.append(f"{upstream.repo}: upstream history was rewritten or diverged from the pin")
            return
        if upstream.revision == source.head:
            return
        result.commits += source.commits(upstream.revision, source.head)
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
            self.conflict(key, target, str(error))
            return
        if theirs is None:
            return
        from ..keybindings import reserved_registrations
        row = {"status": "A", "old": key, "new": key, "local": target, "components": components(target), "disposition": "adopted"}
        self.result.changes.append(row)
        transforms = self.integration.transforms(key)
        merged = transform(transforms, target, theirs)
        problem = self.bindings(row, key, key, None, theirs, True) or self.held.get(target)
        if not problem and (chords := reserved_registrations(target, merged)):
            problem = "item must not register Ryoku platform chords " + ", ".join(chords)
        if problem:
            row["disposition"] = "conflict"
            self.conflict(key, target, problem)
            return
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
            self.conflict(key_new, None, "upstream licence/notice changed; review and preserve credit")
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
            if mapped:
                row["disposition"] = "manual review"
                self.conflict(key_new, target, str(error))
            return
        binding_problem = self.bindings(row, key_old, key_new, base, theirs, mapped)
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
            result.warnings.append(f"Upstream changed the source of Ryoku adapter {target}: {key_new} ({adapter['reason']})")
            if owner in (None, (repo, new)):
                self.record(target_old, target, upstream, source, new, theirs, integration.transforms(key_new))
            return
        if self.claimed.setdefault(target, key_new) != key_new:
            row["disposition"] = "conflict"
            self.conflict(key_new, target, f"also mapped from {self.claimed[target]}")
            return
        path_old = local_path(self.item, target_old) if target_old else None
        path = local_path(self.item, target)
        for candidate in (path_old, path):
            if candidate is not None and candidate.exists() and not candidate.is_file():
                raise UpstreamError(f"Not a regular local source file: {target}")
        if target != target_old and path.exists():
            row["disposition"] = "conflict"
            self.conflict(key_new, target, f"upstream file would replace the existing local file {target}")
            self.keep(target_old, ref, base)
            return
        if binding_problem or held:
            row["disposition"] = "shortcut review" if binding_problem else "conflict"
            self.conflict(key_new, target_old or target, binding_problem or held)
            self.keep(target_old, ref, base)
            return
        transforms = integration.transforms(key_new)
        ours = path_old.read_bytes() if path_old is not None and path_old.exists() else None
        merged, problem = merge_bytes(transform(transforms, target_old or target, base), ours, transform(transforms, target, theirs))
        if problem:
            row["disposition"] = "conflict"
            self.conflict(key_new, target_old or target, problem)
            self.keep(target_old, ref, base)
            return
        if (merged is None or target != target_old) and ours is not None and (listing := self.listed(target_old or target)):
            row["disposition"] = "conflict"
            self.conflict(key_new, target_old or target, f"removed or moved upstream but still listed in the Ryoku adapter {listing}; update both by hand")
            self.keep(target_old, ref, base)
            return
        from ..keybindings import reserved_registrations
        if merged is not None and (chords := reserved_registrations(target, merged)):
            row["disposition"] = "conflict"
            self.conflict(key_new, target, "item must not register Ryoku platform chords " + ", ".join(chords))
            self.keep(target_old, ref, base)
            return
        if target_old and target != target_old and ours is not None:
            result.writes[target_old] = None
        if merged != ours or target != target_old:
            result.writes[target] = merged
        if base is None and ours is None and merged is not None:
            row["disposition"] = "adopted"
            result.adopted.append(target)
        elif merged is None:
            row["disposition"] = "deleted upstream"
        else:
            row["disposition"] = "merged; local changes preserved"
        self.resolved.update({target, target_old or target})
        self.record(target_old, target, upstream, source, new, theirs if merged is not None else None, transforms)

    def record(self, target_old, target, upstream, source, new, theirs, transforms) -> None:
        if target_old:
            self.lock.pop(target_old, None)
        if theirs is None:
            self.lock.pop(target, None)
            return
        oid = source.files(source.head)[upstream.repo_path(new)][1]
        self.lock[target] = {"upstream": upstream.repo, "path": new, "since": source.head, "blob": oid,
                             "sha256": sha256(theirs), "transformed": sha256(transform(transforms, target, theirs))}

    def listed(self, target: str) -> str | None:
        """The adapter qmldir beside `target` that still registers it; deleting the file alone would break the module."""
        folder, _, name = target.rpartition("/")
        qmldir = f"{folder}/qmldir" if folder else "qmldir"
        path = local_path(self.item, qmldir)
        if not name.endswith((".qml", ".js", ".mjs")) or not self.integration.adapter(qmldir) or not path.is_file():
            return None
        return qmldir if re.search(rf"(?m)\s{re.escape(name)}\s*$", path.read_text(errors="replace")) else None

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

    def adapter_gaps(self) -> None:
        """Merged files that start using something upstream gave an adapter's source and the adapter lacks."""
        def text(data: bytes | None) -> str:
            return (data or b"").decode(errors="replace")

        def local(target: str) -> bytes | None:
            path = local_path(self.item, target)
            return path.read_bytes() if path.is_file() else None

        files = {target: (text(local(target)), text(data)) for target, data in self.result.writes.items()
                 if data is not None and target.endswith((".qml", ".js", ".mjs"))}
        owners = {target: owner for target, owner in self.after.items() if target.endswith(".qml") and self.integration.adapter(target)}
        if not files or not owners:
            return
        for upstream in self.integration.upstreams:
            self.sources[upstream.repo].prefetch(self.sources[upstream.repo].head, {upstream.repo_path(p) for r, p in owners.values() if r == upstream.repo})
        adapters = {}
        for target, (repo, path) in owners.items():
            ours = self.result.writes.get(target) or local(target)
            try:
                theirs = self.sources[repo].read(self.sources[repo].head, self.integration.upstream(repo).repo_path(path))
            except UpstreamError:
                continue
            if ours is not None and theirs is not None:
                adapters[target] = (text(ours), text(theirs))
        for target, members in sorted(adapter_gaps(adapters, files).items()):
            lacking = "; ".join(f"{member} (used by {', '.join(sorted(paths)[:3])}{' and more' if len(paths) > 3 else ''})" for member, paths in sorted(members.items()))
            self.conflict(self.integration.key(*self.after[target]), target, f"the Ryoku adapter lacks what merged files now use: {lacking}")

    def finish(self) -> None:
        result = self.result
        seen, conflicts = set(), []
        for row in [c for c in self.previous_conflicts if c.get("target") not in self.resolved] + result.conflicts:
            identity = (row["path"], row.get("target"))
            if identity not in seen:
                seen.add(identity)
                conflicts.append(row)
        result.conflicts = conflicts
        if conflicts != self.previous_conflicts:
            result.writes[CONFLICTS] = json_bytes({"schema": 1, "conflicts": conflicts}) if conflicts else None
        if json.dumps(self.lock, sort_keys=True) != self.original_lock:
            result.writes[LOCK] = json_bytes(lock_value(self.lock))
        if self.ledger_changed:
            from ..keybinding_review import render_ledger
            result.writes[LEDGER] = json_bytes(self.ledger)
            result.writes[LEDGER_NOTES] = render_ledger(self.ledger).encode()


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
    planner = _Planner(item, integration, result, sources, held or {})
    for upstream in integration.upstreams:
        planner.upstream(upstream, sources[upstream.repo])
    planner.adapters()
    planner.adapter_gaps()
    planner.finish()
    result.revision = result.revisions[integration.repository]
    return result
