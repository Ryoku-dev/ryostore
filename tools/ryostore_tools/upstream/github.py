from __future__ import annotations

import base64
import json
import os
from pathlib import Path
import re
import subprocess
import urllib.error
import urllib.parse
import urllib.request

from .model import UpstreamError
from .repository import git, publish_scope


START = "<!-- ryoku-upstream:start -->"
END = "<!-- ryoku-upstream:end -->"
CHECK_STAMP = re.compile(r"(?m)^<!-- ryoku-upstream-ci:[0-9a-f]{40} -->\n?")


def update_body(existing: str, generated: str) -> str:
    block = START + "\n" + generated + "\n" + END
    if START in existing and END in existing:
        before, tail = existing.split(START, 1)
        _, after = tail.split(END, 1)
        return before + block + after
    return block + ("\n\n" + existing if existing else "")


class GitHubError(UpstreamError):
    def __init__(self, method: str, path: str, code: int, message: str):
        super().__init__(f"GitHub refused {method} {path.split('?')[0]} ({code}): {message}")
        self.code = code


class GitHub:
    def __init__(self, repository: str, token: str):
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repository) or not token:
            raise UpstreamError("Repository and bot token are required for publication")
        self.repository, self.token = repository, token

    def request(self, method: str, path: str, value=None):
        data = json.dumps(value).encode() if value is not None else None
        url = "https://api.github.com" + path
        request = urllib.request.Request(url, data=data, method=method, headers={"Authorization": "Bearer " + self.token, "Accept": "application/vnd.github+json", "User-Agent": "Ryoku-upstream-maintenance", "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(request, timeout=45) as response:
                content = response.read()
        except urllib.error.HTTPError as error:
            try:
                message = str(json.loads(error.read()).get("message", error.reason))
            except (ValueError, AttributeError):
                message = str(error.reason)
            raise GitHubError(method, path, error.code, message) from error
        return json.loads(content) if content else None

    def find_pull_request(self, branch: str, base: str) -> dict | None:
        owner = self.repository.split("/")[0]
        query = urllib.parse.urlencode({"state": "open", "head": owner + ":" + branch, "per_page": 100})
        existing = self.request("GET", f"/repos/{self.repository}/pulls?{query}")
        if len(existing) > 1:
            raise UpstreamError("More than one rolling upstream PR exists")
        pr = existing[0] if existing else None
        if pr and pr.get("base", {}).get("ref") != base:
            raise UpstreamError("Rolling head already has a PR for another base; finish or close it before changing bases")
        return pr

    def _upsert(self, item_id: str, branch: str, base: str, body: str, existing: dict | None) -> dict:
        if existing:
            if body == (existing.get("body") or ""):
                return existing
            return self.request("PATCH", f"/repos/{self.repository}/pulls/{existing['number']}", {"body": body})
        try:
            return self._create(item_id, branch, base, body)
        except GitHubError as error:
            if error.code != 403:
                raise
            raise UpstreamError(f"{error}. The update is ready on {branch}, but this repository does not let workflows open pull requests: "
                                "turn on Settings > Actions > General > Allow GitHub Actions to create and approve pull requests, "
                                f"or open it by hand at https://github.com/{self.repository}/compare/{base}...{branch}") from error

    def _create(self, item_id: str, branch: str, base: str, body: str) -> dict:
        return self.request("POST", f"/repos/{self.repository}/pulls", {"title": f"[upstream] Update {item_id}", "head": branch, "base": base, "body": body, "draft": True, "maintainer_can_modify": True})

    def pull_request(self, item_id: str, branch: str, base: str, body: str) -> dict:
        existing = self.find_pull_request(branch, base)
        return self._upsert(item_id, branch, base, update_body(existing.get("body") or "" if existing else "", body), existing)

    def publish(self, root: Path, item_id: str, branch: str, base: str, body: str) -> dict:
        if not re.fullmatch(r"[a-z][a-z0-9-]{1,30}", item_id) or branch != f"upstream/{item_id}":
            raise UpstreamError("Unexpected upstream publication branch")
        publish_scope(root, f"origin/{base}", item_id)
        existing = self.find_pull_request(branch, base)
        head = git(root, "rev-parse", "HEAD").stdout.strip()
        changed = not existing or existing.get("head", {}).get("sha") != head
        if changed and existing and not existing["draft"]:
            outcome = self.request("POST", "/graphql", {"query": "mutation($id:ID!){convertPullRequestToDraft(input:{pullRequestId:$id}){pullRequest{id}}}", "variables": {"id": existing["node_id"]}})
            if not outcome or outcome.get("errors"):
                raise UpstreamError("Could not return the existing PR to draft before updating it")
        if changed:
            encoded = base64.b64encode(("x-access-token:" + self.token).encode()).decode()
            env = os.environ.copy()
            env.update(GIT_CONFIG_COUNT="1", GIT_CONFIG_KEY_0="http.https://github.com/.extraheader", GIT_CONFIG_VALUE_0="AUTHORIZATION: basic " + encoded, GIT_TERMINAL_PROMPT="0")
            result = subprocess.run(["git", "-C", str(root), "push", f"https://github.com/{self.repository}.git", f"HEAD:refs/heads/{branch}"], capture_output=True, text=True, env=env)
            if result.returncode:
                raise UpstreamError("Rolling branch push refused; remote contributor commits were not overwritten")
        previous_body = existing.get("body") or "" if existing else ""
        stamp = f"<!-- ryoku-upstream-ci:{head} -->\n"
        dispatched = stamp.rstrip() in previous_body.splitlines()
        rendered = CHECK_STAMP.sub("", update_body(previous_body, body)).rstrip() + "\n"
        if dispatched:
            rendered += stamp
        pr = self._upsert(item_id, branch, base, rendered, existing)
        if not dispatched:
            self.request("POST", f"/repos/{self.repository}/actions/workflows/check.yml/dispatches", {"ref": branch, "inputs": {"base": base}})
            pr = self.request("PATCH", f"/repos/{self.repository}/pulls/{pr['number']}", {"body": rendered + stamp})
        return pr
