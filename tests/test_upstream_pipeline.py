from pathlib import Path
import importlib.util
import json
import os
import shutil
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest import mock

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "tools"))
from ryostore_tools.upstream import cli
from ryostore_tools.upstream.model import CONFIG
from ryostore_tools.upstream.repository import git
from ryostore_tools.upstream.source import GitSource
from ryostore_tools.catalogue import build


def make_port(parent):
    spec = importlib.util.spec_from_file_location("output_scaffold", REPO / "tools/new.py")
    scaffold = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(scaffold)
    root, upstream = parent / "port", parent / "source"
    root.mkdir(); upstream.mkdir()
    (root / "subshells").mkdir()
    shutil.copytree(REPO / "templates", root / "templates")
    shutil.copytree(REPO / "schema", root / "schema")
    item = scaffold.scaffold(root, "subshell", "new-shell")
    for path in (root, upstream):
        git(path, "init", "-b", "main")
        git(path, "config", "user.name", "Contributor")
        git(path, "config", "user.email", "test@example.test")
    (upstream / "src").mkdir()
    code = upstream / "src/Main.qml"
    code.write_bytes((item / "qml/components/bar/new-shell/Main.qml").read_bytes())
    git(upstream, "add", "."); git(upstream, "commit", "-m", "Initial")
    baseline = git(upstream, "rev-parse", "HEAD").stdout.strip()
    config = {"schema": 1, "enabled": True, "reason": "", "repository": "example/shell", "branch": "main", "revision": baseline,
              "roots": ["src/"], "mappings": {"src/Main.qml": "qml/components/bar/new-shell/Main.qml"}, "protected": [], "excluded": {}, "bindingSources": []}
    (item / CONFIG).parent.mkdir(parents=True)
    (item / CONFIG).write_text(json.dumps(config))
    build(root, [], check=False)
    git(root, "add", "."); git(root, "commit", "-m", "Initial port")
    git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
    code.write_text("// new upstream\n" + code.read_text())
    git(upstream, "add", "."); git(upstream, "commit", "-m", "New upstream")
    args = SimpleNamespace(root=str(root), item="new-shell", command="prepare", base="main", cache=str(parent / "cache"), out=str(parent / "report"))
    return root, upstream, item, args


