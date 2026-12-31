from __future__ import annotations

import base64
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream import cli
from ryostore_tools.upstream.github import GitHub, GitHubError, PullRequestRefused, update_body
from ryostore_tools.upstream.model import ANNOUNCEMENT, REPORT, Integration, UpstreamError
from ryostore_tools.upstream.repository import BOT_EMAIL, advance_branch, draft_landed, git, released_version
from ryostore_tools.upstream.source import GitSource
from ryostore_tools.upstream.apply import apply_plan, bumped
from ryostore_tools.upstream.merge import UpdatePlan


class OfflineGitHub(GitHub):
    def __init__(self, pr=None):
        super().__init__("example/store", "test-token")
        self.pr = pr
        self.calls = []
        self.fail_create = False
        self.fail_dispatch = False

    def request(self, method, path, value=None):
        self.calls.append((method, path, value))
        if method == "GET" and "/pulls?" in path:
            base = parse_qs(urlparse(path).query).get("base", [None])[0]
            return [dict(self.pr)] if self.pr and (base is None or base == self.pr["base"]["ref"]) else []
        if path == "/graphql":
            self.pr["draft"] = True
            return {"data": {"convertPullRequestToDraft": {"pullRequest": {"id": "P1"}}}}
        if method == "POST" and path.endswith("/pulls"):
            if self.fail_create:
                self.fail_create = False
                raise UpstreamError("PR creation unavailable")
            self.pr = {"number": 1, "node_id": "P1", "base": {"ref": value["base"]}, "head": {"sha": "a" * 40}, "body": value["body"], "draft": value["draft"], "html_url": "https://github.com/example/store/pull/1"}
            return dict(self.pr)
        if method == "PATCH" and "/pulls/" in path:
            self.pr.update(value)
            return dict(self.pr)
        if path.endswith("/dispatches"):
            if self.fail_dispatch:
                self.fail_dispatch = False
                raise UpstreamError("CI dispatch unavailable")
            return None
        raise AssertionError((method, path, value))


class RepositoryTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name) / "repo"
        self.root.mkdir()
        git(self.root, "init", "-b", "main")
        git(self.root, "config", "user.name", "Local Contributor")
        git(self.root, "config", "user.email", "contributor@example.test")
        (self.root / "base").write_text("base\n")
        self.commit("Initial")

    def tearDown(self):
        self.temp.cleanup()

    def commit(self, subject):
        git(self.root, "add", "--all")
        git(self.root, "commit", "-m", subject)

    def test_rolling_branch_keeps_contributor_commits_and_new_base(self):
        advance_branch(self.root, "main", "python")
        (self.root / "contributor").write_text("local enhancement\n")
        self.commit("Improve port")
        contributor = git(self.root, "rev-parse", "HEAD").stdout.strip()
        git(self.root, "switch", "main")
        (self.root / "new-base").write_text("new base\n")
        self.commit("Update base")
        advance_branch(self.root, "main", "python")
        self.assertEqual(git(self.root, "merge-base", "--is-ancestor", contributor, "HEAD").returncode, 0)
        self.assertEqual((self.root / "contributor").read_text(), "local enhancement\n")
        self.assertTrue((self.root / "new-base").is_file())

    def test_untouched_bot_branch_restarts_from_a_conflicting_base_without_a_force_push(self):
        bot = {f"GIT_{role}_{key}": value for role in ("AUTHOR", "COMMITTER") for key, value in (("NAME", "github-actions[bot]"), ("EMAIL", BOT_EMAIL))}
        git(self.root, "update-ref", "refs/remotes/origin/main", "HEAD")
        git(self.root, "switch", "-c", "upstream/python")
        (self.root / "base").write_text("bot\n")
        with mock.patch.dict("os.environ", bot):
            self.commit("[ryoku] Sync python")
        draft = git(self.root, "rev-parse", "HEAD").stdout.strip()
        git(self.root, "switch", "main")
        (self.root / "base").write_text("main\n")
        self.commit("Base moves")
        git(self.root, "update-ref", "refs/remotes/origin/main", "HEAD")
        advance_branch(self.root, "origin/main", "python")
        self.assertEqual((self.root / "base").read_text(), "main\n")
        self.assertEqual(git(self.root, "merge-base", "--is-ancestor", draft, "HEAD", check=False).returncode, 0)

    def test_conflicting_base_does_not_destroy_contributor_source(self):
        advance_branch(self.root, "main", "python")
        (self.root / "base").write_text("contributor\n")
        self.commit("Edit port")
        before = git(self.root, "rev-parse", "HEAD").stdout
        git(self.root, "switch", "main")
        (self.root / "base").write_text("other\n")
        self.commit("Different base")
        with self.assertRaises(UpstreamError):
            advance_branch(self.root, "main", "python")
        self.assertEqual(git(self.root, "rev-parse", "HEAD").stdout, before)
        self.assertEqual((self.root / "base").read_text(), "contributor\n")
        self.assertFalse(git(self.root, "status", "--porcelain").stdout.strip())

    def test_real_git_source_includes_every_author_without_api_pagination(self):
        base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        (self.root / "base").write_text("updated\n")
        self.commit("Improve desktop")
        source = GitSource(Path(self.temp.name) / "cache", "example/shell", "main", [base], remote=str(self.root))
        self.assertTrue(source.ancestor(base, source.head))
        self.assertEqual(source.read(base, "base"), b"base\n")
        self.assertEqual(source.read(source.head, "base"), b"updated\n")
        self.assertEqual(source.commits(base, source.head)[0]["author"], "Local Contributor")
        self.assertEqual(source.changes(base, source.head)[0]["status"], "M")

    def test_rename_detection_fetches_the_contents_a_blobless_clone_lacks(self):
        body = "".join(f"line {n}\n" for n in range(40))
        (self.root / "Old.qml").write_text(body)
        self.commit("Add file")
        base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        (self.root / "Old.qml").unlink()
        (self.root / "New.qml").write_text(body + "one more\n")
        self.commit("Move and edit")
        for key in ("allowFilter", "allowAnySHA1InWant"):
            git(self.root, "config", "uploadpack." + key, "true")
        # GitHub answers from bitmaps, and then leaves out every blob of a commit the client says it has.
        git(self.root, "repack", "-adb")
        source = GitSource(Path(self.temp.name) / "cache", "example/shell", "main", [base], remote=f"file://{self.root}")
        needed = source.moved_blobs(base, source.head)
        self.assertEqual(len(source.absent(needed)), 2)
        source.local = False
        self.assertEqual([(c["status"][0], c["old"], c["new"]) for c in source.changes(base, source.head)], [("R", "Old.qml", "New.qml")])

    def test_a_link_to_a_file_reads_and_changes_as_that_file(self):
        (self.root / "shared").mkdir()
        (self.root / "shared/Clock.qml").write_text("one\n")
        (self.root / "Clock.qml").symlink_to("shared/Clock.qml")
        (self.root / "folder").symlink_to("shared")
        (self.root / "outside").symlink_to("../../etc/passwd")
        self.commit("Add links")
        base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        (self.root / "shared/Clock.qml").write_text("two\n")
        self.commit("Change the file behind the link")
        source = GitSource(Path(self.temp.name) / "cache", "example/shell", "main", [base], remote=str(self.root))
        self.assertEqual({row["new"] for row in source.changes(base, source.head)}, {"shared/Clock.qml", "Clock.qml"})
        self.assertEqual((source.read(base, "Clock.qml"), source.read(source.head, "Clock.qml")), (b"one\n", b"two\n"))
        for name in ("folder", "outside"):
            with self.subTest(name=name), self.assertRaises(UpstreamError):
                source.read(source.head, name)

    def test_archive_reader_handles_renamed_mapped_source(self):
        import io
        import tarfile
        base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        (self.root / "src/shared").mkdir(parents=True)
        (self.root / "base").rename(self.root / "src/shared/Routed.qml")
        self.commit("Move source")
        source = GitSource(Path(self.temp.name) / "cache", "example/shell", "main", [base], remote=str(self.root))
        source.local = False
        archive = source.directory / (source.head + ".tar.gz")
        with tarfile.open(archive, "w:gz") as target:
            info = tarfile.TarInfo("source/src/shared/Routed.qml")
            info.size = 5
            target.addfile(info, io.BytesIO(b"base\n"))
        self.assertTrue(source.changes(base, source.head)[0]["status"].startswith("R"))
        self.assertEqual(source.read(source.head, "src/shared/Routed.qml"), b"base\n")

    def test_validation_failure_rolls_back_all_runtime_and_metadata(self):
        item = self.root / "subshells/python"
        (item / "qml").mkdir(parents=True)
        (item / "qml/Clock.qml").write_bytes(b"original")
        (item / "item.toml").write_text('version = "1.1.1"\ndownloadPaused = true\ndownloadPauseReason = "Pending"\n')
        cfg = Integration.parse({"schema": 1, "enabled": True, "reason": "", "repository": "example/shell", "branch": "main", "revision": "a" * 40,
                                 "roots": ["src/"], "mappings": {"src/Clock.qml": "qml/Clock.qml"}, "protected": [], "excluded": {}, "bindingSources": []})
        before = (item / "item.toml").read_bytes()
        plan = UpdatePlan("a" * 40, "b" * 40, "b" * 40, pins={"example/shell": "a" * 40}, revisions={"example/shell": "b" * 40},
                          heads={"example/shell": "b" * 40}, writes={"qml/Clock.qml": b"proposed"})
        with self.assertRaisesRegex(ValueError, "static failure"):
            apply_plan(self.root, item, cfg, plan, lambda: (_ for _ in ()).throw(ValueError("static failure")))
        self.assertEqual((item / "qml/Clock.qml").read_bytes(), b"original")
        self.assertEqual((item / "item.toml").read_bytes(), before)
        self.assertFalse((item / "data/upstream/integration.json").exists())

    def test_a_version_is_bumped_once_and_no_download_is_paused(self):
        released = 'version = "1.1.1"\n'
        self.assertEqual(bumped(released, "1.1.1"), 'version = "1.1.2"\n')
        self.assertEqual(bumped('version = "1.1.2"\n', "1.1.1"), 'version = "1.1.2"\n')
        self.assertEqual(bumped(released, None), 'version = "1.1.2"\n')
        item = self.root / "subshells/python"
        item.mkdir(parents=True, exist_ok=True)
        (item / "item.toml").write_text(released)
        self.commit("Release")
        self.assertEqual(released_version(self.root, "HEAD", "python"), "1.1.1")
        self.assertIsNone(released_version(self.root, "HEAD", "missing"))

    def test_a_draft_that_landed_by_hand_is_closed_and_its_branch_deleted(self):
        base = git(self.root, "rev-parse", "HEAD").stdout.strip()
        self.assertFalse(draft_landed(self.root, base, "python"))  # no draft anywhere
        git(self.root, "update-ref", "refs/remotes/origin/upstream/python", base)
        self.assertTrue(draft_landed(self.root, base, "python"))
        client = OfflineGitHub()
        client.request = mock.Mock(side_effect=[{"object": {"sha": base}}, [{"number": 7, "base": {"ref": "unstable-dev"}}], {}, {}, None])
        client.close_landed(self.root, "upstream/python", "unstable-dev")
        self.assertEqual([call.args[0] for call in client.request.call_args_list], ["GET", "GET", "POST", "PATCH", "DELETE"])
        # somebody pushed since: nothing is closed
        client.request = mock.Mock(side_effect=[{"object": {"sha": "f" * 40}}])
        client.close_landed(self.root, "upstream/python", "unstable-dev")
        self.assertEqual(client.request.call_count, 1)

    def test_a_draft_somebody_worked_on_is_not_closed(self):
        base = git(self.root, "branch", "--show-current").stdout.strip()
        git(self.root, "switch", "-q", "-c", "upstream/python")
        (self.root / "hand-merge.qml").write_text("finished by a person\n")
        self.commit("Finish a hand merge")
        git(self.root, "update-ref", "refs/remotes/origin/upstream/python", "HEAD")
        git(self.root, "switch", "-q", base)
        (self.root / "elsewhere.qml").write_text("the base moved on\n")
        self.commit("Other work")
        advance_branch(self.root, base, "python")  # merges the base into the draft
        self.assertFalse(draft_landed(self.root, base, "python"))

    def test_manual_pr_notes_are_preserved(self):
        current = "Maintainer notes\n<!-- ryoku-upstream:start -->old<!-- ryoku-upstream:end -->\nMore notes"
        updated = update_body(current, "new analysis")
        self.assertIn("Maintainer notes", updated)
        self.assertIn("More notes", updated)
        self.assertNotIn("old", updated)
        self.assertIn("new analysis", updated)

    def test_existing_pr_body_updated_in_place_and_owner_notes_preserved(self):
        client = GitHub("example/store", "test-token")
        client.request = mock.Mock(side_effect=[[{"number": 12, "node_id": "PR12", "draft": False, "body": "Owner note", "base": {"ref": "main"}}], {"number": 12}])
        client.pull_request("python", "upstream/python", "main", "new")
        calls = client.request.call_args_list
        self.assertEqual(calls[1].args[:2], ("PATCH", "/repos/example/store/pulls/12"))
        self.assertIn("Owner note", calls[1].args[2]["body"])

    def test_new_pr_is_draft_and_no_merge_endpoint_is_used(self):
        client = GitHub("example/store", "test-token")
        client.request = mock.Mock(side_effect=[[], {"number": 1}])
        client.pull_request("python", "upstream/python", "main", "analysis")
        self.assertTrue(client.request.call_args_list[1].args[2]["draft"])
        self.assertNotIn("merge", str(client.request.call_args_list))

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_push_never_forces_and_dispatches_candidate_ci(self, run, scope):
        client = OfflineGitHub()
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        client.publish(self.root, "python", "upstream/python", "main", "analysis")
        command = next(call.args[0] for call in run.call_args_list if "push" in call.args[0])
        self.assertNotIn("--force", command)
        self.assertNotIn("test-token", str(command))
        dispatch = next(call for call in client.calls if call[1].endswith("/dispatches"))
        self.assertEqual(dispatch[2], {"ref": "upstream/python", "inputs": {"base": "main"}})

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_failed_remote_push_does_not_rewrite_or_open_pr(self, run, scope):
        client = GitHub("example/store", "test-token")
        client.request = mock.Mock(return_value=[])
        run.side_effect = [subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n"), subprocess.CompletedProcess([], 1)]
        with self.assertRaisesRegex(UpstreamError, "not overwritten"):
            client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertEqual(client.request.call_count, 1)

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_draft_conversion_failure_prevents_pushing_new_code(self, run, scope):
        client = GitHub("example/store", "test-token")
        client.request = mock.Mock(side_effect=[[{"draft": False, "node_id": "P1", "base": {"ref": "main"}, "head": {"sha": "b" * 40}}], {"errors": [{"message": "Forbidden"}]}])
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        with self.assertRaisesRegex(UpstreamError, "before updating"):
            client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertFalse(any("push" in call.args[0] for call in run.call_args_list))

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_shared_head_pr_for_another_base_prevents_any_push(self, run, scope):
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        client = OfflineGitHub({"number": 1, "node_id": "P1", "draft": False, "body": "Owner notes", "base": {"ref": "main"}, "head": {"sha": "b" * 40}})
        with self.assertRaisesRegex(UpstreamError, "base"):
            client.publish(self.root, "python", "upstream/python", "trial", "analysis")
        self.assertFalse(any("push" in call.args[0] for call in run.call_args_list))
        self.assertFalse(client.pr["draft"])

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_publication_recovers_after_pr_creation_failure(self, run, scope):
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        client = OfflineGitHub()
        client.fail_create = True
        with self.assertRaisesRegex(UpstreamError, "creation"):
            client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertIsNone(client.pr)
        client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertTrue(client.pr["draft"])
        before = len([c for c in client.calls if c[1].endswith("/dispatches")])
        client.pr["draft"] = False
        run.reset_mock()
        client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertFalse(client.pr["draft"])
        self.assertFalse(any("push" in call.args[0] for call in run.call_args_list))
        self.assertEqual(len([c for c in client.calls if c[1].endswith("/dispatches")]), before)

    def test_refused_pr_creation_names_the_setting_and_the_branch(self):
        client = GitHub("example/store", "test-token")
        with mock.patch.object(client, "request", side_effect=GitHubError("POST", "/repos/example/store/pulls", 403, "not permitted.")):
            with self.assertRaisesRegex(UpstreamError, r"not permitted\. The.*Allow GitHub Actions to create.*compare/main...upstream/python"):
                client._upsert("python", "upstream/python", "main", "analysis", None)

    def test_a_failing_run_keeps_one_issue_open_until_a_green_one(self):
        jobs, issues, comments = [], [], []

        def request(method, path, value=None):
            if "/jobs?" in path:
                return {"jobs": jobs}
            if "/check-runs/" in path:
                name = {str(job["id"]): job["name"] for job in jobs}[path.split("/")[5]].removeprefix("update (").removesuffix(")")
                return [{"title": "", "message": "Process completed with exit code 1."}] + ([{"title": f"Upstream publish {name}", "message": f"Refused @owner. Ready on upstream/{name}"}] if name != "gokko" else [])
            if "/compare/" in path:
                raise GitHubError("GET", path, 404, "no branch")
            if method == "GET":
                return [dict(row) for row in issues if row["state"] == "open"]
            if path.endswith("/comments"):
                return comments.append(value["body"])
            if method == "POST":
                issues.append(value | {"state": "open", "number": 9, "html_url": "https://github.com/example/store/issues/9"})
                return issues[-1]
            return issues[-1].update(value)

        client = GitHub("example/store", "test-token")
        client.request = request

        def run(**conclusions):
            jobs[:] = [{"id": n, "name": f"update ({name})", "conclusion": end, "html_url": f"https://example.org/{n}"} for n, (name, end) in enumerate(conclusions.items())]
            jobs.append({"id": 99, "name": "notice", "conclusion": None, "html_url": ""})
            return client.notice("7", "unstable-dev")

        self.assertEqual((run(iris="success"), issues), ("The run is green", []))
        run(iris="failure", python="failure", oxta="success")
        body = issues[0]["body"]
        self.assertIn("failed in 2 of 3 jobs", body)
        self.assertEqual(body.count("Ready on upstream/&lt;id&gt;"), 1)  # one reason, both items under it
        self.assertIn("compare/unstable-dev...upstream/python?expand=1", body)
        self.assertNotIn("@owner", body)
        run(iris="failure", python="failure", oxta="success")
        self.assertEqual((len(issues), comments), (1, []))
        run(iris="failure", gokko="timed_out")
        self.assertIn("gokko", comments[0])
        self.assertIn("ended as timed_out", issues[0]["body"])
        run(iris="success", gokko="success")
        self.assertEqual((issues[0]["state"], len(issues)), ("closed", 1))

    def test_the_ready_issue_lists_updates_the_pr_creation_refused(self):
        issues, reports = [], {"iris": {"changes": [{"local": "qml/A.qml"}, {"local": "qml/A.qml"}], "conflicts": [{"kind": "merge"}], "todo": ["x"], "upstreamCommits": [{}, {}]}}

        def request(method, path, value=None):
            if "/jobs?" in path:
                return {"jobs": [{"id": 1, "name": "update (iris)", "conclusion": "success", "html_url": "u"},
                                 {"id": 2, "name": "update (python)", "conclusion": "success", "html_url": "u"}]}
            if path.startswith("/repos/example/store/pulls?"):
                return []
            if path.startswith("/repos/example/store/compare/"):
                name = path.split("upstream/")[1]
                if name not in reports:
                    raise GitHubError("GET", path, 404, "Not Found")
                return {"ahead_by": 3}
            if path.startswith("/repos/example/store/contents/"):
                name = path.split("subshells/")[1].split("/")[0]
                return {"content": "", "encoding": "none", "sha": name}  # what GitHub answers over 1 MB
            if path.startswith("/repos/example/store/git/blobs/"):
                return {"content": base64.b64encode(json.dumps(reports[path.rsplit("/", 1)[1]]).encode()).decode()}
            if method == "GET":
                return [dict(row) for row in issues if row["state"] == "open"]
            if method == "POST":
                issues.append(value | {"state": "open", "number": 5, "html_url": "https://github.com/example/store/issues/5"})
                return issues[-1]
            return issues[-1].update(value)

        client = GitHub("example/store", "test-token")
        client.request = request
        client.notice("7", "unstable-dev")
        body = issues[0]["body"]
        self.assertIn("| iris | 2 commits, 1 port file touched, 1 conflict, 1 problem to fix | `upstream/iris` |", body)
        self.assertIn("?expand=1&title=Update%20iris", body)
        self.assertNotIn("python", body)
        self.assertIn("Allow GitHub Actions to create and approve pull requests", body)
        reports["python"] = {"changes": [], "conflicts": [], "todo": [], "upstreamCommits": []}
        client.notice("7", "unstable-dev")
        self.assertIn("| python |", issues[0]["body"])  # rewritten in place, still one issue
        self.assertIn("| iris |", issues[0]["body"])
        del reports["iris"]
        client.notice("7", "unstable-dev")
        body = issues[0]["body"]
        self.assertIn("| python | 0 commits", body)
        self.assertNotIn("| iris |", body)
        del reports["python"]
        client.notice("7", "unstable-dev")
        self.assertEqual(issues[0]["state"], "closed")

    def test_pr_creation_refused_is_a_different_failure_than_any_other_403(self):
        client = GitHub("example/store", "test-token")
        with mock.patch.object(client, "request", side_effect=GitHubError("POST", "/repos/example/store/pulls", 403, "not permitted")):
            with self.assertRaises(PullRequestRefused):
                client._upsert("python", "upstream/python", "main", "body", None)
        with mock.patch.object(client, "request", side_effect=GitHubError("PATCH", "/repos/example/store/pulls/3", 403, "not permitted")):
            with self.assertRaises(GitHubError):
                client._upsert("python", "upstream/python", "main", "body", {"number": 3, "body": "old"})

    def test_publish_survives_a_refused_pull_request_creation(self):
        args = mock.Mock(command="publish", item="python", root=str(self.root), base="main")
        (self.root / "subshells/python" / ANNOUNCEMENT).parent.mkdir(parents=True, exist_ok=True)
        (self.root / "subshells/python" / ANNOUNCEMENT).write_text("notes")
        (self.root / "subshells/python" / REPORT).write_text(json.dumps({"upstreams": [{"repo": "example/shell"}], "conflicts": []}))
        (self.root / "subshells/python/item.toml").write_text('name = "Python"\n')
        with mock.patch.dict("os.environ", {"GITHUB_REPOSITORY": "example/store", "GH_TOKEN": "t"}), \
             mock.patch.object(cli, "GitHub") as client_class, mock.patch("builtins.print"):
            client = client_class.return_value = mock.Mock(repository="example/store")
            client.publish.side_effect = PullRequestRefused("POST", "/repos/example/store/pulls", 403, "not permitted")
            self.assertEqual(cli.update(args, self.root, self.root / "subshells/python", mock.Mock()), 0)
            client.publish.side_effect = GitHubError("POST", "/repos/example/store/anything", 403, "other")
            with self.assertRaises(GitHubError):
                cli.update(args, self.root, self.root / "subshells/python", mock.Mock())

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_failed_dispatch_retries_once_then_preserves_ready_pr(self, run, scope):
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        client = OfflineGitHub()
        client.fail_dispatch = True
        with self.assertRaisesRegex(UpstreamError, "dispatch"):
            client.publish(self.root, "python", "upstream/python", "main", "analysis")
        client.pr["draft"] = False
        client.pr["body"] += "\nOwner acceptance notes"
        client.publish(self.root, "python", "upstream/python", "main", "analysis")
        client.publish(self.root, "python", "upstream/python", "main", "analysis")
        self.assertFalse(client.pr["draft"])
        self.assertIn("Owner acceptance notes", client.pr["body"])
        self.assertEqual(len([c for c in client.calls if c[1].endswith("/dispatches")]), 2)

    @mock.patch("ryostore_tools.upstream.github.publish_scope")
    @mock.patch("ryostore_tools.upstream.github.subprocess.run")
    def test_new_head_returns_ready_pr_to_draft_before_push_and_checks_new_sha(self, run, scope):
        client = OfflineGitHub()
        run.return_value = subprocess.CompletedProcess([], 0, stdout="a" * 40 + "\n")
        client.publish(self.root, "python", "upstream/python", "main", "first analysis")
        client.pr["draft"] = False

        def changed_git(command, **kwargs):
            if "push" in command:
                self.assertTrue(client.pr["draft"])
                client.pr["head"]["sha"] = "b" * 40
            return subprocess.CompletedProcess(command, 0, stdout="b" * 40 + "\n")

        run.side_effect = changed_git
        client.publish(self.root, "python", "upstream/python", "main", "new analysis")
        self.assertIn("ryoku-upstream-ci:" + "b" * 40, client.pr["body"])
        self.assertNotIn("ryoku-upstream-ci:" + "a" * 40, client.pr["body"])
        self.assertEqual(len([c for c in client.calls if c[1].endswith("/dispatches")]), 2)


if __name__ == "__main__":
    unittest.main()
