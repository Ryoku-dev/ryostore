from __future__ import annotations

import hashlib
import os
from pathlib import Path
import posixpath
import subprocess
import tarfile
import time
import urllib.request

from .model import UpstreamError, safe_path


MAX_ARCHIVE = 160 * 1024 * 1024
MAX_BLOB = 4 * 1024 * 1024
ATTEMPTS = 4
BLOB_BATCH = 500


def blob_id(data: bytes) -> str:
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


class GitSource:
    """Read-only view of one upstream repository: trees from a blob-less fetch, file bytes from the
    codeload archive verified against git blob ids. Nothing is checked out or executed."""

    def __init__(self, cache: Path, repo: str, branch: str, pins=(), *, remote: str | None = None, fetch: bool = True):
        self.repo, self.branch = repo, branch
        self.remote = remote or f"https://github.com/{repo}.git"
        self.local = remote is not None
        self.directory = cache / repo.replace("/", "--")
        self.directory.mkdir(parents=True, exist_ok=True)
        self.gitdir = self.directory / "source.git"
        self.snapshots: dict[str, dict[str, bytes]] = {}
        self.wanted: dict[str, set[str]] = {}
        self.trees: dict[str, dict[str, tuple[str, str]]] = {}
        self.links: dict[str, dict[str, str]] = {}
        if not self.gitdir.exists():
            if not fetch:
                raise UpstreamError(f"No cached copy of {repo}; run with network access first")
            self.run("init", "--bare", str(self.gitdir), outside=True)
        if fetch:
            self.fetch("--filter=blob:none", self.remote, f"+refs/heads/{branch}:refs/remotes/upstream/tracked")
            for pin in pins:
                if self.run("cat-file", "-e", pin + "^{commit}", check=False).returncode:
                    self.fetch("--filter=blob:none", self.remote, pin)
        self.head = self.run("rev-parse", "refs/remotes/upstream/tracked").stdout.decode().strip()

    def run(self, *args: str, check: bool = True, outside: bool = False, data: bytes | None = None):
        command = ["git"] + ([] if outside else ["--git-dir", str(self.gitdir)]) + list(args)
        env = os.environ.copy()
        env["GIT_TERMINAL_PROMPT"] = "0"
        env["GIT_NO_LAZY_FETCH"] = "1"
        result = subprocess.run(command, capture_output=True, env=env, timeout=600, input=data)
        if check and result.returncode:
            raise UpstreamError(f"Upstream git {args[0]} failed: {result.stderr.decode(errors='replace')[-1200:]}")
        return result

    def fetch(self, *args: str, data: bytes | None = None, config: tuple[str, ...] = ()) -> None:
        for attempt in range(1, ATTEMPTS + 1):
            result = self.run(*config, "fetch", "--quiet", "--no-tags", *args, check=False, data=data)
            if result.returncode == 0:
                return
            if self.local:
                break
            if attempt < ATTEMPTS:
                time.sleep(2 ** attempt)
        raise UpstreamError(f"Could not fetch {self.repo}: {result.stderr.decode(errors='replace')[-1200:]}")

    def ancestor(self, old: str, new: str) -> bool:
        result = self.run("merge-base", "--is-ancestor", old, new, check=False)
        if result.returncode not in (0, 1):
            raise UpstreamError("Cannot establish complete upstream history")
        return result.returncode == 0

    def files(self, revision: str) -> dict[str, tuple[str, str]]:
        if revision not in self.trees:
            files = {}
            for entry in self.run("ls-tree", "-rz", revision).stdout.split(b"\0"):
                if not entry:
                    continue
                metadata, path = entry.split(b"\t", 1)
                mode, kind, oid = metadata.decode().split()
                name = path.decode()
                if not safe_path(name):
                    raise UpstreamError("Unsafe upstream tree path")
                files[name] = (mode, oid)
            if len(files) > 50000:
                raise UpstreamError("Upstream tree exceeds the review limit")
            self.links[revision] = self.follow(files)
            for name, target in self.links[revision].items():
                if target in files:
                    files[name] = files[target]
            self.trees[revision] = files
        return self.trees[revision]

    def follow(self, files: dict[str, tuple[str, str]]) -> dict[str, str]:
        """Symlink -> the path in the same tree it names. A link to a file then reads as that file; a link to a
        folder, or out of the tree, stays a link."""
        links = {name: oid for name, (mode, oid) in files.items() if mode == "120000"}
        blobs = self.blobs(set(links.values())) if links else {}
        found = {}
        for name, oid in links.items():
            target = posixpath.normpath(posixpath.join(posixpath.dirname(name), blobs.get(oid, b"/").decode(errors="replace")))
            if safe_path(target) and target not in links:
                found[name] = target
        return found

    def moved_blobs(self, old: str, new: str) -> set[str]:
        """Blobs git compares to pair a deleted file with an added one; a blob-less fetch lacks them."""
        tokens = self.run("diff", "--raw", "--no-abbrev", "--no-renames", "--diff-filter=AD", "-z", old, new).stdout.decode().split("\0")
        rows = [token.split() for token in tokens[::2] if token.startswith(":")]
        added = {row[3] for row in rows if row[4] == "A" and row[1] != "160000"}
        deleted = {row[2] for row in rows if row[4] == "D" and row[0] != ":160000"}
        return added | deleted if added and deleted else set()

    def changes(self, old: str, new: str) -> list[dict]:
        needed = self.moved_blobs(old, new)
        self.ensure(needed)
        # Without the contents git can still pair files moved unchanged, by blob id.
        renames = "-M100%" if self.absent(needed) else "-M"
        tokens = self.run("diff", "--no-ext-diff", "--no-textconv", "--name-status", renames, "-z", old, new).stdout.decode().split("\0")
        result, index = [], 0
        while index < len(tokens) and tokens[index]:
            status, before = tokens[index:index + 2]
            index += 2
            after = tokens[index] if status.startswith(("R", "C")) else before
            index += int(status.startswith(("R", "C")))
            if not safe_path(before) or not safe_path(after):
                raise UpstreamError("Unsafe upstream changed path")
            result.append({"status": status, "old": before, "new": after})
        # git compares a link by its text; what it shows also changes when the file behind it does.
        previous, current = self.files(old), self.files(new)
        listed = {row["old"] for row in result} | {row["new"] for row in result}
        result += [{"status": "M", "old": name, "new": name} for name in sorted(self.links[new])
                   if name not in listed and name in previous and previous[name] != current[name]]
        return result

    def commits(self, old: str, new: str) -> list[dict]:
        output = self.run("log", "--reverse", "--format=%H%x00%an%x00%s", f"{old}..{new}").stdout.decode(errors="replace")
        commits = []
        for line in output.splitlines():
            sha, author, subject = line.split("\0", 2)
            commits.append({"sha": sha, "author": author, "subject": subject,
                            "url": f"https://github.com/{self.repo}/commit/{sha}"})
        return commits

    def touched(self, old: str, new: str) -> dict[str, list[str]]:
        """The files each commit changed; a merge commit lists none."""
        output = self.run("-c", "core.quotePath=false", "log", "--name-only", "--no-renames", "--format=%x01%H", f"{old}..{new}").stdout.decode(errors="replace")
        return {block.split("\n", 1)[0]: block.split("\n")[2:-1] for block in output.split("\x01")[1:]}

    def history(self, paths: list[str]) -> list[tuple[str, dict[str, str | None]]]:
        """Oldest-first commits touching `paths`, each with the new blob id per touched path (None = deleted)."""
        if not paths:
            return []
        output = self.run("log", "--reverse", "--raw", "--no-abbrev", "--no-renames", "-z", "--format=%x01%H", "refs/remotes/upstream/tracked", "--", *paths).stdout.decode(errors="replace")
        result = []
        for block in output.split("\x01")[1:]:
            tokens = block.split("\0")
            sha = tokens[0].strip()
            touched, index = {}, 1
            while index + 1 < len(tokens):
                meta, path = tokens[index].strip(), tokens[index + 1]
                index += 2
                if not meta.startswith(":"):
                    continue
                parts = meta.split()
                touched[path] = None if parts[4].startswith("D") else parts[3]
            result.append((sha, touched))
        return result

    def absent(self, oids: set[str]) -> list[str]:
        if not oids:
            return []
        listing = self.run("cat-file", "--batch-check", data="".join(f"{oid}\n" for oid in sorted(oids)).encode()).stdout.decode()
        return [line.split()[0] for line in listing.splitlines() if line.endswith(" missing")]

    def ensure(self, oids: set[str]) -> None:
        missing = self.absent(oids)
        if self.local:
            return
        for start in range(0, len(missing), BLOB_BATCH):
            batch = "".join(f"{oid}\n" for oid in missing[start:start + BLOB_BATCH]).encode()
            try:
                # Told which commits are here, the server takes their blobs for present too and sends nothing.
                self.fetch("--no-write-fetch-head", "--stdin", self.remote, data=batch, config=("-c", "fetch.negotiationAlgorithm=noop"))
            except UpstreamError:
                continue

    def blobs(self, oids: set[str]) -> dict[str, bytes]:
        """Blob contents by id; missing blobs are fetched by id first. Unavailable blobs are omitted."""
        self.ensure(oids)
        result = {}
        for oid in oids:
            done = self.run("cat-file", "blob", oid, check=False)
            if done.returncode == 0 and len(done.stdout) <= MAX_BLOB:
                result[oid] = done.stdout
        return result

    def prefetch(self, revision: str, paths) -> None:
        self.files(revision)
        wanted = self.wanted.setdefault(revision, set())
        new = {self.links[revision].get(path, path) for path in paths} - wanted
        wanted.update(new)
        if new and revision in self.snapshots and not new <= self.snapshots[revision].keys():
            del self.snapshots[revision]

    def archive(self, revision: str) -> Path:
        archive = self.directory / f"{revision}.tar.gz"
        if not archive.exists():
            request = urllib.request.Request(f"https://codeload.github.com/{self.repo}/tar.gz/{revision}", headers={"User-Agent": "Ryoku-upstream-maintenance"})
            temporary = archive.with_suffix(".part")
            for attempt in range(1, ATTEMPTS + 1):
                try:
                    self.download(request, temporary)
                    temporary.replace(archive)
                    break
                except OSError as error:
                    if attempt == ATTEMPTS or getattr(error, "code", 500) in (400, 401, 404, 410, 451):
                        raise UpstreamError(f"Could not download {self.repo} at {revision[:12]}: {error}") from error
                    time.sleep(2 ** attempt)
                finally:
                    temporary.unlink(missing_ok=True)
        return archive

    @staticmethod
    def download(request, target: Path) -> None:
        total = 0
        with urllib.request.urlopen(request, timeout=90) as response, target.open("wb") as file:
            while block := response.read(1024 * 1024):
                total += len(block)
                if total > MAX_ARCHIVE:
                    raise UpstreamError("Upstream archive exceeds the review limit")
                file.write(block)

    def load_snapshot(self, revision: str) -> None:
        wanted = self.wanted.get(revision, set())
        snapshot = {}
        with tarfile.open(self.archive(revision)) as source:
            for member in source:
                parts = member.name.split("/", 1)
                if len(parts) != 2 or parts[1] not in wanted:
                    continue
                path = parts[1]
                if self.files(revision).get(path, ("", ""))[0] not in ("100644", "100755"):
                    continue
                if member.size > MAX_BLOB:
                    continue
                if path in snapshot or not member.isfile():
                    raise UpstreamError(f"Unsafe or oversized mapped upstream file: {path}")
                with source.extractfile(member) as stream:
                    data = stream.read(MAX_BLOB + 1)
                mode, oid = self.files(revision).get(path, ("", ""))
                if mode not in ("100644", "100755") or blob_id(data) != oid:
                    raise UpstreamError(f"Upstream archive does not match pinned git blob: {path}")
                snapshot[path] = data
        self.snapshots[revision] = snapshot

    def read(self, revision: str, path: str) -> bytes | None:
        record = self.files(revision).get(path)
        if record is None:
            return None
        if record[0] not in ("100644", "100755"):
            raise UpstreamError(f"Mapped upstream symlink/submodule refused: {path}")
        path = self.links[revision].get(path, path)
        if self.local:
            data = self.run("show", f"{revision}:{path}").stdout
            if len(data) > MAX_BLOB:
                raise UpstreamError("Mapped blob exceeds the review limit")
            return data
        self.prefetch(revision, [path])
        if revision not in self.snapshots:
            self.load_snapshot(revision)
        if path not in self.snapshots[revision]:
            raise UpstreamError(f"Mapped file is over the 4 MiB limit or missing from the verified archive: {path}")
        return self.snapshots[revision][path]

    def extract(self, revision: str, destination: Path, wanted=None) -> Path:
        """Write verified files of `revision` (optionally only `wanted`) under `destination` for static readers.
        Oversized or unverifiable files are left out."""
        files = self.files(revision)
        paths = [p for p, (mode, _) in files.items() if mode in ("100644", "100755") and (wanted is None or p in wanted)]
        self.prefetch(revision, paths)
        for path in paths:
            try:
                data = self.read(revision, path)
            except UpstreamError:
                continue
            if data is None:
                continue
            target = destination / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
        return destination
