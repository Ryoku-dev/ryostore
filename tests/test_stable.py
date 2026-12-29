"""Stable pins: only tried, intact versions reach main, in the shape old clients accept."""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import stable
from ryostore_tools import tracks
from ryostore_tools.catalogue import json_bytes
from ryostore_tools.tracks import Git, TrackError, build, check, format_pins, load_pins

# main's tip when the stable view started; every item on it was pinned there
FIRST_VIEW = "0ab4be438b82dfe663c1a64cc72734d8c9df87b2"


def git(root: Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, text=True).stdout.strip()


class Store:
    """A throwaway catalogue repository with just enough of each item for the pins."""

    def __init__(self, root: Path):
        self.root = root
        git(root, "init", "-q", "-b", "unstable-dev")
        git(root, "config", "user.email", "test@example.invalid")
        git(root, "config", "user.name", "Test")
        (root / "tools").mkdir()
        (root / "tools" / "keep.txt").write_text("trusted tools\n")
        self.rows: dict[str, dict] = {}

    def item(self, item_id: str, version: str, *, body: str = "Item {}", row: dict | None = None, manifest: dict | None = None):
        folder = self.root / "subshells" / item_id
        (folder / "qml").mkdir(parents=True, exist_ok=True)
        (folder / "item.toml").write_text(f'id = "{item_id}"\nversion = "{version}"\n')
        payload = body.format(version).encode()
        (folder / "qml" / "Main.qml").write_bytes(payload)
        files = [{"source": "qml/Main.qml", "destination": "qml/Main.qml", "sha256": hashlib.sha256(payload).hexdigest(),
                  "mode": "0644", "size": len(payload), "install": True}]
        data = {"schema": 1, "id": item_id, "category": "subshells", "version": version, "destination": f"x/{item_id}", "files": files} | (manifest or {})
        raw = json_bytes(data)
        (folder / "manifest.json").write_bytes(raw)
        self.rows[item_id] = {"id": item_id, "name": item_id.title(), "version": version, "path": f"subshells/{item_id}",
                              "author": "Someone", "summary": "A clock", "description": "Tells the time", "tags": ["time"],
                              "screenshots": [], "preview": "preview.png", "accent": "#ff8800",
                              "manifest": "manifest.json", "manifestSha256": hashlib.sha256(raw).hexdigest(),
                              "metadata": {"resourceTier": "light"}} | (row or {})
        return self

    def drop(self, item_id: str):
        git(self.root, "rm", "-rq", f"subshells/{item_id}")
        del self.rows[item_id]
        return self

    def commit(self, message: str = "change") -> str:
        (self.root / "subshells").mkdir(exist_ok=True)
        rows = [self.rows[item_id] for item_id in sorted(self.rows)]
        (self.root / "subshells" / "registry.json").write_bytes(json_bytes({"schema": 1, "subshells": rows}))
        git(self.root, "add", "-A")
        git(self.root, "commit", "-qm", message)
        return git(self.root, "rev-parse", "HEAD")


def pins(subshells: dict | None = None, rices: dict | None = None, bundles: dict | None = None) -> dict:
    return {"subshells": subshells or {}, "rices": rices or {}, "bundles": bundles or {}}


class StableTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.store = Store(Path(temp.name))
        self.git = Git(self.store.root)

    def view(self, chosen: dict, source: str = "HEAD") -> str:
        return build(self.git, chosen, git(self.store.root, "rev-parse", source))

    def show(self, tree: str, path: str) -> dict:
        return json.loads(git(self.store.root, "cat-file", "blob", f"{tree}:{path}"))

    def test_a_pin_must_come_from_unstable_dev_history(self):
        base = self.store.item("clock", "1.0.0").commit()
        git(self.store.root, "checkout", "-qb", "elsewhere")
        aside = self.store.item("clock", "1.1.0").commit()
        git(self.store.root, "checkout", "-q", "unstable-dev")
        errors, _ = check(self.git, pins({"clock": {"commit": aside, "version": "1.1.0"}}), base)
        self.assertTrue(any("not in unstable-dev's history" in error for error in errors), errors)
        errors, _ = check(self.git, pins({"clock": {"commit": "f" * 40, "version": "1.1.0"}}), base)
        self.assertTrue(any("not in this repository" in error for error in errors), errors)

    def test_the_pinned_version_must_be_the_one_at_that_commit(self):
        head = self.store.item("clock", "1.0.0").commit()
        errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.1.0"}}), head)
        self.assertTrue(any("item.toml says version 1.0.0" in error for error in errors), errors)

    def test_a_manifest_or_file_that_does_not_match_is_refused(self):
        self.store.item("clock", "1.0.0", row={})
        self.store.rows["clock"]["manifestSha256"] = "0" * 64
        head = self.store.commit()
        errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.0.0"}}), head)
        self.assertTrue(any("manifestSha256" in error for error in errors), errors)
        self.store.item("clock", "1.0.1")
        (self.store.root / "subshells/clock/qml/Main.qml").write_text("changed after the manifest\n")
        head = self.store.commit()
        errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.0.1"}}), head)
        self.assertTrue(any("files differ from the manifest: qml/Main.qml" in error for error in errors), errors)

    def test_old_clients_get_only_the_row_fields_they_accept(self):
        head = self.store.item("clock", "1.0.0", row={"license": "MIT", "tagline": "tick"}).commit()
        chosen = pins({"clock": {"commit": head, "version": "1.0.0"}})
        self.assertEqual(check(self.git, chosen, head), ([], []))
        tree = self.view(chosen)
        registry = self.show(tree, "subshells/registry.json")
        self.assertEqual(sorted(registry), ["schema", "subshells"])
        self.assertNotIn("license", registry["subshells"][0])
        self.assertEqual(registry["subshells"][0]["tagline"], "tick")
        self.assertLessEqual(set(registry["subshells"][0]), tracks.STABLE_ROW_FIELDS)
        # new clients read tracks.json, which keeps the whole row
        self.assertEqual(self.show(tree, "tracks.json")["subshells"][0]["stable"]["row"]["license"], "MIT")

    def test_support_links_reach_main_beside_the_registry(self):
        links = {"schema": 1, "subshells": {"clock": {"service": "kofi", "page": "ana"}}}
        (self.store.root / "support.json").write_bytes(json_bytes(links))
        head = self.store.item("clock", "1.0.0").commit()
        tree = self.view(pins({"clock": {"commit": head, "version": "1.0.0"}}))
        self.assertEqual(self.show(tree, "support.json"), links)
        self.assertNotIn("support", json.dumps([self.show(tree, "subshells/registry.json"), self.show(tree, "tracks.json")]))

    def test_a_pinned_payload_old_clients_would_reject_is_refused(self):
        preset = {"shell": {"provides": {"preset": [{"id": "clock-default", "data": {"components": {}, "system": {"glow": 1}}}]}}}
        head = self.store.item("clock", "1.0.0", manifest={"license": "MIT", **preset}, row={"metadata": {"resourceTier": "light", "score": 1}}).commit()
        errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.0.0"}}), head)
        for field in ("manifest.license", "system.glow", "registry metadata.score"):
            self.assertTrue(any(field in error for error in errors), (field, errors))

    def test_a_row_value_that_would_drop_the_whole_registry_is_refused(self):
        bad = {"metadata": {"resourceTier": "huge"}, "parts": {"core": {"bytes": 1, "files": 1}}, "accent": "orange",
               "provides": {"preset": ["Not An Id"]}, "tags": ["", "time"], "summary": "", "preview": "../escape.png"}
        head = self.store.item("clock", "1.0.0", row=bad).commit()
        errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.0.0"}}), head)
        for field in ("resourceTier", "parts.core", "accent", "provides.preset", "empty tag", "summary", "preview"):
            self.assertTrue(any(field in error for error in errors), (field, errors))
        # a measured bar is valid in the oldest app's shape
        head = self.store.item("clock", "1.0.1", row={"metadata": {"standaloneBar": True, "resourceTier": "light"}, "parts": {"bar": {"bytes": 1, "files": 1}}}).commit()
        self.assertEqual(check(self.git, pins({"clock": {"commit": head, "version": "1.0.1"}}), head), ([], []))

    def test_an_unmeasured_version_cannot_be_pinned_unless_paused(self):
        # Pull requests leave measuring to the Store, so the stable pin is where it is required.
        for metadata in ({}, {"standaloneBar": True}, {"componentsOnly": True}):
            head = self.store.item("clock", "1.0.0", row={"metadata": metadata}).commit()
            errors, _ = check(self.git, pins({"clock": {"commit": head, "version": "1.0.0"}}), head)
            self.assertTrue(any("1.0.0 has no lab measurement at that commit" in error for error in errors), (metadata, errors))
        paused = pins({"clock": {"commit": head, "version": "1.0.0", "paused": "waiting for the lab"}})
        self.assertFalse([error for error in check(self.git, paused, head)[0] if "lab measurement" in error])
        head = self.store.item("clock", "1.0.1", row={"metadata": {"componentsOnly": True, "resourceTier": "heavy"}}).commit()
        self.assertEqual(check(self.git, pins({"clock": {"commit": head, "version": "1.0.1"}}), head), ([], []))

    def test_paused_stops_installs_without_hiding_the_item(self):
        head = self.store.item("clock", "1.0.0").commit()
        tree = self.view(pins({"clock": {"commit": head, "version": "1.0.0", "paused": "crashes on start"}}))
        row = self.show(tree, "subshells/registry.json")["subshells"][0]
        self.assertEqual((row["downloadPaused"], row["downloadPauseReason"]), (True, "crashes on start"))
        self.assertTrue(self.show(tree, "tracks.json")["subshells"][0]["stable"]["row"]["downloadPaused"])

    def test_an_unpinned_item_is_left_out_of_main_but_listed_for_unstable(self):
        first = self.store.item("clock", "1.0.0").commit()
        source = self.store.item("radio", "0.1.0").commit()
        tree = self.view(pins({"clock": {"commit": first, "version": "1.0.0"}}))
        self.assertEqual(git(self.store.root, "ls-tree", "--name-only", f"{tree}:subshells").split(), ["clock", "registry.json"])
        self.assertEqual([row["id"] for row in self.show(tree, "subshells/registry.json")["subshells"]], ["clock"])
        listed = {row["id"]: row for row in self.show(tree, "tracks.json")["subshells"]}
        self.assertIsNone(listed["radio"]["stable"])
        self.assertEqual(listed["radio"]["unstable"]["commit"], source)
        self.assertEqual(self.show(tree, "tracks.json")["from"], source)
        # everything outside the item folders comes from unstable-dev, rices only once one is pinned
        self.assertEqual(git(self.store.root, "rev-parse", f"{tree}:tools"), git(self.store.root, "rev-parse", "HEAD:tools"))
        self.assertNotIn("rices", git(self.store.root, "ls-tree", "--name-only", tree).split())

    def test_a_bundle_reaches_clients_through_tracks_json_only(self):
        # v1 desktops still read main's bundles/registry.json, in a format this one is not
        self.store.item("clock", "1.0.0")
        folder = self.store.root / "bundles/gamer"
        folder.mkdir(parents=True)
        (folder / "item.toml").write_text('version = "1.0.0"\n')
        manifest = json_bytes({"files": []})
        (folder / "manifest.json").write_bytes(manifest)
        row = {"id": "gamer", "version": "1.0.0", "path": "bundles/gamer", "manifestSha256": hashlib.sha256(manifest).hexdigest()}
        (self.store.root / "bundles/registry.json").write_bytes(json_bytes({"schema": 1, "bundles": [row]}))
        head = self.store.commit()
        for chosen in (pins(), pins(bundles={"gamer": {"commit": head, "version": "1.0.0"}})):
            self.assertEqual(load_pins(format_pins(chosen)), chosen)
            self.assertEqual(check(self.git, chosen, head), ([], []))
            tree = self.view(chosen)
            self.assertNotIn("bundles", git(self.store.root, "ls-tree", "--name-only", tree).split())
            listed = self.show(tree, "tracks.json")["bundles"][0]
            self.assertEqual(listed["unstable"]["row"], row)
            self.assertEqual(listed["stable"], {"commit": head, "row": row} if chosen["bundles"] else None)
        self.assertNotIn("bundles", format_pins(pins()))

    def test_a_pin_keeps_its_bytes_after_unstable_moves_on_or_drops_the_item(self):
        first = self.store.item("clock", "1.0.0").commit()
        self.store.item("clock", "2.0.0").commit()
        head = self.store.drop("clock").commit()
        chosen = pins({"clock": {"commit": first, "version": "1.0.0"}})
        errors, warnings = check(self.git, chosen, head)
        self.assertEqual(errors, [])
        self.assertTrue(any("gone from unstable-dev" in warning for warning in warnings))
        tree = self.view(chosen)
        self.assertEqual(git(self.store.root, "rev-parse", f"{tree}:subshells/clock"), git(self.store.root, "rev-parse", f"{first}:subshells/clock"))
        self.assertIsNone(self.show(tree, "tracks.json")["subshells"][0]["unstable"])

    def test_re_pinning_the_same_version_with_other_files_warns(self):
        first = self.store.item("clock", "1.0.0").commit()
        previous = git(self.store.root, "commit-tree", self.view(pins({"clock": {"commit": first, "version": "1.0.0"}})), "-m", "view")
        second = self.store.item("clock", "1.0.0", body="Item {} fixed").commit()
        errors, warnings = check(self.git, pins({"clock": {"commit": second, "version": "1.0.0"}}), second, previous)
        self.assertEqual(errors, [])
        self.assertTrue(any("raise the version" in warning for warning in warnings), warnings)
        # rolling back to an older commit is a normal re-pin
        third = self.store.item("clock", "1.1.0").commit()
        self.assertEqual(check(self.git, pins({"clock": {"commit": first, "version": "1.0.0"}}), third, previous), ([], []))

    def test_stable_json_is_strict_and_one_item_per_line(self):
        for text in ('{"schema": 2, "subshells": {}, "rices": {}}', '{"schema": 1, "subshells": {"x": {"commit": "a", "version": "1"}}, "rices": {}}',
                     '{"schema": 1, "subshells": {"clock": {"commit": "' + "a" * 40 + '", "version": "1", "channel": "beta"}}, "rices": {}}'):
            with self.assertRaises(TrackError):
                load_pins(text)
        chosen = pins({"clock": {"commit": "a" * 40, "version": "1.0.0"}, "alarm": {"commit": "b" * 40, "version": "2.0.0", "paused": "why"}})
        text = format_pins(chosen)
        self.assertEqual(load_pins(text), chosen)
        self.assertEqual(text.splitlines()[3:5], [
            '    "alarm": {"commit": "' + "b" * 40 + '", "version": "2.0.0", "paused": "why"},',
            '    "clock": {"commit": "' + "a" * 40 + '", "version": "1.0.0"}',
        ])

    def test_build_refuses_a_source_without_pins(self):
        self.store.item("clock", "1.0.0").commit()
        err, out = io.StringIO(), io.StringIO()
        with contextlib.redirect_stderr(err), contextlib.redirect_stdout(out):
            self.assertEqual(stable.main(["--root", str(self.store.root), "build"]), 1)
            # a branch cut before stable.json existed still passes its checks
            self.assertEqual(stable.main(["--root", str(self.store.root), "check"]), 0)
        self.assertIn("refusing to build an empty stable view", err.getvalue())
        self.assertIn("nothing pinned", out.getvalue())

    def test_cli_builds_from_committed_pins(self):
        head = self.store.item("clock", "1.0.0").commit()
        (self.store.root / "stable.json").write_text(format_pins(pins({"clock": {"commit": head, "version": "1.0.0"}})))
        source = self.store.commit("pin")
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            self.assertEqual(stable.main(["--root", str(self.store.root), "check", "--previous", "none"]), 0)
            self.assertEqual(stable.main(["--root", str(self.store.root), "build", "--source", source]), 0)
        tree = out.getvalue().split()[-1]
        self.assertEqual(self.show(tree, "stable.json")["subshells"]["clock"]["version"], "1.0.0")


