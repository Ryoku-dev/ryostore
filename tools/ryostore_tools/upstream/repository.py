from __future__ import annotations

from pathlib import Path
import re
import subprocess

from .model import ANNOUNCEMENT, REPORT, CONFIG, Integration, UpstreamError, local_path


def git(root: Path, *args: str, check: bool = True) -> subprocess.CompletedProcess:
    result = subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True)
    if check and result.returncode:
        raise UpstreamError(f"Repository git {args[0]} failed: {result.stderr[-1200:]}")
    return result


def preflight_outputs(root: Path) -> None:
    category = local_path(root, "subshells")
    paths = ["subshells/registry.json"]
    paths += [f"subshells/{directory.name}/manifest.json" for directory in category.iterdir()
              if directory.is_dir() and (directory / "item.toml").exists()]
    for relative in paths:
        path = local_path(root, relative)
        if path.exists() and not path.is_file():
            raise UpstreamError(f"Generated output is not a regular file: {relative}")


def publication_pending(root: Path, base: str, item_id: str) -> bool:
    prefix = f"subshells/{item_id}/"
    if not local_path(root, prefix + ANNOUNCEMENT).is_file():
        return False
    return bool(git(root, "diff", "--name-only", f"{base}...HEAD", "--", prefix + ANNOUNCEMENT, prefix + REPORT).stdout.strip())


def released_version(root: Path, ref: str, item_id: str) -> str | None:
    shown = git(root, "show", f"{ref}:subshells/{item_id}/item.toml", check=False)
    found = re.search(r'^version = "([\d.]+)"$', shown.stdout, re.MULTILINE)
    return found[1] if found else None


def draft_landed(root: Path, base: str, item_id: str) -> bool:
    """A draft is on GitHub and the branch made from today's base adds nothing to the base: its content is in."""
    return (git(root, "show-ref", "--verify", "--quiet", f"refs/remotes/origin/upstream/{item_id}", check=False).returncode == 0
            and git(root, "diff", "--quiet", base, "HEAD", check=False).returncode == 0)


BOT_EMAIL = "41898282+github-actions[bot]@users.noreply.github.com"


def bot_only(root: Path, base: str) -> bool:
    authors = git(root, "log", "--format=%ae%n%ce", f"{base}..HEAD").stdout.split()
    return bool(authors) and set(authors) == {BOT_EMAIL}


def advance_branch(root: Path, base: str, item_id: str) -> str:
    branch = f"upstream/{item_id}"
    if git(root, "status", "--porcelain").stdout.strip():
        raise UpstreamError("Prepare requires a clean candidate checkout")
    current = git(root, "branch", "--show-current").stdout.strip()
    if current != branch:
        if git(root, "show-ref", "--verify", f"refs/heads/{branch}", check=False).returncode == 0:
            git(root, "switch", branch)
        elif git(root, "show-ref", "--verify", f"refs/remotes/origin/{branch}", check=False).returncode == 0:
            git(root, "switch", "--track", "-c", branch, f"origin/{branch}")
        else:
            git(root, "switch", "-c", branch, base)
    if git(root, "merge-base", "--is-ancestor", base, "HEAD", check=False).returncode == 0:
        return branch
    if bot_only(root, base):
        # Nobody has worked on this draft: take the base as it is and let the update be made again on top of it.
        # The old commits stay reachable, so the push is still a fast-forward.
        commit = git(root, "commit-tree", f"{base}^{{tree}}", "-p", "HEAD", "-p", base, "-m", f"[ryoku] Restart {item_id} from {base.removeprefix('origin/')}").stdout.strip()
        git(root, "reset", "--hard", commit)
        return branch
    merged = git(root, "merge", "--no-edit", base, check=False)
    if merged.returncode:
        conflicts = git(root, "diff", "--name-only", "--diff-filter=U").stdout.splitlines()
        generated = {"subshells/registry.json", f"subshells/{item_id}/manifest.json"}
        if conflicts and set(conflicts) <= generated:
            for path in conflicts:
                git(root, "restore", f"--source={base}", "--", path)
                git(root, "add", "--", path)
            git(root, "commit", "--no-edit")
        else:
            git(root, "merge", "--abort", check=False)
            raise UpstreamError("Base-branch merge conflicts require contributor review: " + ", ".join(conflicts))
    return branch


def check_policy(root: Path, base: str, item_id: str, current: Integration) -> None:
    import json
    baseline = Integration.parse(json.loads(git(root, "show", f"{base}:subshells/{item_id}/{CONFIG}").stdout))

    def policy(integration: Integration) -> dict:
        return integration.with_revisions({u.repo: "" for u in integration.upstreams})

    if policy(baseline) != policy(current):
        raise UpstreamError("Integration policy changed on the rolling branch; review it in the base branch first")


def commit_candidate(root: Path, item_id: str, candidate: str, blocked: bool) -> bool:
    git(root, "add", "--", f"subshells/{item_id}", "subshells/registry.json")
    if git(root, "diff", "--cached", "--quiet", check=False).returncode == 0:
        return False
    verb = "Review" if blocked else "Sync"
    git(root, "commit", "-m", f"[ryoku] {verb} {item_id} upstream {candidate[:12]}")
    return True


def publish_scope(root: Path, base: str, item_id: str) -> None:
    prefix = f"subshells/{item_id}/"
    paths = git(root, "diff", "--name-only", f"{base}...HEAD").stdout.splitlines()
    if any(not path.startswith(prefix) and path != "subshells/registry.json" for path in paths):
        raise UpstreamError("Rolling PR contains files outside its item scope")
    check_policy(root, base, item_id, Integration.load(root / "subshells" / item_id))
