from __future__ import annotations

from dataclasses import dataclass, field
from functools import lru_cache
import json
from pathlib import Path, PurePosixPath
import re


CONFIG = "data/upstream/integration.json"
CANDIDATE = "data/upstream/integration.candidate.json"
LOCK = "data/upstream/lock.json"
UNCARRIED = "data/upstream/uncarried.json"
CONFLICTS = "data/upstream/conflicts.json"
DIVERGENCE = "data/upstream/divergence.json"
REPORT = "data/upstream/report.json"
ANNOUNCEMENT = "data/upstream/UPDATE.md"
CREDITS = "data/upstream/credits.json"
ADAPTERS = "adapters"
SHA = re.compile(r"[0-9a-f]{40}")
SHA256 = re.compile(r"[0-9a-f]{64}")
REPOSITORY = re.compile(r"[A-Za-z0-9][A-Za-z0-9_.-]*/[A-Za-z0-9][A-Za-z0-9_.-]*")
MODULE = r"[A-Za-z_][A-Za-z0-9_.]*"
IPC_TARGET = r"[A-Za-z_][A-Za-z0-9_-]*"
TRANSFORM = re.compile(rf"(?:imports:(?:(?:root-uri->({MODULE}):([A-Za-z0-9_.@/-]+))|(drop-same-folder-qml)|({MODULE})(?:->(?:({MODULE})|relative:([A-Za-z0-9_./-]+))|@([0-9]+(?:\.[0-9]+)?)))|names:({MODULE})->({MODULE})@({MODULE})|ipc:({IPC_TARGET})->({IPC_TARGET})|words:([A-Za-z]+)->([A-Za-z]+))")
TARGET_ROOTS = ("qml/", "bin/", "data/")
STORE_CHECK = "not allowed by the store's checks: "
UNMERGED = "upstream's change is not in this file yet, so merge it too before you resolve it"
FIELDS = {"schema", "enabled", "reason", "origin", "upstreams", "rules", "exceptions", "excluded", "adapters",
          "identityExclusions", "bindingSources"}
OPTIONAL = {"budget", "derive", "generate", "transform", "watch"}
GENERATORS = ("caelestia-config",)
WATCH_READERS = ("inir-options", "inir-helper-verbs", "folders")


class UpstreamError(ValueError):
    pass


def safe_path(value: str) -> bool:
    return isinstance(value, str) and bool(value) and not value.startswith("/") and not any(
        x in value for x in ("\\", "\0", "\r", "\n", "//")) and all(x not in ("", ".", "..") for x in value.split("/"))


def local_path(item: Path, relative: str) -> Path:
    if not safe_path(relative):
        raise UpstreamError(f"Unsafe item path: {relative!r}")
    current = item
    for part in PurePosixPath(relative).parts:
        current = current / part
        if current.is_symlink():
            raise UpstreamError(f"Symlinked item path: {relative}")
    return current


def allowed_target(path: str) -> bool:
    return safe_path(path) and path.startswith(TARGET_ROOTS) and not path.startswith("data/upstream/") and path not in (
        "data/keybindings.json", "data/KEYBINDINGS.md")


@lru_cache(maxsize=4096)
def glob_regex(pattern: str) -> re.Pattern:
    """`**` matches any run of characters including `/`; `*` matches within one path segment."""
    out = []
    for token in re.split(r"(\*\*|\*)", pattern):
        out.append("(.*)" if token == "**" else "([^/]*)" if token == "*" else re.escape(token))
    return re.compile("".join(out))


def wildcards(pattern: str) -> list[str]:
    return re.findall(r"\*\*|\*", pattern)


def glob_match(pattern: str, path: str) -> tuple[str, ...] | None:
    match = glob_regex(pattern).fullmatch(path)
    return match.groups() if match else None


def fill(template: str, captures: tuple[str, ...]) -> str:
    values = iter(captures)
    return "".join(next(values) if token in ("**", "*") else token for token in re.split(r"(\*\*|\*)", template))


