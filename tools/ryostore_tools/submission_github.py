"""Privileged PR handling reads GitHub data only; it never runs a contribution's code."""

from __future__ import annotations

import base64
from dataclasses import replace
from datetime import datetime
import re
import tomllib
from urllib.error import HTTPError
from urllib.parse import quote, urlencode

from .submissions import Decision, _uploaded_image, evaluate, repository_image, screenshot_references


CONTEXT = "Ryostore submission standards"
ADULT_LABEL = "declined: adult-content"
REVIEW_LABEL = "needs-content-review"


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
    def __init__(self, client, repository: str, run_url: str):
        if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", repository):
            raise ValueError("Invalid repository")
        self.client, self.repository, self.run_url = client, repository, run_url
        self.prefix = f"/repos/{repository}"
        self.permissions: dict[str, bool] = {}
        self.last_edit: datetime | None = None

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
        except HTTPError as error:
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
        self.status(head, "pending", "Checking contribution evidence and origin")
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
        self.invalidate_approvals(number)
        head_repo = (pr["head"]["repo"] or {}).get("full_name")
        if not head_repo:
            raise ValueError("Cannot inspect an unavailable fork")
        base = pr["base"]["sha"]
        files = self.pages(self.prefix + f"/pulls/{number}/files")
        if len(files) != pr["changed_files"] or len(files) >= 3000:
            raise ValueError("Cannot validate an incomplete PR file list")
        paths = [file["filename"] for file in files]
        paths += [file["previous_filename"] for file in files if file.get("previous_filename")]
        preliminary = evaluate(body, head, author, paths)
        promotions, missing = [], []
        for product in preliminary.products:
            if not product.startswith("subshells/"):
                continue
            path = product + "/item.toml"
            new = self.metadata(head_repo, path, head)
            old = self.metadata(self.repository, path, base)
            if new is None and any(f["filename"].startswith(product + "/") and f["status"] != "removed" for f in files):
                missing.append(f"{path}: item metadata is missing")
            if new and new.get("official", False) and not (old or {}).get("official", False):
                promotions.append(product)
        allowed = self.maintainer(author) or self.approved(number, head, author)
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
        decision = evaluate(body, head, author, paths, official_allowed=allowed, official_promotions=tuple(promotions), screenshot_ids=identities)
        if missing:
            decision = replace(decision, problems=decision.problems + tuple(missing))
        return self.finish(number, pr, decision)

    def finish(self, number: int, pr: dict, decision: Decision) -> Decision:
        head, body, base = pr["head"]["sha"], pr.get("body") or "", pr["base"]["sha"]
        labels = {label["name"] for label in pr["labels"]}
        fresh = self.client.request("GET", self.prefix + f"/pulls/{number}")
        if (fresh["head"]["sha"], fresh.get("body") or "", fresh["base"]["sha"]) != (head, body, base) or (not decision.adult and self.edited_at(number) != self.last_edit):
            decision = replace(decision, problems=decision.problems + ("PR changed during validation; the latest event must be checked",))
            self.status(head, "failure", "PR changed during validation; wait for its latest check")
            return decision
        if not decision.adult and any(
            other["number"] != number and other["head"]["sha"] == head
            for other in self.pages(self.prefix + "/pulls?state=open")
        ):
            decision = replace(decision, problems=decision.problems + ("Close the duplicate: another open PR shares this head commit and its status",))
        for origin in ("community", "official"):
            if origin == decision.origin and origin not in labels:
                self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [origin]})
            elif origin != decision.origin and origin in labels:
                self.client.request("DELETE", self.prefix + f"/issues/{number}/labels/{origin}")
        if decision.sensitive and REVIEW_LABEL not in labels:
            self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [REVIEW_LABEL]})
        if decision.adult:
            if ADULT_LABEL not in labels:
                self.client.request("POST", self.prefix + f"/issues/{number}/labels", {"labels": [ADULT_LABEL]})
            if fresh["state"] != "closed":
                self.client.request("PATCH", self.prefix + f"/pulls/{number}", {"state": "closed"})
        self.status(head, "failure" if decision.problems else "success", "Submission requirements missing; see workflow summary" if decision.problems else "Evidence complete; CODEOWNER approval and catalogue checks are still required")
        return decision
