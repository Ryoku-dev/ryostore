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

from .model import ANNOUNCEMENT, UpstreamError
from .report import inline, _many
from .repository import git, publish_scope


START = "<!-- ryoku-upstream:start -->"
END = "<!-- ryoku-upstream:end -->"
NOTICE = re.compile(r"<!-- ryoku-upstream-notice:(\S*) -->")
READY = re.compile(r"<!-- ryoku-upstream-ready:(\S*) -->")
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


class PullRequestRefused(GitHubError):
    """The branch is pushed and good; only opening the pull request was refused by the repository's Actions setting."""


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

    def _upsert(self, title: str, branch: str, base: str, body: str, existing: dict | None) -> dict:
        if existing:
            if body == (existing.get("body") or ""):
                return existing
            return self.request("PATCH", f"/repos/{self.repository}/pulls/{existing['number']}", {"body": body})
        try:
            return self._create(title, branch, base, body)
        except GitHubError as error:
            if error.code != 403:
                raise
            raise PullRequestRefused("POST", f"/repos/{self.repository}/pulls", 403, str(error).rstrip(".")
                                     + f". The update is ready on {branch}, but this repository does not let workflows open pull requests: "
                                     "turn on Settings > Actions > General > Allow GitHub Actions to create and approve pull requests, "
                                     f"or open it by hand at https://github.com/{self.repository}/compare/{base}...{branch}") from error

    def _create(self, title: str, branch: str, base: str, body: str) -> dict:
        return self.request("POST", f"/repos/{self.repository}/pulls", {"title": title, "head": branch, "base": base, "body": body, "draft": True, "maintainer_can_modify": True})

    def pull_request(self, item_id: str, branch: str, base: str, body: str) -> dict:
        existing = self.find_pull_request(branch, base)
        return self._upsert(f"Update {item_id}", branch, base, update_body(existing.get("body") or "" if existing else "", body), existing)

    def publish(self, root: Path, item_id: str, branch: str, base: str, body: str, title: str = "") -> dict:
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
        title = title or f"Update {item_id}"
        pr = self._upsert(title, branch, base, rendered, existing)
        if not dispatched:
            self.request("POST", f"/repos/{self.repository}/actions/workflows/check.yml/dispatches", {"ref": branch, "inputs": {"base": base}})
            pr = self.request("PATCH", f"/repos/{self.repository}/pulls/{pr['number']}", {"body": rendered + stamp})
        return pr

    def close_landed(self, root: Path, branch: str, base: str) -> str:
        """The draft's content reached the base by hand: close it and delete its branch, unless somebody pushed since."""
        seen = git(root, "rev-parse", f"origin/{branch}").stdout.strip()
        if self.request("GET", f"/repos/{self.repository}/git/ref/heads/{branch}")["object"]["sha"] != seen:
            return f"{branch} moved while this ran; the next run looks again"
        if pr := self.find_pull_request(branch, base):
            self.request("POST", f"/repos/{self.repository}/issues/{pr['number']}/comments",
                         {"body": f"This update is already on `{base}`, so the draft is closed."})
            self.request("PATCH", f"/repos/{self.repository}/pulls/{pr['number']}", {"state": "closed"})
        self.request("DELETE", f"/repos/{self.repository}/git/refs/heads/{branch}")
        return f"{branch}: its content is on {base}; the draft is closed and the branch deleted"

    def failures(self, run: str) -> tuple[dict[str, dict[str, str]], int, list[str]]:
        """What stopped each item in a run, as reason -> item -> job page, how many jobs it had, and which items ran."""
        jobs = self.request("GET", f"/repos/{self.repository}/actions/runs/{run}/jobs?per_page=100")["jobs"]
        done = [job for job in jobs if job["conclusion"] not in (None, "skipped")]
        found: dict[str, dict[str, str]] = {}
        for job in done:
            if job["conclusion"] == "success":
                continue
            name = job["name"].removeprefix("update (").removesuffix(")")
            notes = self.request("GET", f"/repos/{self.repository}/check-runs/{job['id']}/annotations")
            said = [note["message"] for note in notes if (note.get("title") or "").startswith("Upstream ")]
            reason = said[0] if said else f"The job ended as {job['conclusion']} without a word from the bot."
            found.setdefault(re.sub(rf"\b{re.escape(name)}\b", "<id>", reason), {})[name] = job["html_url"]
        return found, len(done), sorted(job["name"].removeprefix("update (").removesuffix(")") for job in done if job["name"].startswith("update ("))

    def ready_rows(self, items: list[str], base: str) -> list[dict]:
        """Items whose pushed branch waits for a pull request the bot was not allowed to open."""
        listed = self.request("GET", f"/repos/{self.repository}/pulls?state=open&per_page=100")
        open_heads = {pr.get("head", {}).get("ref") for pr in listed if isinstance(pr, dict)}
        rows = []
        for name in items:
            branch = f"upstream/{name}"
            if branch in open_heads:
                continue
            try:
                compare = self.request("GET", f"/repos/{self.repository}/compare/{urllib.parse.quote(base, safe='./')}...{branch}")
            except GitHubError as error:
                if error.code == 404:
                    continue
                raise
            if not isinstance(compare, dict) or not compare.get("ahead_by"):
                continue
            row = {"item": name, "branch": branch}
            try:
                # The contents answer of a file over 1 MB is empty; its blob is not.
                raw = self.request("GET", f"/repos/{self.repository}/contents/subshells/{name}/data/upstream/report.json?ref={branch}")
                raw = self.request("GET", f"/repos/{self.repository}/git/blobs/{raw['sha']}")
                report = json.loads(base64.b64decode(raw["content"]))
                row.update(commits=len(report["upstreamCommits"]), files=len({c["local"] for c in report["changes"] if c.get("local")}),
                           conflicts=len(report["conflicts"]), todo=len(report["todo"]))
            except (GitHubError, KeyError, ValueError, TypeError):
                pass
            rows.append(row)
        return rows

    def ready(self, rows: list[dict], base: str) -> str | None:
        """Keep one open issue listing updates the bot could not put up as pull requests."""
        issues = f"/repos/{self.repository}/issues"
        page = f"https://github.com/{self.repository}"
        open_issues = [row for row in self.request("GET", issues + "?state=open&creator=github-actions%5Bbot%5D&per_page=100")
                       if isinstance(row, dict) and "pull_request" not in row and READY.search(row.get("body") or "")]
        if not rows:
            for issue in open_issues:
                self.request("PATCH", f"{issues}/{issue['number']}", {"state": "closed", "state_reason": "completed"})
            return None
        title = "Upstream updates ready to open"
        lines = [f"<!-- ryoku-upstream-ready:{','.join(sorted(row['item'] for row in rows))} -->",
                 "These upstream updates are on their branches and checked, but this repository does not let the bot open pull requests. "
                 "Turn on Settings > Actions > General > Allow GitHub Actions to create and approve pull requests and the next run opens them itself.", "",
                 "| Subshell | What comes | Branch | Open it |", "| --- | --- | --- | --- |"]
        for row in rows:
            link = f"{page}/compare/{urllib.parse.quote(base, safe='./')}...{row['branch']}?expand=1&title={urllib.parse.quote('Update ' + row['item'])}"
            what = (f"{_many(row['commits'], 'commit')}, {_many(row['files'], 'port file')} touched, {_many(row['conflicts'], 'conflict')}, "
                    f"{_many(row['todo'], 'problem')} to fix" if "commits" in row else "its report could not be read")
            lines.append(f"| {inline(row['item'])} | {what} | `{row['branch']}` | [open pull request]({link}) |")
        body = "\n".join(lines) + "\n"
        if not open_issues:
            return self.request("POST", issues, {"title": title, "body": body})["html_url"]
        issue = open_issues[0]
        if body != issue.get("body"):
            self.request("PATCH", f"{issues}/{issue['number']}", {"body": body})
        return issue["html_url"]

    def notice(self, run: str, base: str) -> str:
        """Keep one open issue while the scheduled run fails: a red run nobody opens went unseen for two weeks."""
        issues = f"/repos/{self.repository}/issues"
        failed, total, items = self.failures(run)
        self.ready(self.ready_rows(items, base), base)
        names = sorted({name for items_by_reason in failed.values() for name in items_by_reason})
        opened = next((row for row in self.request("GET", issues + "?state=open&creator=github-actions%5Bbot%5D&per_page=100")
                       if "pull_request" not in row and NOTICE.search(row.get("body") or "")), None)
        page = f"https://github.com/{self.repository}"
        if not failed:
            if opened:
                self.request("POST", f"{issues}/{opened['number']}/comments", {"body": f"[This run]({page}/actions/runs/{run}) went through for every subshell."})
                self.request("PATCH", f"{issues}/{opened['number']}", {"state": "closed", "state_reason": "completed"})
            return "The run is green"
        lines = [f"<!-- ryoku-upstream-notice:{','.join(names)} -->",
                 f"[The last upstream run]({page}/actions/runs/{run}) failed in {len(names)} of {total} jobs. Updates for these subshells do not reach review until this is fixed.",
                 "The bot rewrites this issue after every full run and closes it when one is green.", ""]
        for reason, by_item in failed.items():
            lines += [f"**{inline(reason)}**", ""]
            for name, url in by_item.items():
                branch = f"upstream/{name}"
                lines.append(f"- [{inline(name)}]({url})" + (f": [open the pull request by hand]({page}/compare/{base}...{branch}?expand=1) with [this text]({page}/blob/{branch}/subshells/{name}/{ANNOUNCEMENT}?plain=1)"
                                                    if "upstream/<id>" in reason else ""))
            lines.append("")
        body = "\n".join(lines)
        if not opened:
            return self.request("POST", issues, {"title": "The upstream update bot is failing", "body": body})["html_url"]
        self.request("PATCH", f"{issues}/{opened['number']}", {"body": body})
        # An edited issue tells nobody, so newly failing items get a comment.
        if new := sorted(set(names) - set(NOTICE.search(opened["body"])[1].split(","))):
            self.request("POST", f"{issues}/{opened['number']}/comments", {"body": "Now failing too: " + ", ".join(map(inline, new)) + ". The reasons are in the list above."})
        return opened["html_url"]