def safe_glob(pattern: str) -> bool:
    return isinstance(pattern, str) and safe_path(pattern.replace("**", "x").replace("*", "x"))


def split_key(key: str, primary: str) -> tuple[str, str]:
    """Upstream paths of the first upstream are plain; others are written `owner/repo:path`."""
    head, separator, tail = key.partition(":")
    if separator and REPOSITORY.fullmatch(head):
        return head, tail
    return primary, key


def convert_v1(value: dict) -> dict:
    """Read a schema-1 integration: single-file mappings become exceptions, protected globs become adapters."""
    fields = {"schema", "enabled", "reason", "repository", "branch", "revision", "roots", "mappings", "protected", "excluded", "bindingSources"}
    if set(value) != fields:
        raise UpstreamError("Invalid integration fields/schema")
    for name in ("roots", "protected", "bindingSources"):
        if not isinstance(value[name], list) or any(not isinstance(p, str) or not safe_path(p.rstrip("/")) for p in value[name]):
            raise UpstreamError(f"Invalid {name} paths")
    if not isinstance(value["mappings"], dict) or not isinstance(value["excluded"], dict):
        raise UpstreamError("Each local file needs exactly one upstream owner")
    widen = lambda pattern: re.sub(r"(?<!\*)\*(?!\*)", "**", pattern)
    return {"schema": 2, "enabled": value["enabled"], "reason": value["reason"], "origin": "upstream",
            "upstreams": [{"repo": value["repository"], "branch": value["branch"], "revision": value["revision"]}],
            "rules": [], "exceptions": value["mappings"], "excluded": value["excluded"],
            "adapters": [{"target": widen(p), "reason": "Ryoku adapter (protected in schema 1)."} for p in value["protected"]],
            "identityExclusions": {}, "bindingSources": value["bindingSources"]}


@dataclass(frozen=True)
class Upstream:
    repo: str
    branch: str
    revision: str
    subdir: str = ""

    def repo_path(self, path: str) -> str:
        return f"{self.subdir}/{path}" if self.subdir else path

    def item_path(self, path: str) -> str | None:
        if not self.subdir:
            return path
        return path[len(self.subdir) + 1:] if path.startswith(self.subdir + "/") else None


def _reasons(value, name: str) -> dict:
    if not isinstance(value, dict) or any(not safe_glob(p) or not isinstance(r, str) or not r.strip() for p, r in value.items()):
        raise UpstreamError(f"{name} entries need a safe glob and a reason")
    return value