def workflow_script(workflow: str, step: str) -> str:
    """The `run: |` block of one named step, dedented."""
    lines = (ROOT / ".github/workflows" / workflow).read_text().splitlines()
    start = next(i for i, line in enumerate(lines) if line.strip() == f"- name: {step}")
    run = next(i for i in range(start, len(lines)) if lines[i].strip() == "run: |")
    indent = len(lines[run]) - len(lines[run].lstrip()) + 2
    body = []
    for line in lines[run + 1:]:
        if line.strip() and len(line) - len(line.lstrip()) < indent:
            break
        body.append(line[indent:])
    return "\n".join(body) + "\n"


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.temp = Path(temp.name)
        (self.temp / "repo").mkdir()
        self.store = Store(self.temp / "repo")
        shutil.copytree(ROOT / "tools", self.store.root / "tools", dirs_exist_ok=True, ignore=shutil.ignore_patterns("__pycache__", "lab"))
        self.main = self.store.item("clock", "1.0.0").commit("old main")
        self.move("main", self.main)
        (self.store.root / "stable.json").write_text(format_pins(pins({"clock": {"commit": self.main, "version": "1.0.0"}})))
        self.source = self.store.item("clock", "1.1.0").commit("unstable")
        self.move("unstable-dev", self.source)

    def move(self, branch: str, commit: str):
        git(self.store.root, "update-ref", f"refs/remotes/origin/{branch}", commit)

    def run_build(self, check: bool = True) -> dict[str, str]:
        output, summary = self.temp / "output", self.temp / "summary"
        output.write_text("")
        env = os.environ | {"GITHUB_OUTPUT": str(output), "GITHUB_STEP_SUMMARY": str(summary),
                            "GIT_AUTHOR_NAME": "bot", "GIT_AUTHOR_EMAIL": "bot@example.invalid",
                            "GIT_COMMITTER_NAME": "bot", "GIT_COMMITTER_EMAIL": "bot@example.invalid"}
        script = workflow_script("stable-view.yml", "Build the view on top of main")
        result = subprocess.run(["bash", "-c", script], cwd=self.store.root, env=env, check=check, capture_output=True, text=True)
        self.stderr = result.stderr
        return dict(line.split("=", 1) for line in output.read_text().splitlines()) | ({} if check else {"exit": str(result.returncode)})

    def test_the_view_commit_moves_main_forward_and_is_skipped_when_unchanged(self):
        first = self.run_build()
        self.assertEqual(first["changed"], "true")
        commit = first["commit"]
        self.assertEqual(git(self.store.root, "rev-parse", f"{commit}^"), self.main)
        self.assertEqual(json.loads(git(self.store.root, "show", f"{commit}:tracks.json"))["from"], self.source)
        self.assertEqual(git(self.store.root, "rev-parse", f"{commit}:subshells/clock"), git(self.store.root, "rev-parse", f"{self.main}:subshells/clock"))
        self.move("main", commit)
        self.assertEqual(self.run_build(), {"changed": "false"})
        # the next push builds on the earlier view, which is not in unstable-dev's history
        newer = self.store.item("clock", "1.2.0").commit("newer")
        self.move("unstable-dev", newer)
        self.assertEqual(git(self.store.root, "rev-parse", f"{self.run_build()['commit']}^"), commit)

    def test_a_hand_commit_on_main_stops_the_view_instead_of_being_reverted(self):
        git(self.store.root, "checkout", "-q", "-b", "hotfix", self.main)
        hotfix = self.store.item("clock", "1.0.1").commit("hotfix straight on main")
        git(self.store.root, "checkout", "-q", "unstable-dev")
        self.move("main", hotfix)
        result = self.run_build(check=False)
        self.assertEqual(result["exit"], "1")
        self.assertNotIn("commit", result)
        self.assertIn("not a stable view", self.stderr)
        # merging main into unstable-dev is the way out: main is then in its history
        git(self.store.root, "merge", "-q", "--no-edit", "-s", "ours", "hotfix")
        self.move("unstable-dev", git(self.store.root, "rev-parse", "HEAD"))
        self.assertEqual(git(self.store.root, "rev-parse", f"{self.run_build()['commit']}^"), hotfix)

    def test_a_re_run_of_an_older_push_leaves_main_alone(self):
        newer = self.store.item("clock", "1.2.0").commit("newer")
        self.move("unstable-dev", newer)
        git(self.store.root, "checkout", "-q", "--detach", self.source)
        self.assertEqual(self.run_build(), {"changed": "false"})

    def test_main_only_moves_forward_and_waits_for_the_release_bot(self):
        view = (ROOT / ".github/workflows/stable-view.yml").read_text()
        push = workflow_script("stable-view.yml", "Move main forward")
        self.assertIn('"$COMMIT:refs/heads/main"', push)
        self.assertNotIn("--force", push)
        self.assertIn("cancel-in-progress: false", view)
        self.assertIn("if: steps.bot.outputs.ready == 'true'", view)
        self.assertIn("Dry run:", workflow_script("stable-view.yml", "Look for the release bot"))
        # the job mints a token that can write main, so no action may move under it
        for line in view.splitlines():
            if "uses:" in line:
                self.assertRegex(line, r"uses: [\w./-]+@[0-9a-f]{40}\b")
        check_workflow = (ROOT / ".github/workflows/check.yml").read_text()
        self.assertIn("branches-ignore: [main]", check_workflow)
        self.assertIn("tools/stable.py check", check_workflow)


    def test_forward_only_lives_in_a_ruleset_nobody_bypasses(self):
        rulesets = json.loads((ROOT / ".github/branch-protection.json").read_text())
        for ruleset in rulesets:
            rules = {rule["type"] for rule in ruleset["rules"]}
            if ruleset["bypass_actors"]:
                self.assertFalse(rules & {"deletion", "non_fast_forward"}, ruleset["name"])
        guard = next(r for r in rulesets if not r["bypass_actors"])
        self.assertEqual({rule["type"] for rule in guard["rules"]}, {"deletion", "non_fast_forward"})
        self.assertEqual(set(guard["conditions"]["ref_name"]["include"]), {"~DEFAULT_BRANCH", "refs/heads/unstable-dev"})


