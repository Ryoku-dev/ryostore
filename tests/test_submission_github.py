from __future__ import annotations

import base64
import copy
from pathlib import Path
import sys
import unittest
from urllib.error import HTTPError
from urllib.parse import unquote

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

from datetime import datetime, timedelta, timezone

from ryostore_tools.submission_github import FAILING_LABEL, Gate
from ryostore_tools.upstream.github import GitHubError
import test_submission_bootstrap
from test_submissions import BODY, COMMIT, HEAD, TITLE
from test_submissions import REPO as AUTHOR_REPO


REPO = "example/store"
PREFIX = f"/repos/{REPO}"


OWN = f'id = "clock"\nrepo = "{AUTHOR_REPO}"\n'


class API:
    def __init__(self, body=BODY, files=None):
        self.pr = {"number": 12, "state": "open", "title": TITLE, "body": body, "user": {"login": "contributor"},
                   "head": {"sha": HEAD, "repo": {"full_name": "contributor/store"}},
                   "base": {"sha": "b" * 40, "repo": {"full_name": REPO}}, "labels": [],
                   "changed_files": len(files or [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}])}
        self.files = files or [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}]
        self.permissions = {"maintainer": "write", "contributor": "read", "triager": "triage"}
        self.reviews = []
        self.events = []
        self.calls = []
        self.head_toml = self.base_toml = OWN
        self.author_tree = {"item.toml": "1", "qml/Main.qml": "2", ".github/workflows/ci.yml": "3"}
        self.store_tree = {"item.toml": "1", "qml/Main.qml": "2", "manifest.json": "4"}
        self.statuses = {HEAD: [{"context": "screen", "state": "success"}]}
        self.runs = []
        self.changed_during_run = False
        self.pr_reads = 0
        self.last_edited = None
        self.other_prs = []
        self.dismissal_refused = False
        self.now = "2026-12-13T06:00:00Z"

    @staticmethod
    def git_tree(files):
        return {"truncated": False, "tree": [{"path": path, "mode": "100644", "type": "blob", "sha": sha} for path, sha in files.items()]}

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
            if path == f"/repos/contributor/ryoku-widget-clock/git/trees/{COMMIT}?recursive=1":
                if self.author_tree is None:
                    raise HTTPError("https://api.github.com" + path, 404, "Not Found", {}, None)
                return self.git_tree(self.author_tree)
            if path.startswith("/repos/contributor/store/contents/subshells?"):
                return [{"path": "subshells/clock", "sha": "f" * 40, "type": "dir"}]
            if path == f"/repos/contributor/store/git/trees/{'f' * 40}?recursive=1":
                return self.git_tree(self.store_tree)
            if "/statuses?" in path:
                return copy.deepcopy(self.statuses[path.split("/")[-2]])
            if "/check-runs?" in path:
                return {"check_runs": copy.deepcopy(self.runs)}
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
                    self.events.append({"id": len(self.events) + 1, "event": "labeled", "label": {"name": label}, "actor": {"login": "github-actions[bot]"}, "created_at": self.now})
        if method == "DELETE" and path.startswith(PREFIX + "/issues/12/labels/"):
            self.pr["labels"] = [label for label in self.pr["labels"] if label["name"] != unquote(path.rsplit("/", 1)[1])]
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
    def run_gate(self, api, support=("ok", HEAD), **event):
        payload = {"number": 12, "action": "opened", "sender": {"login": "contributor"}, **event}
        return Gate(api, REPO, "https://github.com/example/store/actions/runs/123", support).run(payload)

    def statuses(self, api):
        return [value for method, path, value in api.calls if method == "POST" and "/statuses/" in path]

    def test_community_form_is_labeled_and_checked_on_the_pr_head(self):
        api = API()
        result = self.run_gate(api)
        self.assertEqual(result.problems, ())
        self.assertIn({"name": "community"}, api.pr["labels"])
        self.assertEqual(self.statuses(api)[-1]["state"], "success")
        self.assertTrue(any(path == PREFIX + "/statuses/" + HEAD for _, path, _ in api.calls))

    def test_additions_are_tried_on_unstable_before_main(self):
        api = API()
        api.pr["base"]["ref"] = "unstable-dev"
        self.assertEqual(self.run_gate(api).problems, ())

    def test_main_is_generated_and_refuses_every_pull_request(self):
        # main is built from stable.json; even the old unstable-dev to main batch is refused
        for author, head in (("contributor", {}), ("maintainer", {"ref": "unstable-dev", "repo": {"full_name": REPO}})):
            api = API("## Classification\nofficial\n")
            api.pr["user"]["login"] = author
            api.pr["base"]["ref"] = "main"
            api.pr["head"] |= head
            problems = self.run_gate(api).problems
            self.assertTrue(any("main is built from stable.json" in line for line in problems), problems)
            self.assertEqual(self.statuses(api)[-1]["state"], "failure")
            self.assertFalse(any("/pulls/12/files" in path for _, path, _ in api.calls))

    def test_changing_only_stable_json_is_a_promotion_for_a_code_owner(self):
        promotion = [{"filename": "stable.json", "status": "modified"}]
        api = API("", files=promotion)
        api.pr["base"]["ref"] = "unstable-dev"
        self.assertTrue(any("code owner's approval" in line for line in self.run_gate(api).problems))
        self.assertEqual(self.statuses(api)[-1]["state"], "failure")
        api = API("", files=promotion)
        api.reviews = [{"id": 1, "state": "APPROVED", "commit_id": HEAD, "user": {"login": "maintainer"}}]
        self.assertEqual(self.run_gate(api, action="labeled").problems, ())
        self.assertEqual(self.statuses(api)[-1]["state"], "success")
        # a contributor's own approval does not count, and a pin cannot ride along with an item
        api = API("", files=promotion)
        api.reviews = [{"id": 1, "state": "APPROVED", "commit_id": HEAD, "user": {"login": "contributor"}}]
        self.assertTrue(self.run_gate(api).problems)
        # a maintainer's own pin passes the gate; the code owner review is left to the ruleset
        api = API("", files=promotion)
        api.pr["user"]["login"] = "maintainer"
        self.assertEqual(self.run_gate(api).problems, ())
        api = API(files=promotion + [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}])
        self.assertTrue(any("pull request of their own" in line for line in self.run_gate(api).problems))

    def test_a_rice_is_its_authors_to_change(self):
        gate = Gate(API(), REPO, "")
        about = {"contributor/store": {"github": "Contributor"}, REPO: {"github": "someone"}}
        gate.metadata = lambda repository, path, ref: about[repository]
        check = lambda author="contributor": gate.rice_owner_problems("rices/slate", "contributor/store", HEAD, "b" * 40, author)
        self.assertTrue(check())
        self.assertEqual(check("maintainer"), [])
        about[REPO] = None
        self.assertEqual(check(), [])
        about["contributor/store"] = {"github": "someone"}
        self.assertTrue(check())

    def test_read_only_collaborator_cannot_claim_official(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.head_toml = OWN + 'official = true\n'
        result = self.run_gate(api)
        self.assertTrue(result.problems)
        self.assertEqual(result.origin, "community")
        self.assertEqual(self.statuses(api)[-1]["state"], "failure")

    def test_absent_base_metadata_uses_the_github_clients_not_found_error(self):
        class Missing:
            def request(self, method, path):
                raise GitHubError(method, path, 404, "Not Found")

        gate = Gate(Missing(), REPO, "")
        self.assertIsNone(gate.metadata(REPO, "subshells/clock/item.toml", HEAD))

    def test_merged_recheck_uses_current_trusted_tools_without_a_pending_status(self):
        bootstrap = test_submission_bootstrap.BootstrapTests().bootstrap
        self.assertEqual(bootstrap({"pull_request": {"head": {"sha": HEAD}, "merged": True}}), [])
        source = test_submission_bootstrap.WORKFLOW.read_text()
        self.assertIn("github.event.pull_request.state == 'open'", source)
        self.assertIn("github.ref == 'refs/heads/unstable-dev' && github.sha", source)
        self.assertIn("github.event.pull_request.base.sha ||", source)
        self.assertNotIn("github.event.pull_request.head.sha", source)

    def test_merged_recheck_only_changes_origin_labels(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n").replace("Machine:", "Other:"))
        api.pr.update(merged=True, state="closed", author_association="MEMBER",
                      labels=[{"name": "community"}, {"name": "keep"}])
        api.head_toml = OWN + 'official = true\norigin = "ryoku-original"\n'
        api.base_toml = None
        api.last_edited = "2026-12-13T09:00:00Z"
        api.reviews = [{"id": 4, "state": "APPROVED", "user": {"login": "maintainer"}}]
        result = Gate(api, REPO, "").run({"inputs": {"number": "12"}})
        self.assertTrue(result.problems)
        self.assertEqual({label["name"] for label in api.pr["labels"]}, {"keep", "official", "original"})
        self.assertFalse(self.statuses(api))
        self.assertEqual(api.reviews[0]["state"], "APPROVED")

    def test_org_member_can_submit_a_new_official_original_without_write_access(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.pr.update(author_association="MEMBER", labels=[{"name": "community"}, {"name": "upstream"}])
        api.base_toml = None
        api.head_toml = OWN + 'official = true\norigin = "ryoku-original"\n'
        result = self.run_gate(api)
        self.assertEqual(result.problems, ())
        self.assertEqual({label["name"] for label in api.pr["labels"]}, {"official", "original"})

        api.pr["body"] = api.pr["body"].replace("Machine:", "Other:")
        self.assertTrue(any("Machine" in problem for problem in self.run_gate(api).problems))

    def test_origin_describes_the_new_item_when_the_branch_also_updates_a_port(self):
        api = API(files=[{"filename": "subshells/clock/item.toml", "status": "added"},
                         {"filename": "subshells/other/item.toml", "status": "modified"}])
        gate = Gate(api, REPO, "")
        def metadata(repository, path, ref):
            if "other" in path:
                return {"origin": "upstream", "upstream": "https://example.org/other"}
            return None if repository == REPO else {"origin": "ryoku-original"}
        gate.metadata = metadata
        gate.run({"number": 12})
        self.assertEqual({label["name"] for label in api.pr["labels"]}, {"community", "original"})

    def test_org_membership_does_not_promote_an_existing_community_item(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.pr["author_association"] = "MEMBER"
        api.head_toml = OWN + 'official = true\n'
        self.assertTrue(self.run_gate(api).problems)

    def test_upstream_is_independent_of_team_and_the_event_sender(self):
        api = API()
        api.pr["author_association"] = "COLLABORATOR"
        api.head_toml = OWN + 'upstream = "https://example.org/project"\n'
        self.assertEqual(self.run_gate(api, author_association="MEMBER").problems, ())
        self.assertEqual({label["name"] for label in api.pr["labels"]}, {"community", "upstream"})

    def test_current_maintainer_review_can_authorize_official_promotion(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.head_toml = OWN + 'official = true\n'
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
        api.head_toml = api.base_toml = OWN + 'official = true\n'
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

    def test_the_stores_copy_has_to_match_the_authors_repo(self):
        api = API()
        self.assertEqual(self.run_gate(api).problems, ())  # dot files and the generated manifest may differ
        api.store_tree["qml/Main.qml"] = "9"
        self.assertTrue(any("qml/Main.qml" in p for p in self.run_gate(api).problems))
        api = API()
        api.author_tree = None
        self.assertTrue(any("not public" in p for p in self.run_gate(api).problems))

    def test_only_maintainers_commit_measurements(self):
        files = [{"filename": "subshells/clock/qml/Main.qml", "status": "modified"}, {"filename": "measurements/clock.json", "status": "added"}]
        self.assertIn("measurements/: leave it out, the Store measures every version in its own lab", self.run_gate(API(files=files)).problems)
        api = API(files=files)
        api.pr["user"]["login"] = "maintainer"
        self.assertFalse(any("measurements/" in p for p in self.run_gate(api).problems))

    def test_a_new_item_needs_its_own_repo(self):
        api = API()
        api.head_toml, api.base_toml = 'id = "clock"\n', None
        self.assertTrue(any("own repo" in p for p in self.run_gate(api).problems))

    def comments(self, api):
        return [value["body"] for method, path, value in api.calls if method == "POST" and path.endswith("/comments")]

    def test_a_pr_that_breaks_the_rules_is_closed_when_it_is_handed_in(self):
        for action in ("opened", "reopened", "ready_for_review"):
            with self.subTest(action):
                api = API(BODY.replace("- [x] I will fix", "- [ ] I will fix"))
                self.assertTrue(self.run_gate(api, action=action).problems)
                self.assertEqual(api.pr["state"], "closed")
                self.assertEqual(self.statuses(api)[-1]["state"], "failure")
                self.assertEqual(len(self.comments(api)), 1)
                self.assertIn("Tick all 3 promises", self.comments(api)[0])
        api = API()
        self.run_gate(api)
        self.assertEqual((api.pr["state"], self.comments(api)), ("open", []))

    def test_an_update_is_not_closed_between_its_push_and_its_new_form(self):
        # ryostore submit pushes first and edits the form after, so the form names the older commit for a moment
        for action in ("synchronize", "edited", "labeled", None):
            with self.subTest(action):
                api = API()
                api.store_tree["qml/Main.qml"] = "9"
                self.assertTrue(self.run_gate(api, action=action).problems)
                self.assertEqual((api.pr["state"], self.comments(api)), ("open", []))

    def test_drafts_maintainers_and_bots_are_not_turned_away(self):
        broken = BODY.replace("- [x] I will fix", "- [ ] I will fix")
        for name, change, event in (
            ("draft", {"draft": True}, {}),
            ("maintainer's own", {"user": {"login": "maintainer"}}, {}),
            ("bot", {"user": {"login": "github-actions[bot]", "type": "Bot"}}, {}),
            ("reopened by a maintainer", {}, {"action": "reopened", "sender": {"login": "maintainer"}}),
        ):
            with self.subTest(name):
                api = API(broken)
                api.pr.update(change)
                self.assertTrue(self.run_gate(api, **event).problems)
                self.assertEqual((api.pr["state"], self.comments(api)), ("open", []))

    def test_what_only_a_maintainer_can_settle_stays_open(self):
        api = API(BODY.replace("\ncommunity\n", "\nofficial\n"))
        api.head_toml = OWN + "official = true\n"
        self.assertTrue(self.run_gate(api).problems)
        self.assertEqual(api.pr["state"], "open")
        api = API(files=[{"filename": "stable.json", "status": "modified"}])
        self.assertTrue(self.run_gate(api).problems)
        self.assertEqual(api.pr["state"], "open")
        # GitHub cannot change the base of a closed pull request
        api = API()
        api.pr["base"]["ref"] = "main"
        self.assertTrue(self.run_gate(api).problems)
        self.assertEqual(api.pr["state"], "open")

    def test_file_names_cannot_ping_people_or_format_the_rejection(self):
        api = API(files=[{"filename": "x/`@everyone` [a](https://example.com)", "status": "added"}])
        self.run_gate(api)
        line = next(line for line in self.comments(api)[0].splitlines() if "@everyone" in line)
        self.assertTrue(line.startswith("- `") and line.endswith("`"))
        self.assertEqual(line.count("`"), 2)

    def test_a_check_that_could_not_finish_never_closes_a_pull_request(self):
        api = API()
        api.head_toml = "this is not valid TOML"
        with self.assertRaises(ValueError):
            self.run_gate(api)
        self.assertEqual((api.pr["state"], self.comments(api)), ("open", []))


class DeadlineTests(unittest.TestCase):
    START = datetime(2026, 12, 13, 6, tzinfo=timezone.utc)

    def gate(self, api):
        api.other_prs = [api.pr]
        return Gate(api, REPO, "")

    def after(self, gate, **passed):
        return gate.deadlines(self.START + timedelta(**passed))

    def test_a_failing_pr_is_warned_once_then_closed_after_a_week(self):
        api = API()
        api.statuses[HEAD] = [{"context": "screen", "state": "failure"}]
        gate = self.gate(api)
        self.assertEqual(self.after(gate), ["#12: failing, closes after 2026-12-20"])
        self.assertIn("20 December", next(value["body"] for _, path, value in api.calls if path.endswith("/comments")))
        self.assertEqual(self.after(gate, days=6, hours=23), [])
        self.assertEqual(api.pr["state"], "open")
        self.assertEqual(self.after(gate, days=7), ["#12: closed"])
        self.assertEqual(api.pr["state"], "closed")

    def test_a_fix_clears_the_deadline_and_a_running_check_does_not(self):
        api = API()
        api.runs = [{"status": "completed", "conclusion": "failure"}]
        gate = self.gate(api)
        self.after(gate)
        api.runs = [{"status": "in_progress", "conclusion": None}]
        self.assertEqual(self.after(gate, days=2), [])
        self.assertTrue(any(label["name"] == FAILING_LABEL for label in api.pr["labels"]))
        api.runs = [{"status": "completed", "conclusion": "success"}]
        self.assertEqual(self.after(gate, days=3), ["#12: passes again"])
        self.assertEqual(api.pr["labels"], [])

    def test_a_passing_rerun_replaces_the_failure_before_it(self):
        api = API()
        failed = {"id": 1, "name": "metadata", "status": "completed", "conclusion": "failure"}
        passed = {"id": 2, "name": "metadata", "status": "completed", "conclusion": "success"}
        api.runs = [passed, failed]
        self.assertEqual(self.after(self.gate(api)), [])
        api.runs = [passed, failed, {**failed, "name": "check"}]
        self.assertEqual(self.after(self.gate(api)), ["#12: failing, closes after 2026-12-20"])

    def test_the_newest_status_counts_and_maintainers_have_no_deadline(self):
        api = API()
        api.statuses[HEAD] = [{"context": "screen", "state": "success"}, {"context": "screen", "state": "failure"}]
        self.assertEqual(self.after(self.gate(api)), [])
        api.statuses[HEAD] = [{"context": "screen", "state": "failure"}]
        api.permissions["contributor"] = "write"
        self.assertEqual(self.after(self.gate(api)), [])


if __name__ == "__main__":
    unittest.main()