class PipelineTest(unittest.TestCase):
    def test_symlinked_generated_registry_cannot_overwrite_a_notice(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            git(root, "switch", "-c", "upstream/new-shell")
            notice = item / "NOTICE"
            notice.write_bytes(b"Contributors retain their notice\n")
            registry = root / "subshells/registry.json"
            registry.unlink(); registry.symlink_to("new-shell/NOTICE")
            git(root, "add", "."); git(root, "commit", "-m", "Contributor change")
            before = {path: path.read_bytes() for path in (notice, item / CONFIG, item / "qml/components/bar/new-shell/Main.qml", item / "item.toml")}
            before_head = git(root, "rev-parse", "HEAD").stdout
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                with self.assertRaisesRegex(ValueError, "[Ss]ymlink"):
                    cli.run(args)
            self.assertEqual(before_head, git(root, "rev-parse", "HEAD").stdout)
            self.assertEqual(before, {path: path.read_bytes() for path in before})
            self.assertFalse(git(root, "status", "--porcelain").stdout.strip())

    def test_generated_write_failure_rolls_back_pin_runtime_and_outputs(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            watched = [item / CONFIG, item / "item.toml", item / "qml/components/bar/new-shell/Main.qml", item / "manifest.json", root / "subshells/registry.json"]
            before = {path: path.read_bytes() for path in watched}
            before_head = git(root, "rev-parse", "HEAD").stdout
            original_write = Path.write_bytes

            def fail_after_output_write(path, data):
                original_write(path, data)
                if path == item / "manifest.json" and data != before[path]:
                    raise OSError("Simulated full disk during generation")

            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))), mock.patch.object(Path, "write_bytes", fail_after_output_write):
                with self.assertRaisesRegex(OSError, "full disk"):
                    cli.run(args)
            self.assertEqual(before_head, git(root, "rev-parse", "HEAD").stdout)
            self.assertEqual(before, {path: path.read_bytes() for path in watched})
            self.assertFalse(git(root, "status", "--porcelain").stdout.strip())

    def test_refused_and_conflicting_files_do_not_cost_the_rest_of_the_update(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            config = json.loads((item / CONFIG).read_text())
            config["mappings"].update({"src/Good.qml": "qml/parts/Good.qml", "src/Bound.qml": "qml/parts/Bound.qml"})
            (item / CONFIG).write_text(json.dumps(config))
            main = item / "qml/components/bar/new-shell/Main.qml"
            main.write_text(main.read_text().replace("implicitHeight: 44", "implicitHeight: 45"))
            build(root, [], check=False)
            git(root, "add", "."); git(root, "commit", "-m", "Local edit")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            code = upstream / "src/Main.qml"
            code.write_text(code.read_text().replace("implicitHeight: 44", "implicitHeight: 46"))
            (upstream / "src/Good.qml").write_text("import QtQuick\nItem {}\n \n")
            (upstream / "src/Bound.qml").write_text("import QtQuick\nimport not.a.module\nItem {}\n")
            git(upstream, "add", "."); git(upstream, "commit", "-m", "More parts")
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
            self.assertTrue((item / "qml/parts/Good.qml").is_file())
            self.assertFalse((item / "qml/parts/Bound.qml").exists())
            self.assertTrue(main.read_text().startswith("// new upstream"))
            self.assertIn("implicitHeight: 45", main.read_text())
            self.assertEqual(json.loads((item / CONFIG).read_text())["upstreams"][0]["revision"], git(upstream, "rev-parse", "HEAD").stdout.strip())
            reasons = {c["target"]: c["reason"] for c in json.loads((item / "data/upstream/conflicts.json").read_text())["conflicts"]}
            self.assertEqual(set(reasons), {"qml/parts/Bound.qml", "qml/components/bar/new-shell/Main.qml"})
            self.assertIn("not.a.module", reasons["qml/parts/Bound.qml"])
            self.assertIn("- [ ] QML module `not.a.module`, used by qml/parts/Bound.qml", (item / "data/upstream/UPDATE.md").read_text())
            with self.assertRaises(ValueError):
                build(root, [], check=True)

    def test_a_dead_import_in_an_untouched_file_is_listed_and_the_update_goes_on(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            write = lambda path, text: (path.parent.mkdir(parents=True, exist_ok=True), path.write_text(text))
            config = json.loads((item / CONFIG).read_text())
            config["mappings"]["src/kit/Old.qml"] = "qml/kit/Old.qml"
            (item / CONFIG).write_text(json.dumps(config))
            build(root, [], check=False)
            git(root, "add", "."); git(root, "commit", "-m", "Follow the kit")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            write(upstream / "src/kit/Old.qml", "import QtQuick\nItem {}\n")
            git(upstream, "add", "."); git(upstream, "commit", "-m", "A kit")
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
                self.assertTrue((item / "qml/kit/Old.qml").is_file())
                write(item / "qml/Own.qml", 'import QtQuick\nimport "kit"\nItem {}\n')
                build(root, [], check=False)
                git(root, "add", "."); git(root, "commit", "-m", "Ryoku's own file uses the kit")
                git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
                (upstream / "src/kit/Old.qml").unlink()
                write(upstream / "src/Main.qml", (upstream / "src/Main.qml").read_text() + "// newest\n")
                git(upstream, "add", "-A"); git(upstream, "commit", "-m", "The kit goes")
                self.assertEqual(cli.run(args), 0)
            report = json.loads((item / "data/upstream/report.json").read_text())
            self.assertEqual(report["blockers"], [])
            self.assertTrue(any("qml/Own.qml:2" in line and "points at nothing" in line for line in report["todo"]), report["todo"])
            self.assertIn("// newest", (item / "qml/components/bar/new-shell/Main.qml").read_text())

    def test_new_pictures_sounds_and_themes_are_taken_or_named(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            config = json.loads((item / CONFIG).read_text())
            config["mappings"]["src/wall.png"] = "qml/assets/wall.png"
            config["excluded"] = {"src/sf.ttf": "Its licence allows Apple devices only."}
            (item / CONFIG).write_text(json.dumps(config))
            (item / "screenshots").mkdir(exist_ok=True)
            (item / "screenshots/copy.webp").write_bytes(b"the same picture")
            git(root, "add", "."); git(root, "commit", "-m", "Follow a wallpaper")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            (upstream / "themes").mkdir()
            for name, data in {"src/wall.png": b"wall", "src/sf.ttf": b"font", "src/chime.ogg": b"chime",
                               "themes/dusk.toml": b"a = 1", "src/renamed.webp": b"the same picture"}.items():
                (upstream / name).write_bytes(data)
            git(upstream, "add", "."); git(upstream, "commit", "-m", "Media")
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
            media = json.loads((item / "data/upstream/report.json").read_text())["media"]
            self.assertEqual((media["theirs"], media["here"]), (5, 2))
            self.assertEqual(media["left"], ["src/chime.ogg: no place in the port yet", "src/sf.ttf: Its licence allows Apple devices only.",
                                             "themes/dusk.toml: no place in the port yet"])
            self.assertIn("src/chime.ogg", (item / "data/upstream/UPDATE.md").read_text())

    def test_two_real_updates_keep_local_commit_credit_and_third_run_is_noop(self):
        spec = importlib.util.spec_from_file_location("pipeline_scaffold", REPO / "tools/new.py")
        scaffold = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(scaffold)
        with tempfile.TemporaryDirectory() as folder:
            parent = Path(folder)
            root, upstream = parent / "port", parent / "source"
            root.mkdir(); upstream.mkdir()
            (root / "subshells").mkdir()
            shutil.copytree(REPO / "templates", root / "templates")
            shutil.copytree(REPO / "schema", root / "schema")
            item = scaffold.scaffold(root, "subshell", "new-shell")
            for path, author in ((root, "Local Maintainer"), (upstream, "Upstream Contributor")):
                git(path, "init", "-b", "main")
                git(path, "config", "user.name", author)
                git(path, "config", "user.email", "test@example.test")

            def commit(path, subject):
                git(path, "add", "--all")
                git(path, "commit", "-m", subject)
                return git(path, "rev-parse", "HEAD").stdout.strip()

            (upstream / "src").mkdir()
            source_file = upstream / "src/Main.qml"
            source_file.write_bytes((item / "qml/components/bar/new-shell/Main.qml").read_bytes())
            baseline = commit(upstream, "Original source")
            cfg = {"schema": 2, "enabled": True, "reason": "", "origin": "upstream",
                   "upstreams": [{"repo": "example/shell", "branch": "main", "revision": baseline}],
                   "rules": [], "exceptions": {"src/Main.qml": "qml/components/bar/new-shell/Main.qml"}, "excluded": {}, "adapters": [],
                   "identityExclusions": {}, "bindingSources": []}
            (item / CONFIG).parent.mkdir(parents=True)
            (item / CONFIG).write_text(json.dumps(cfg))
            build(root, [], check=False)
            commit(root, "Port source")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            source_file.write_text("// Upstream first revision\n" + source_file.read_text())
            first = commit(upstream, "Improve original source")
            args = SimpleNamespace(root=str(root), item="new-shell", command="prepare", base="main", cache=str(parent / "cache"), out=str(parent / "report"))
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
                self.assertEqual(json.loads((item / CONFIG).read_text())["upstreams"][0]["revision"], first)
                code = item / "qml/components/bar/new-shell/Main.qml"
                lines = code.read_text().splitlines()
                lines.insert(len(lines) // 2, "// Contributor's retained change")
                code.write_text("\n".join(lines) + "\n")
                contributor = commit(root, "Contribute improvement")
                source_file.write_text("// Upstream second revision\n" + source_file.read_text())
                second = commit(upstream, "Improve again")
                self.assertEqual(cli.run(args), 0)
                self.assertIn("Contributor's retained change", code.read_text())
                self.assertIn("Upstream second revision", code.read_text())
                self.assertEqual(git(root, "merge-base", "--is-ancestor", contributor, "HEAD").returncode, 0)
                credits = json.loads((item / "data/upstream/credits.json").read_text())
                self.assertEqual({c["sha"] for c in credits["upstream"]}, {first, second})
                self.assertIn("Upstream Contributor", {c["author"] for c in credits["upstream"]})
                self.assertIn(contributor, {c["sha"] for c in credits["local"]})
                previous = git(root, "rev-parse", "HEAD").stdout
                output = parent / "github-output"
                with mock.patch.dict(os.environ, {"GITHUB_OUTPUT": str(output)}):
                    self.assertEqual(cli.run(args), 0)
                self.assertIn("changed=false", output.read_text())
                self.assertIn("publish=true", output.read_text())
                self.assertEqual(git(root, "rev-parse", "HEAD").stdout, previous)
                self.assertFalse(git(root, "status", "--porcelain").stdout.strip())


if __name__ == "__main__":
    unittest.main()