class FirstViewTests(unittest.TestCase):
    def test_the_first_view_is_byte_identical_to_main_before_it(self):
        repo = Git(ROOT)
        try:
            head = repo.resolve("HEAD")
        except TrackError:
            head = None
        if head is None or repo.resolve(FIRST_VIEW) != FIRST_VIEW or not repo.is_ancestor(FIRST_VIEW, head):
            self.skipTest("needs the full catalogue history")
        rows = json.loads(repo.show(FIRST_VIEW, "subshells/registry.json"))["subshells"]
        chosen = pins({row["id"]: {"commit": FIRST_VIEW, "version": row["version"]} for row in rows})
        self.assertEqual(check(repo, chosen, head)[0], [])
        common = Path(git(ROOT, "rev-parse", "--path-format=absolute", "--git-common-dir"))
        # write the view's objects aside so the test leaves the real object store alone
        with tempfile.TemporaryDirectory() as objects, mock.patch.dict(os.environ, {
            "GIT_OBJECT_DIRECTORY": objects, "GIT_ALTERNATE_OBJECT_DIRECTORIES": str(common / "objects"),
        }):
            tree = build(repo, chosen, head)
            self.assertEqual(repo.text("rev-parse", f"{tree}:subshells"), repo.text("rev-parse", f"{FIRST_VIEW}:subshells"))
            self.assertIsNone(repo.show(tree, "rices/registry.json"))


if __name__ == "__main__":
    unittest.main()
