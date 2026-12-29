"""Privileged PR handling reads GitHub data only; it never runs a contribution's code."""

from __future__ import annotations

import base64
from dataclasses import replace
from datetime import datetime, timedelta, timezone
import re
import tomllib
from urllib.error import HTTPError
from urllib.parse import quote, urlencode

from .standards import REPO_PATTERN
from .upstream.github import GitHubError
from .submissions import OFFICIAL_CLAIM, OFFICIAL_CLASS, SUPPORT_LOOK, SUPPORT_REFUSED, Decision, _uploaded_image, evaluate, repo_section, repository_image, screenshot_references


CONTEXT = "Ryostore submission standards"
ADULT_LABEL = "declined: adult-content"
REVIEW_LABEL = "needs-content-review"
FAILING_LABEL = "checks failing"
FAILED = {"failure", "timed_out", "startup_failure"}
DAYS_TO_FIX = 7
# Only these close a pull request that breaks the rules. An update is pushed before its form is
# edited, so for a moment every update looks wrong; later failures get DAYS_TO_FIX instead.
HANDED_IN = {"opened", "reopened", "ready_for_review"}
# every pull request goes to the first; the second is generated from the pins in STABLE_FILE
UNSTABLE, STABLE, STABLE_FILE = "unstable-dev", "main", "stable.json"


def ensure_labels(client, repository: str, definitions: list[dict]):
    gate = Gate(client, repository, "")
    existing = {label["name"]: label for label in gate.pages(gate.prefix + "/labels")}
    for definition in definitions:
        old = existing.get(definition["name"])
        if old is None:
            client.request("POST", gate.prefix + "/labels", definition)
        elif any(old.get(key) != value for key, value in definition.items()):
            client.request("PATCH", gate.prefix + "/labels/" + quote(definition["name"], safe=""), definition)