@dataclass(frozen=True)
class Integration:
    raw: dict
    enabled: bool
    origin: str
    upstreams: tuple[Upstream, ...]
    # rewrites one update adds after the listed ones (follow.prepare)
    last: list = field(default_factory=list, compare=False)

    @property
    def primary(self) -> Upstream:
        return self.upstreams[0]

    @property
    def repository(self) -> str:
        return self.primary.repo

    @property
    def revision(self) -> str:
        return self.primary.revision

    @property
    def branch(self) -> str:
        return self.primary.branch

    @classmethod
    def parse(cls, value: dict) -> "Integration":
        if not isinstance(value, dict) or type(value.get("schema")) is not int or value["schema"] not in (1, 2):
            raise UpstreamError("Invalid integration fields/schema")
        if value["schema"] == 1:
            for name in ("repository", "branch", "revision"):
                if name not in value:
                    raise UpstreamError("Invalid integration fields/schema")
            value = convert_v1(value)
        if not FIELDS <= set(value) <= FIELDS | OPTIONAL:
            raise UpstreamError("Invalid integration fields/schema")
        if type(value["enabled"]) is not bool or not isinstance(value["reason"], str) or (not value["enabled"] and not value["reason"].strip()):
            raise UpstreamError("Disabled integrations need a repair reason")
        if value["origin"] not in ("upstream", "ryoku-original"):
            raise UpstreamError("origin must be upstream or ryoku-original")
        if not isinstance(value["upstreams"], list):
            raise UpstreamError("Expected an upstreams list")
        upstreams = []
        for row in value["upstreams"]:
            if not isinstance(row, dict) or not {"repo", "branch", "revision"} <= set(row) <= {"repo", "branch", "revision", "subdir"}:
                raise UpstreamError("Each upstream needs repo, branch and revision")
            if not isinstance(row["repo"], str) or not REPOSITORY.fullmatch(row["repo"]):
                raise UpstreamError("Expected a public GitHub owner/repository")
            if not isinstance(row["revision"], str) or not SHA.fullmatch(row["revision"]):
                raise UpstreamError("Expected a full pinned revision")
            branch = row["branch"]
            if not isinstance(branch, str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", branch) or ".." in branch or branch.endswith(("/", ".", ".lock")):
                raise UpstreamError("Invalid tracked branch")
            subdir = row.get("subdir", "")
            if subdir and not safe_path(subdir):
                raise UpstreamError("Invalid upstream subdir")
            upstreams.append(Upstream(row["repo"], branch, row["revision"], subdir))
        if len({u.repo for u in upstreams}) != len(upstreams):
            raise UpstreamError("Each upstream repository is listed once")
        if (value["origin"] == "upstream") != bool(upstreams):
            raise UpstreamError("Upstream ports list their upstreams; Ryoku-original items list none")
        repos = {u.repo for u in upstreams}
        primary = upstreams[0].repo if upstreams else ""

        def key_ok(key: str, glob: bool = False) -> bool:
            repo, path = split_key(key, primary)
            return repo in repos and (safe_glob(path) if glob else safe_path(path))

        if not isinstance(value["rules"], list):
            raise UpstreamError("Expected a rules list")
        for rule in value["rules"]:
            if not isinstance(rule, dict) or not {"from", "to"} <= set(rule) <= {"from", "to", "transform"}:
                raise UpstreamError("Each rule needs from and to (and optional transform)")
            if not isinstance(rule["from"], str) or not key_ok(rule["from"], glob=True) or not isinstance(rule["to"], str) or not safe_glob(rule["to"]):
                raise UpstreamError(f"Unsafe rule: {rule.get('from')!r} -> {rule.get('to')!r}")
            literal = re.split(r"\*", rule["to"], maxsplit=1)[0]
            if not (literal.startswith(TARGET_ROOTS) or any(root.startswith(literal) for root in TARGET_ROOTS) and literal) or literal.startswith("data/upstream"):
                raise UpstreamError(f"Rule target must stay under qml/, bin/ or data/: {rule['to']!r}")
            if wildcards(split_key(rule["from"], primary)[1]) != wildcards(rule["to"]):
                raise UpstreamError(f"Rule wildcards must correspond: {rule['from']!r} -> {rule['to']!r}")
            transforms = rule.get("transform", [])
            if not isinstance(transforms, list) or any(not isinstance(t, str) or not TRANSFORM.fullmatch(t) for t in transforms):
                raise UpstreamError(f"Unknown transform in rule {rule['from']!r}")
        exceptions = value["exceptions"]
        if not isinstance(exceptions, dict) or any(not isinstance(v, str) for v in exceptions.values()) or len(set(exceptions.values())) != len(exceptions):
            raise UpstreamError("Each local file needs exactly one upstream owner")
        for upstream, target in exceptions.items():
            if not key_ok(upstream) or not allowed_target(target):
                raise UpstreamError(f"Unsafe source map: {upstream!r} -> {target!r}")
        try:
            _reasons(value["excluded"], "Excluded source paths")
        except UpstreamError:
            raise UpstreamError("Excluded source paths require a reason") from None
        _reasons(value["identityExclusions"], "identityExclusions")
        if not isinstance(value["adapters"], list) or any(
                not isinstance(a, dict) or not {"target", "reason"} <= set(a) <= {"target", "replaces", "reason"}
                or not safe_glob(a["target"]) or not isinstance(a["reason"], str) or not a["reason"].strip()
                or ("replaces" in a and not (isinstance(a["replaces"], str) and key_ok(a["replaces"])))
                for a in value["adapters"]):
            raise UpstreamError("Each adapter needs a safe target glob and a reason")
        if not isinstance(value["bindingSources"], list) or any(not isinstance(p, str) or not key_ok(p) for p in value["bindingSources"]):
            raise UpstreamError("Invalid bindingSources paths")
        watch = value.get("watch", [])
        if not isinstance(watch, list):
            raise UpstreamError("watch must be a list")
        for entry in watch:
            if not isinstance(entry, dict) or entry.get("watch") not in WATCH_READERS or not set(entry) <= {"watch", "path", "known"}:
                raise UpstreamError("Each watch names a known reader: " + ", ".join(WATCH_READERS))
            if entry["watch"] == "folders":
                if not isinstance(entry.get("path"), str) or not key_ok(entry["path"], glob=True) or not entry["path"].endswith("*"):
                    raise UpstreamError("A folders watch needs an upstream path glob ending in *")
                if not isinstance(entry.get("known", []), list) or any(not isinstance(x, str) or not x for x in entry.get("known", [])):
                    raise UpstreamError("A folders watch needs a list of names as known")
        if not isinstance(value.get("transform", []), list) or any(not isinstance(t, str) or not TRANSFORM.fullmatch(t) for t in value.get("transform", [])):
            raise UpstreamError("Unknown transform in the item's default transform")
        budget = value.get("budget", {"maxPatchedLines": 0})
        if not isinstance(budget, dict) or set(budget) != {"maxPatchedLines"} or type(budget["maxPatchedLines"]) is not int or budget["maxPatchedLines"] < 0:
            raise UpstreamError("budget needs a non-negative maxPatchedLines")
        if not isinstance(value.get("generate", []), list) or any(name not in GENERATORS for name in value.get("generate", [])):
            raise UpstreamError("generate must list known generators: " + ", ".join(GENERATORS))
        if not isinstance(value.get("derive", []), (list, dict)):
            raise UpstreamError("derive must be a list or an object")
        return cls(value, value["enabled"], value["origin"], tuple(upstreams))

    @classmethod
    def load(cls, item: Path, name: str = CONFIG) -> "Integration":
        try:
            return cls.parse(json.loads(local_path(item, name).read_text()))
        except (OSError, json.JSONDecodeError) as error:
            raise UpstreamError(f"Cannot load {item.name}/{name}: {error}") from error

    def upstream(self, repo: str) -> Upstream:
        return next(u for u in self.upstreams if u.repo == repo)

    def key(self, repo: str, path: str) -> str:
        return path if repo == self.repository else f"{repo}:{path}"

    def split(self, key: str) -> tuple[str, str]:
        return split_key(key, self.repository)

    def excluded(self, key: str) -> str | None:
        for field in ("excluded", "identityExclusions"):
            patterns = self.raw[field]
            if key in patterns:
                return patterns[key]
            for pattern, reason in patterns.items():
                if "*" in pattern and glob_match(pattern, key) is not None:
                    return reason
        return None

    def rule(self, key: str) -> dict | None:
        return next((r for r in self.raw["rules"] if glob_match(r["from"], key) is not None), None)

    def target(self, key: str) -> str | None:
        """Local file for an upstream path: exceptions first, then the first matching rule."""
        if self.excluded(key) is not None:
            return None
        if key in self.raw["exceptions"]:
            return self.raw["exceptions"][key]
        rule = self.rule(key)
        if rule is None:
            return None
        target = fill(rule["to"], glob_match(rule["from"], key))
        return target if allowed_target(target) else None

    def transforms(self, key: str) -> list[str]:
        """The matching rule's transforms, else the item's default `transform`."""
        rule = self.rule(key)
        return [*(rule["transform"] if rule and "transform" in rule else self.raw.get("transform", [])), *self.last]

    def adapter(self, target: str) -> dict | None:
        return next((a for a in self.raw["adapters"] if glob_match(a["target"], target) is not None), None)

    def binding_source(self, key: str) -> bool:
        return key in self.raw["bindingSources"]

    def with_revisions(self, revisions: dict[str, str]) -> dict:
        return dict(self.raw, upstreams=[dict(row, revision=revisions.get(row["repo"], row["revision"])) for row in self.raw["upstreams"]])


def read_json(item: Path, name: str, default):
    path = local_path(item, name)
    if not path.exists():
        return default
    try:
        return json.loads(path.read_text())
    except (OSError, json.JSONDecodeError) as error:
        raise UpstreamError(f"Cannot read {item.name}/{name}: {error}") from error


def load_lock(item: Path) -> dict[str, dict]:
    """`lock.json`: per local file, the upstream path, blob id, sha256 and the revision it was last synced to (`since`)."""
    value = read_json(item, LOCK, {"schema": 1, "files": {}})
    if not isinstance(value, dict) or value.get("schema") != 1 or not isinstance(value.get("files"), dict):
        raise UpstreamError("Invalid lock.json")
    for target, row in value["files"].items():
        if not allowed_target(target) or not isinstance(row, dict) or not {"upstream", "path", "since"} <= set(row) <= {"upstream", "path", "since", "blob", "sha256", "transformed"}:
            raise UpstreamError(f"Invalid lock entry: {target!r}")
        if not REPOSITORY.fullmatch(str(row["upstream"])) or not safe_path(row["path"]) or not SHA.fullmatch(str(row["since"])):
            raise UpstreamError(f"Invalid lock entry: {target!r}")
        if ("blob" in row and not SHA.fullmatch(str(row["blob"]))) or any(f in row and not SHA256.fullmatch(str(row[f])) for f in ("sha256", "transformed")):
            raise UpstreamError(f"Invalid lock digest: {target!r}")
    return value["files"]


def lock_value(files: dict[str, dict]) -> dict:
    return {"schema": 1, "files": dict(sorted(files.items()))}


def json_bytes(value) -> bytes:
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()


def load_uncarried(item: Path) -> set[str]:
    """`uncarried.json`: new upstream files left out because nothing named them. Every run asks that again."""
    value = read_json(item, UNCARRIED, {"schema": 1, "files": []})
    if not isinstance(value, dict) or value.get("schema") != 1 or not isinstance(value.get("files"), list) \
            or not all(isinstance(name, str) and allowed_target(name) for name in value["files"]):
        raise UpstreamError("Invalid uncarried.json")
    return set(value["files"])


def load_conflicts(item: Path) -> list[dict]:
    value = read_json(item, CONFLICTS, {"schema": 1, "conflicts": []})
    if not isinstance(value, dict) or value.get("schema") != 1 or not isinstance(value.get("conflicts"), list):
        raise UpstreamError("Invalid conflicts.json")
    for row in value["conflicts"]:
        if not isinstance(row, dict) or not isinstance(row.get("path"), str) or not isinstance(row.get("reason"), str) or not (row.get("target") is None or isinstance(row.get("target"), str)):
            raise UpstreamError("Invalid conflicts.json entry")
    return value["conflicts"]


def conflict_problems(item: Path) -> list[str]:
    """Unresolved upstream conflicts fail `build.py --check` until a maintainer resolves them."""
    try:
        conflicts = load_conflicts(item)
    except UpstreamError as error:
        return [f"{CONFLICTS}: {error}"]
    def text(row: dict) -> str:
        def more(entry: dict) -> list[str]:
            return [*entry.get("also", []), *([UNMERGED] if entry.get("unmerged") else [])]

        files = [f"{f['target']} ({'; '.join(more(f))})" if more(f) else f["target"] for f in row.get("files", [])]
        return "; ".join([row["reason"], *more(row)]) + (": " + ", ".join(files) if files else "")

    return [f"{CONFLICTS}: unresolved upstream conflict in {row.get('target') or row['path']}: {text(row)} "
            f"(resolve it, then run tools/upstream.py resolve {item.name} {row.get('target') or row['path']})" for row in conflicts]
