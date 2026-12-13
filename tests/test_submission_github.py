from __future__ import annotations

import base64
import copy
from pathlib import Path
import sys
import unittest
from urllib.error import HTTPError

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

from ryostore_tools.submission_github import Gate
from test_submissions import BODY, HEAD


REPO = "example/store"
PREFIX = f"/repos/{REPO}"


class API:
    def __init__(self, body=BODY, files=None):
        self.pr = {"number": 12, "state": "open", "body": body, "user": {"login": "contributor"},
                   "head": {"sha": HEAD, "repo": {"full_name": "contributor/store"}},
                   "base": {"sha": "b" * 40, "repo": {"full_name": REPO}}, "labels": [],
                   "changed_files": len(files or [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}])}
        self.files = files or [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}]
        self.permissions = {"maintainer": "write", "contributor": "read", "triager": "triage"}
        self.reviews = []
        self.events = []
        self.calls = []
        self.head_toml = 'id = "clock"\n'
        self.base_toml = 'id = "clock"\n'
        self.changed_during_run = False
        self.pr_reads = 0
        self.last_edited = None
        self.other_prs = []
        self.dismissal_refused = False

    def request(self, method, path, value=None):
        self.calls.append((method, path, copy.deepcopy(value)))
        if method == "GET":
            if path == PREFIX + "/pulls/12":
                self.pr_reads += 1
                result = copy.deepcopy(self.pr)
                if self.changed_during_run and self.pr_reads > 1:
                    result["head"]["sha"] = "c" * 40
                return result
            if "/collaborators/" in path:
                return {"permission": self.permissions.get(path.split("/")[-2], "read")}
            if "/pulls/12/files?" in path:
                return copy.deepcopy(self.files)
            if "/pulls/12/reviews?" in path:
                return copy.deepcopy(self.reviews)
            if "/issues/12/events?" in path:
                return copy.deepcopy(self.events)
            if path.startswith(PREFIX + "/pulls?"):
                return copy.deepcopy(self.other_prs)
            if "/contents/subshells/clock/item.toml?" in path:
                text = self.head_toml if path.startswith("/repos/contributor/store/") else self.base_toml
                if text is None:
                    return None
                return {"type": "file", "encoding": "base64", "size": len(text), "content": base64.b64encode(text.encode()).decode()}
            raise AssertionError(f"Unexpected API read: {path}")
        if method == "POST" and path == "/graphql":
            return {"data": {"repository": {"pullRequest": {"lastEditedAt": self.last_edited}}}}
        if method == "POST" and path == PREFIX + "/issues/12/labels":
            for label in value["labels"]:
                if not any(l["name"] == label for l in self.pr["labels"]):
                    self.pr["labels"].append({"name": label})
                    self.events.append({"id": len(self.events) + 1, "event": "labeled", "label": {"name": label}, "actor": {"login": "github-actions[bot]"}})
        if method == "PATCH" and path == PREFIX + "/pulls/12":
            self.pr.update(value)
        if method == "PUT" and "/reviews/" in path and path.endswith("/dismissals"):
            if self.dismissal_refused:
                raise HTTPError("https://api.github.com" + path, 403, "Dismissal restricted", {}, None)
            review_id = int(path.split("/")[-2])
            for review in self.reviews:
                if review["id"] == review_id:
                    review["state"] = "DISMISSED"
        return {}