class Gate:
    def __init__(self, client, repository: str, run_url: str, support: tuple[str, str] = ("", "")):
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repository):
            raise ValueError("Invalid repository")
        self.client, self.repository, self.run_url = client, repository, run_url
        self.prefix = f"/repos/{repository}"
        self.permissions: dict[str, bool] = {}
        self.last_edit: datetime | None = None
        self.labels_only = False
        self.handed_in = False
        # the read-only support job's verdict and the commit it is about
        self.support = support

    def pages(self, path: str) -> list[dict]:
        rows = []
        for page in range(1, 101):
            separator = "&" if "?" in path else "?"
            batch = self.client.request("GET", path + f"{separator}per_page=100&page={page}")
            if not isinstance(batch, list):
                raise ValueError("GitHub returned an invalid list")
            rows.extend(batch)
            if len(batch) < 100:
                return rows
        raise ValueError("GitHub list exceeded the validation limit")

    def maintainer(self, login: str) -> bool:
        if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9-]{0,38}", login):
            return False
        if login not in self.permissions:
            value = self.client.request("GET", self.prefix + f"/collaborators/{login}/permission")
            self.permissions[login] = value.get("permission") in {"admin", "maintain", "write"}
        return self.permissions[login]

    def status(self, head: str, state: str, description: str):
        self.client.request("POST", self.prefix + f"/statuses/{head}", {
            "state": state, "context": CONTEXT, "description": description[:140], "target_url": self.run_url,
        })

    def content(self, repository: str, path: str, ref: str):
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repository) or not re.fullmatch(r"[a-f0-9]{40}", ref):
            raise ValueError("Invalid pinned repository reference")
        try:
            return self.client.request("GET", f"/repos/{repository}/contents/{quote(path, safe='/')}?{urlencode({'ref': ref})}")
        except (HTTPError, GitHubError) as error:
            if error.code == 404:
                return None
            raise

    def metadata(self, repository: str, path: str, ref: str):
        value = self.content(repository, path, ref)
        if value is None:
            return None
        if value.get("type") != "file" or value.get("encoding") != "base64" or value.get("size", 65537) > 65536:
            raise ValueError(f"{path}: metadata must be a small regular TOML file")
        text = base64.b64decode("".join(value["content"].split()), validate=True).decode("utf-8")
        data = tomllib.loads(text)
        if type(data.get("official", False)) is not bool:
            raise ValueError(f"{path}: official must be a boolean")
        return data

    def tree(self, repository: str, sha: str) -> dict[str, tuple[str, str]]:
        """Each file in a git tree as (mode, blob). Equal trees hold the same bytes."""
        value = self.client.request("GET", f"/repos/{repository}/git/trees/{sha}?recursive=1")
        if value.get("truncated"):
            raise ValueError(f"{repository} is too large to compare")
        return {
            row["path"]: (row["mode"], row["sha"]) for row in value["tree"]
            if row["type"] != "tree" and not row["path"].startswith(".") and row["path"] != "manifest.json"
        }

    def copy_problems(self, product: str, repo: str, body: str, head_repo: str, head: str) -> list[str]:
        """What people read in the author's repo has to be what the Store installs."""
        match, (_, commit) = REPO_PATTERN.fullmatch(repo), repo_section(body)
        if match is None or not commit:
            return []  # already reported by evaluate
        author_repo = repo.removeprefix("https://github.com/")
        try:
            theirs = self.tree(author_repo, commit)
        except (HTTPError, GitHubError) as error:
            if error.code in {404, 409, 422}:
                return [f"Repo: {author_repo} is not public, or has no commit {commit[:7]}"]
            raise
        folder = next(row["sha"] for row in self.content(head_repo, "subshells", head) if row["path"] == product)
        ours = self.tree(head_repo, folder)
        different = sorted(path for path in theirs.keys() | ours.keys() if theirs.get(path) != ours.get(path))
        if not different:
            return []
        shown = ", ".join(different[:5]) + (f" and {len(different) - 5} more" if len(different) > 5 else "")
        return [f"{product} is not the same as your repo at {commit[:7]}: {shown}. Run ryostore submit again"]

    def support_problems(self, number: int, head: str, author: str) -> list[str]:
        """No verdict, or one about another commit, is never a yes."""
        verdict, about = self.support
        if about == head and verdict == "ok":
            return []
        if about == head and verdict == "refused":
            return [SUPPORT_REFUSED]
        return [] if self.approved(number, head, author) else [SUPPORT_LOOK]

    def rice_owner_problems(self, product: str, head_repo: str, head: str, base: str, author: str) -> list[str]:
        """A rice is updated by the person who sent it."""
        if self.maintainer(author):
            return []
        path = product + "/item.toml"
        owners = [str(about.get("github", "")) for about in (self.metadata(head_repo, path, head), self.metadata(self.repository, path, base)) if about]
        return [] if owners and all(owner.casefold() == author.casefold() for owner in owners) else [f"{path}: github must be {author}, who sent this; another person's rice is theirs to change"]

    def approved(self, number: int, head: str, author: str) -> bool:
        latest = {}
        for review in self.pages(self.prefix + f"/pulls/{number}/reviews"):
            if review.get("state") in {"APPROVED", "CHANGES_REQUESTED", "DISMISSED"}:
                latest[review["user"]["login"]] = review
        return any(
            login.casefold() != author.casefold() and review.get("state") == "APPROVED"
            and review.get("commit_id") == head and not self.stale_review(review) and self.maintainer(login)
            for login, review in latest.items()
        )

    def edited_at(self, number: int) -> datetime | None:
        owner, name = self.repository.split("/")
        response = self.client.request("POST", "/graphql", {
            "query": "query($owner:String!,$name:String!,$number:Int!){repository(owner:$owner,name:$name){pullRequest(number:$number){lastEditedAt}}}",
            "variables": {"owner": owner, "name": name, "number": number},
        })
        if not response or response.get("errors"):
            raise ValueError("Cannot read the PR evidence edit timestamp")
        value = response["data"]["repository"]["pullRequest"]["lastEditedAt"]
        return self.timestamp(value) if value else None

    @staticmethod
    def timestamp(value: str) -> datetime:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
        if parsed.tzinfo is None:
            raise ValueError("GitHub returned a timestamp without a timezone")
        return parsed

    def stale_review(self, review: dict) -> bool:
        return self.last_edit is not None and (
            not review.get("submitted_at") or self.timestamp(review["submitted_at"]) <= self.last_edit
        )

    def invalidate_approvals(self, number: int):
        self.last_edit = self.edited_at(number)
        if self.last_edit is None:
            return
        for review in self.pages(self.prefix + f"/pulls/{number}/reviews"):
            if review.get("state") == "APPROVED" and self.stale_review(review):
                self.client.request("PUT", self.prefix + f"/pulls/{number}/reviews/{int(review['id'])}/dismissals", {
                    "message": "Submission evidence was edited; review the current PR body and screenshots before approving again.",
                })

    def confirmed_adult(self, number: int) -> bool:
        confirmed = False
        for entry in self.pages(self.prefix + f"/issues/{number}/events"):
            if entry.get("label", {}).get("name") != ADULT_LABEL:
                continue
            actor = entry.get("actor", {}).get("login", "")
            if entry.get("event") == "labeled" and (actor == "github-actions[bot]" or self.maintainer(actor)):
                confirmed = True
            elif entry.get("event") == "unlabeled" and self.maintainer(actor):
                confirmed = False
        return confirmed

    def run(self, event: dict) -> Decision:
        number = int(event.get("number") or event.get("pull_request", {}).get("number") or event.get("inputs", {}).get("number", 0))
        if number <= 0:
            raise ValueError("A positive pull request number is required")
        pr = self.client.request("GET", self.prefix + f"/pulls/{number}")
        head = pr["head"]["sha"]
        if not re.fullmatch(r"[a-f0-9]{40}", head) or pr["base"]["repo"]["full_name"].casefold() != self.repository.casefold():
            raise ValueError("PR does not belong to this repository")
        self.labels_only = bool(pr.get("merged"))
        if self.labels_only:
            return self.inspect(number, pr)
        self.status(head, "pending", "Checking contribution evidence and origin")
        # a maintainer who reopens one wants it open
        self.handed_in = event.get("action") in HANDED_IN and not self.maintainer(event.get("sender", {}).get("login", ""))
        try:
            return self.inspect(number, pr)
        except Exception:
            self.status(head, "failure", "Submission validation could not complete; see workflow log")
            raise

    def inspect(self, number: int, pr: dict) -> Decision:
        head, body = pr["head"]["sha"], pr.get("body") or ""
        author = pr["user"]["login"]
        declaration = evaluate(body, head, author, [])
        if declaration.adult:
            return self.finish(number, pr, declaration)
        if self.confirmed_adult(number):
            return self.finish(number, pr, replace(declaration, adult=True, problems=declaration.problems + ("Prohibited 18+ content was previously declined; only a maintainer can clear that decision",)))
        if self.labels_only:
            self.last_edit = self.edited_at(number)
        else:
            self.invalidate_approvals(number)
        head_repo = (pr["head"]["repo"] or {}).get("full_name")
        if not head_repo:
            raise ValueError("Cannot inspect an unavailable fork")
        base, target = pr["base"]["sha"], pr["base"].get("ref")
        if target == STABLE:
            return self.finish(number, pr, Decision("community", (), (
                f"{STABLE} is built from {STABLE_FILE} and takes no pull requests. Edit, next to the title, then pick {UNSTABLE} as the base",
            ), False, False))
        files = self.pages(self.prefix + f"/pulls/{number}/files")
        if len(files) != pr["changed_files"] or len(files) >= 3000:
            raise ValueError("Cannot validate an incomplete PR file list")
        paths = [file["filename"] for file in files]
        paths += [file["previous_filename"] for file in files if file.get("previous_filename")]
        if paths == [STABLE_FILE]:
            # A promotion needs no form; the item was checked when it landed. Contributors cannot
            # promote themselves: a maintainer approves this head. A maintainer's own pin passes
            # here; the code owner's review is the unstable-dev ruleset's job, not this gate's.
            if self.maintainer(author) or self.approved(number, head, author):
                return self.finish(number, pr, Decision("promotion", (), (), False, False))
            return self.finish(number, pr, Decision("promotion", (), ("A promotion to stable needs a code owner's approval of this commit",), False, False))
        title = pr.get("title") or ""
        preliminary = evaluate(body, head, author, paths)
        promotions, missing, repos = [], self.support_problems(number, head, author), {}
        added_origins, updated_origins = set(), set()
        # Membership belongs to the PR author, not the person who triggered a rerun.
        member_can_classify = pr.get("author_association") == "MEMBER"
        if STABLE_FILE in paths:
            missing.append(f"{STABLE_FILE}: promote items in a pull request of their own")
        if any(path.startswith("measurements/") for path in paths) and not self.maintainer(author):
            missing.append("measurements/: leave it out, the Store measures every version in its own lab")
        for product in preliminary.products:
            if product.startswith("rices/"):
                missing.extend(self.rice_owner_problems(product, head_repo, head, base, author))
            if not product.startswith("subshells/"):
                continue
            path = product + "/item.toml"
            new = self.metadata(head_repo, path, head)
            old = self.metadata(self.repository, path, base)
            if new is None and any(f["filename"].startswith(product + "/") and f["status"] != "removed" for f in files):
                missing.append(f"{path}: item metadata is missing")
            repos[product] = str(new.get("repo", "")) or ("" if old is None else None) if new else None
            if repos[product]:
                missing.extend(self.copy_problems(product, repos[product], body, head_repo, head))
            if new:
                origins = added_origins if old is None else updated_origins
                if new.get("origin") == "ryoku-original":
                    origins.add("original")
                elif new.get("upstream"):
                    origins.add("upstream")
            if new and new.get("official", False) and not (old or {}).get("official", False):
                promotions.append(product)
                if old is not None:
                    # Taking over an existing community item still needs a maintainer.
                    member_can_classify = False
        allowed = member_can_classify or self.maintainer(author) or self.approved(number, head, author)
        identities = {}
        refs = screenshot_references(body)
        if len(refs) > 100:
            raise ValueError("Limit the PR to 100 screenshot references")
        for ref in refs:
            if _uploaded_image(ref):
                identities[ref] = ref
                continue
            path = repository_image(ref, head_repo, head)
            value = self.content(head_repo, path, head) if path else None
            identities[ref] = value.get("sha") if value and value.get("type") == "file" and 0 < value.get("size", 0) <= 20 * 1024 * 1024 else None
        decision = evaluate(body, head, author, paths, official_allowed=allowed, official_promotions=tuple(promotions), screenshot_ids=identities, title=title, repos=repos)
        if missing:
            decision = replace(decision, problems=decision.problems + tuple(missing))
        return self.finish(number, pr, decision, added_origins or updated_origins)

    def finish(self, number: int, pr: dict, decision: Decision, origins: set[str] | None = None) -> Decision:
        head, body, base = pr["head"]["sha"], pr.get("body") or "", pr["base"]["sha"]
        labels = {label["name"] for label in pr["labels"]}
        fresh = self.client.request("GET", self.prefix + f"/pulls/{number}")
        if (fresh["head"]["sha"], fresh.get("body") or "", fresh["base"]["sha"], fresh.get("title")) != (head, body, base, pr.get("title")) or (not decision.adult and self.edited_at(number) != self.last_edit):
            if self.labels_only:
                raise ValueError("PR changed during label refresh")
            decision = replace(decision, problems=decision.problems + ("PR changed during validation; the latest event must be checked",))
            self.status(head, "failure", "PR changed during validation; wait for its latest check")
            return decision
        if not self.labels_only and not decision.adult and any(
            other["number"] != number and other["head"]["sha"] == head
            for other in self.pages(self.prefix + "/pulls?state=open")
        ):
            decision = replace(decision, problems=decision.problems + ("Close the duplicate: another open PR shares this head commit and its status",))
        wanted = {decision.origin} | (origins or set())
        for label in ("community", "official", "original", "upstream"):
            if label in wanted and label not in labels:
                self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [label]})
            elif label not in wanted and label in labels:
                self.client.request("DELETE", self.prefix + f"/issues/{number}/labels/{label}")
        if self.labels_only:
            return decision
        if decision.sensitive and REVIEW_LABEL not in labels:
            self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [REVIEW_LABEL]})
        if decision.adult:
            if ADULT_LABEL not in labels:
                self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [ADULT_LABEL]})
            if fresh["state"] != "closed":
                self.client.request("PATCH", self.prefix + f"/pulls/{number}", {"state": "closed"})
        self.status(head, "failure" if decision.problems else "success", "Submission requirements missing; see workflow summary" if decision.problems else "Evidence complete; CODEOWNER approval and catalogue checks are still required")
        self.turn_away(number, fresh, decision)
        return decision

    def turn_away(self, number: int, pr: dict, decision: Decision):
        """Close a contributor's pull request that breaks CONTRIBUTING.md, and say what to fix."""
        broken = [problem for problem in dict.fromkeys(decision.problems) if problem not in {OFFICIAL_CLASS, OFFICIAL_CLAIM, SUPPORT_LOOK}]
        # GitHub cannot change the base of a closed one, so a pull request to main stays open to fix that
        if (not self.handed_in or not broken or decision.adult or decision.origin == "promotion" or pr["state"] != "open"
                or pr.get("draft") or pr["base"].get("ref") == STABLE
                or pr["user"].get("type") == "Bot" or self.maintainer(pr["user"]["login"])):
            return
        # as code, so a file name in a problem cannot ping people or add links
        rows = ["- `" + " ".join(problem.replace("`", "").split())[:300] + "`" for problem in broken[:20]]
        rows += [f"- and {len(broken) - 20} more"] if len(broken) > 20 else []
        self.client.request("POST", self.prefix + f"/issues/{number}/comments", {"body": "\n".join([
            f"Thank you for sending this. It does not follow the [contributing rules](https://github.com/{self.repository}/blob/{UNSTABLE}/CONTRIBUTING.md) yet, so it was closed automatically. Please fix this:",
            "", *rows, "",
            "Then run `ryostore submit` again, or edit this pull request and press **Reopen**. Your work is not lost. Still working on it? Open it as a draft, and it stays open.",
        ])})
        self.client.request("PATCH", self.prefix + f"/pulls/{number}", {"state": "closed"})

    def checks(self, head: str) -> str:
        """failing, pending or passing, over the newest of each status and check run on a commit."""
        states = {status["context"]: status["state"] for status in reversed(self.pages(self.prefix + f"/commits/{head}/statuses"))}
        page = self.client.request("GET", self.prefix + f"/commits/{head}/check-runs?filter=latest&per_page=100")
        # An edited description runs the check again in a new suite, and the old failure stays listed.
        newest = {run.get("name"): run for run in sorted(page["check_runs"], key=lambda run: run.get("id", 0))}
        runs = [(run["status"], run["conclusion"]) for run in newest.values()]
        if set(states.values()) & {"failure", "error"} or any(conclusion in FAILED for _, conclusion in runs):
            return "failing"
        if "pending" in states.values() or any(status != "completed" for status, _ in runs) or not (states or runs):
            return "pending"
        return "passing"

    def failing_since(self, number: int) -> datetime | None:
        dates = [
            self.timestamp(event["created_at"]) for event in self.pages(self.prefix + f"/issues/{number}/events")
            if event.get("event") == "labeled" and event.get("label", {}).get("name") == FAILING_LABEL
        ]
        return max(dates, default=None)

    def deadlines(self, now: datetime | None = None) -> list[str]:
        """People have a week to fix a failing check. Run daily."""
        now = now or datetime.now(timezone.utc)
        done = []
        for pr in self.pages(self.prefix + "/pulls?state=open"):
            number, author = pr["number"], pr["user"]
            if author.get("type") == "Bot" or self.maintainer(author["login"]):
                continue
            issue = self.prefix + f"/issues/{number}"
            marked = any(label["name"] == FAILING_LABEL for label in pr["labels"])
            state = self.checks(pr["head"]["sha"])
            if state == "passing" and marked:
                self.client.request("DELETE", issue + "/labels/" + quote(FAILING_LABEL))
                done.append(f"#{number}: passes again")
            elif state == "failing" and not marked:
                last = now + timedelta(days=DAYS_TO_FIX)
                self.client.request("POST", issue + "/labels", {"labels": [FAILING_LABEL]})
                self.client.request("POST", issue + "/comments", {"body": (
                    f"A check failed. Please fix it by {last.day} {last:%B}, or this pull request closes. The failed check's log says what is wrong.\n\n"
                    "Change your repo, run `ryostore test` on it again, then `ryostore submit`."
                )})
                done.append(f"#{number}: failing, closes after {last:%Y-%m-%d}")
            elif state == "failing" and (since := self.failing_since(number)) and now - since >= timedelta(days=DAYS_TO_FIX):
                self.client.request("POST", issue + "/comments", {"body": (
                    "Closing this, because the checks have been failing for a week. Your work is safe in your own repo: "
                    "once it is fixed, run `ryostore submit` again and it opens a new pull request."
                )})
                self.client.request("PATCH", self.prefix + f"/pulls/{number}", {"state": "closed"})
                done.append(f"#{number}: closed")
        return done