class GateTests(unittest.TestCase):
    def run_gate(self, api, **event):
        payload = {"number": 12, "action": "opened", "sender": {"login": "contributor"}, **event}
        return Gate(api, REPO, "https://github.com/example/store/actions/runs/123").run(payload)

    def statuses(self, api):
        return [value for method, path, value in api.calls if method == "POST" and "/statuses/" in path]

    def test_community_form_is_labeled_and_checked_on_the_pr_head(self):
        api = API()
        result = self.run_gate(api)
        self.assertEqual(result.problems, ())
        self.assertIn({"name": "community"}, api.pr["labels"])
        self.assertEqual(self.statuses(api)[-1]["state"], "success")
        self.assertTrue(any(path == PREFIX + "/statuses/" + HEAD for _, path, _ in api.calls))

    def test_read_only_collaborator_cannot_claim_official(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.head_toml = 'official = true\n'
        result = self.run_gate(api)
        self.assertTrue(result.problems)
        self.assertEqual(result.origin, "community")
        self.assertEqual(self.statuses(api)[-1]["state"], "failure")

    def test_current_maintainer_review_can_authorize_official_promotion(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.head_toml = 'official = true\n'
        api.reviews = [{"id": 1, "state": "APPROVED", "commit_id": HEAD, "user": {"login": "maintainer"}}]
        result = self.run_gate(api, action="labeled", label={"name": "official"}, sender={"login": "maintainer"})
        self.assertEqual(result.problems, ())
        self.assertEqual(result.origin, "official")

    def test_stale_or_withdrawn_review_does_not_authorize_official(self):
        for reviews in (
            [{"id": 1, "state": "APPROVED", "commit_id": "d" * 40, "user": {"login": "maintainer"}}],
            [{"id": 1, "state": "APPROVED", "commit_id": HEAD, "user": {"login": "maintainer"}}, {"id": 2, "state": "CHANGES_REQUESTED", "commit_id": HEAD, "user": {"login": "maintainer"}}],
        ):
            with self.subTest(reviews=reviews):
                api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
                api.reviews = reviews
                self.assertTrue(self.run_gate(api).problems)

    def test_editing_evidence_dismisses_existing_approval_before_checking_official_claim(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.last_edited = "2026-11-29T02:00:00Z"
        api.reviews = [{"id": 9, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-11-29T01:00:00Z", "user": {"login": "maintainer"}}]
        result = self.run_gate(api, action="edited", changes={"body": {"from": "previous evidence"}})
        self.assertTrue(result.problems)
        self.assertEqual(api.reviews[0]["state"], "DISMISSED")
        self.assertTrue(any(method == "PUT" and path.endswith("/reviews/9/dismissals") for method, path, _ in api.calls))

    def test_later_label_event_still_invalidates_approval_of_older_evidence(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.last_edited = "2026-11-29T02:00:00Z"
        api.reviews = [{"id": 9, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-11-29T01:00:00Z", "user": {"login": "maintainer"}}]
        result = self.run_gate(api, action="labeled", label={"name": "official"})
        self.assertTrue(result.problems)
        self.assertEqual(api.reviews[0]["state"], "DISMISSED")

    def test_approval_given_after_body_edit_is_preserved(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.last_edited = "2026-11-29T02:00:00Z"
        api.reviews = [{"id": 9, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-11-29T03:00:00Z", "user": {"login": "maintainer"}}]
        result = self.run_gate(api, action="edited", changes={"body": {"from": "previous evidence"}})
        self.assertEqual(result.problems, ())
        self.assertEqual(api.reviews[0]["state"], "APPROVED")

    def test_failed_dismissal_cannot_be_bypassed_by_a_later_event(self):
        api = API()
        api.last_edited = "2026-11-29T02:00:00Z"
        api.reviews = [{"id": 9, "state": "APPROVED", "commit_id": HEAD, "submitted_at": "2026-11-29T01:00:00Z", "user": {"login": "maintainer"}}]
        api.dismissal_refused = True
        for action in ("edited", "labeled"):
            with self.subTest(action=action), self.assertRaises(HTTPError):
                self.run_gate(api, action=action)
            self.assertEqual(self.statuses(api)[-1]["state"], "failure")
        api.dismissal_refused = False
        self.assertEqual(self.run_gate(api, action="labeled").problems, ())
        self.assertEqual(api.reviews[0]["state"], "DISMISSED")

    def test_community_can_fix_an_existing_official_item_without_self_promotion(self):
        api = API()
        api.head_toml = api.base_toml = 'official = true\n'
        self.assertEqual(self.run_gate(api).problems, ())

    def test_declared_adult_content_is_closed(self):
        api = API(BODY.replace("Adult content: no", "Adult content: yes"))
        self.assertTrue(self.run_gate(api).adult)
        self.assertEqual(api.pr["state"], "closed")
        self.assertIn({"name": "declined: adult-content"}, api.pr["labels"])

    def test_declared_adult_content_is_closed_even_when_item_metadata_is_broken(self):
        api = API(BODY.replace("Adult content: no", "Adult content: yes"))
        api.head_toml = "this is not valid TOML"
        self.assertTrue(self.run_gate(api).adult)
        self.assertEqual(api.pr["state"], "closed")

    def test_adult_declaration_is_processed_even_if_the_fork_is_gone(self):
        api = API(BODY.replace("Adult content: no", "Adult content: yes"))
        api.pr["head"]["repo"] = None
        self.assertTrue(self.run_gate(api).adult)
        self.assertEqual(api.pr["state"], "closed")

    def test_bot_decline_survives_editing_to_no_and_reopening(self):
        api = API(BODY.replace("Adult content: no", "Adult content: yes"))
        self.assertTrue(self.run_gate(api).adult)
        api.pr.update(body=BODY, state="open")
        self.assertTrue(self.run_gate(api, action="reopened").adult)
        self.assertEqual(api.pr["state"], "closed")

    def test_untrusted_unlabel_cannot_clear_a_confirmed_decline(self):
        api = API()
        api.events = [
            {"id": 5, "event": "labeled", "label": {"name": "declined: adult-content"}, "actor": {"login": "maintainer"}},
            {"id": 6, "event": "unlabeled", "label": {"name": "declined: adult-content"}, "actor": {"login": "triager"}},
        ]
        self.assertTrue(self.run_gate(api, action="reopened").adult)
        self.assertEqual(api.pr["state"], "closed")

    def test_maintainer_can_clear_a_decline_after_review(self):
        api = API()
        api.events = [
            {"id": 5, "event": "labeled", "label": {"name": "declined: adult-content"}, "actor": {"login": "github-actions[bot]"}},
            {"id": 6, "event": "unlabeled", "label": {"name": "declined: adult-content"}, "actor": {"login": "maintainer"}},
        ]
        self.assertFalse(self.run_gate(api, action="reopened").adult)
        self.assertEqual(api.pr["state"], "open")

    def test_two_prs_cannot_share_one_commit_status(self):
        api = API()
        api.other_prs = [{"number": 13, "head": {"sha": HEAD}}]
        result = self.run_gate(api)
        self.assertTrue(any("another open PR" in p for p in result.problems))
        self.assertEqual(self.statuses(api)[-1]["state"], "failure")

    def test_adult_label_needs_write_permission_and_persists_on_reopen(self):
        for actor, closed in (("maintainer", True), ("triager", False)):
            with self.subTest(actor=actor):
                api = API()
                api.pr["labels"] = [{"name": "declined: adult-content"}]
                api.events = [{"id": 5, "event": "labeled", "label": {"name": "declined: adult-content"}, "actor": {"login": actor}}]
                self.run_gate(api, action="reopened")
                self.assertEqual(api.pr["state"] == "closed", closed)

    def test_modified_pr_cannot_receive_a_stale_success(self):
        api = API()
        api.changed_during_run = True
        result = self.run_gate(api)
        self.assertTrue(result.problems)
        self.assertNotIn("success", [s["state"] for s in self.statuses(api)])

    def test_pr_code_and_workflows_are_never_fetched_or_executed(self):
        body = "## Classification\ncommunity\n## Content declaration\nAdult content: no\nExtreme hate content: none\n"
        api = API(body, files=[{"filename": "tools/submissions.py", "status": "modified"}, {"filename": ".github/workflows/submissions.yml", "status": "modified"}])
        result = self.run_gate(api)
        self.assertEqual(result.problems, ())
        self.assertFalse(any("/contents/" in path for _, path, _ in api.calls))

    def test_incomplete_file_listing_fails_closed(self):
        api = API()
        api.pr["changed_files"] = 2
        with self.assertRaisesRegex(ValueError, "file list"):
            self.run_gate(api)
        self.assertNotIn("success", [s["state"] for s in self.statuses(api)])


if __name__ == "__main__":
    unittest.main()
