"""The fixed rules that settle upstream rows on their own, each with a row the open drafts had and a case it
must leave alone."""
from pathlib import Path
import json
import sys
import tempfile
from types import SimpleNamespace
import tomllib
import unittest
from unittest import mock

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "tools"))
from ryostore_tools.catalogue import build
from ryostore_tools.upstream import causes, cli, follow, shared
from ryostore_tools.upstream.model import CONFIG, conflict_problems
from ryostore_tools.upstream.repository import git
from ryostore_tools.upstream.source import GitSource

from test_upstream_pipeline import make_port


DEAD = "points at nothing in the item, so this file cannot load"


def dead(target, path, *also):
    row = {"kind": "store", "path": target[4:], "target": target,
           "reason": f"not allowed by the store's checks: relative import '{path}' {DEAD}"}
    return dict(row, also=list(also)) if also else row


class CauseTest(unittest.TestCase):
    ROWS = [dead("qml/components/Logo.qml", "../port/core/Scheme"),
            dead("qml/modules/bar/Bar.qml", "../../port/core/Scheme", "repeating Timer with running: true")]

    def test_one_missing_folder_is_one_entry_that_keeps_other_faults(self):
        [row] = causes.fold(self.ROWS)
        self.assertEqual(row["path"], "qml/port/core/Scheme")
        self.assertEqual([f["target"] for f in row["files"]], ["qml/components/Logo.qml", "qml/modules/bar/Bar.qml"])
        self.assertEqual(row["files"][1]["also"], ["repeating Timer with running: true"])
        self.assertEqual(causes.unfold([row]), self.ROWS)
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "data/upstream").mkdir(parents=True)
            (Path(folder) / "data/upstream/conflicts.json").write_text(json.dumps({"schema": 1, "conflicts": [row]}))
            [problem] = conflict_problems(Path(folder))
        self.assertIn("qml/modules/bar/Bar.qml (repeating Timer", problem)
        done, left = causes.resolved([row], ["qml/port/core/Scheme"])
        self.assertEqual(len(done), 2)
        self.assertEqual([(r["target"], r["reason"]) for r in left],
                         [("qml/modules/bar/Bar.qml", "not allowed by the store's checks: repeating Timer with running: true")])

    def test_different_causes_and_single_files_stay_as_they_are(self):
        rows = [self.ROWS[0], dead("qml/daemons/IpcReceiver.qml", "../port/core/Ipc")]
        self.assertEqual(causes.fold(rows), rows)

    def test_every_finding_of_a_refused_file_is_kept(self):
        error = ValueError("subshells/x/qml/A.qml:3: first\nsubshells/x/qml/A.qml:9: second\nsubshells/x/qml/A.qml:12: first")
        plan = SimpleNamespace(changes=[{"local": "qml/A.qml"}], writes={"qml/A.qml": b""})
        reason = cli.refused_files(Path("x"), SimpleNamespace(raw={}), plan, error)["qml/A.qml"]
        self.assertEqual(causes.split(reason), {"reason": "not allowed by the store's checks: first", "also": ["second"]})


class LinkTest(unittest.TestCase):
    def test_an_import_through_a_folder_link_names_the_folder_behind_it(self):
        rewrite = follow.follow_links({"qml/apps/modules/common/video": "qml/modules/common/video"})
        self.assertEqual(rewrite('import "../modules/common/video"\n', "qml/apps/video/VideoWindow.qml"),
                         'import "../../modules/common/video"\n')
        self.assertIsNone(rewrite('import "../modules/common/videos"\n', "qml/apps/video/VideoWindow.qml"))


class SharedTest(unittest.TestCase):
    LINE = "subshells/s/qml/A.qml:4: {} may load one of {}, which part 'dock/x' does not hold; declare it"

    def test_a_fixed_path_is_declared_and_a_built_one_is_not(self):
        fixed = [("'scripts/apps/launch-settings.sh'", "data/scripts/apps/launch-settings.sh"),
                 ("'${Directories.scriptPath}/sysmon/run.sh'", "data/scripts/sysmon/run.sh")]
        built = [("'Row.qml'", "qml/modules/Row.qml"), ("'${notesDir}/index.json'", "qml/assets/index.json"), ("'\"pages/\" + name'", "qml/pages/A.qml"),
                 ("'/index.json'", "qml/assets/index.json")]
        error = "\n".join(self.LINE.format(*row) for row in fixed + built)
        error += "\n" + self.LINE.format("'x.qml'", "qml/a/x.qml, qml/b/x.qml")
        self.assertEqual(list(shared.literal_loads(error, "s", lambda path: True)), [path for _, path in fixed])

    def test_a_new_script_stays_with_a_person_and_a_new_picture_does_not(self):
        error = "\n".join(self.LINE.format(f"'{path}'", path) for path in ("services/agent-repo.sh", "assets/click.wav", "scripts/open.sh"))
        self.assertEqual(list(shared.literal_loads(error, "s", lambda path: path == "scripts/open.sh")), ["assets/click.wav", "scripts/open.sh"])

    def test_the_file_joins_the_shared_list_and_the_rest_stays(self):
        text = 'id = "s"\n\n[shell]\nentry = "qml/A.qml"\nshared = ["qml/services/g"]\n\n[[provides.dock]]\nid = "d"\n'
        out = shared.declare(text, ["data/x.sh"])
        self.assertEqual(tomllib.loads(out)["shell"]["shared"], ["qml/services/g", "data/x.sh"])
        self.assertEqual(out.replace(', "data/x.sh"', ""), text)
        self.assertEqual(tomllib.loads(shared.declare('[shell]\nentry = "a"\n', ["data/x.sh"]))["shell"]["shared"], ["data/x.sh"])


class PipelineRulesTest(unittest.TestCase):
    def test_a_test_file_that_something_names_comes_along(self):
        names = {"qml/tests/Probe.js": b"", "qml/tests/shot.qml": b""}
        keep = lambda text: follow.unused_tests(names, [("qml/User.qml", text)])
        self.assertEqual(keep('import "tests/Probe.js" as Probe\n'), {"qml/tests/shot.qml"})
        self.assertEqual(keep('import "tests"\n'), set())
        self.assertEqual(keep('Loader { source: "tests/" + name }'), set())
        self.assertEqual(keep('// tests/shot.qml covers it\nItem { source: "screenshot.qml" }'), set(names))

    def test_an_unused_test_file_is_listed_as_settled(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            config = json.loads((item / CONFIG).read_text())
            config["mappings"]["src/tests/Lone.qml"] = "qml/tests/Lone.qml"
            (item / CONFIG).write_text(json.dumps(config))
            git(root, "add", "."); git(root, "commit", "-m", "Map tests")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            (upstream / "src/tests").mkdir()
            (upstream / "src/tests/Lone.qml").write_text("import QtQuick\nimport QtTest\nItem {}\n")
            git(upstream, "add", "."); git(upstream, "commit", "-m", "Tests")
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
            self.assertFalse((item / "qml/tests/Lone.qml").exists())
            report = json.loads((item / "data/upstream/report.json").read_text())
            self.assertEqual(report["conflicts"], [])
            self.assertIn("qml/tests/Lone.qml", [row["file"] for row in report["settled"]])

    def test_a_folder_link_is_followed_and_a_link_to_unmapped_files_still_asks(self):
        with tempfile.TemporaryDirectory() as folder:
            root, upstream, item, args = make_port(Path(folder))
            config = json.loads((item / CONFIG).read_text())
            config = {"schema": 2, "enabled": True, "reason": "", "origin": "upstream",
                      "upstreams": [{"repo": "example/shell", "branch": "main", "revision": config["revision"]}],
                      "rules": [{"from": "src/apps/**", "to": "qml/apps/**"}, {"from": "src/modules/**", "to": "qml/modules/**"}],
                      "exceptions": config["mappings"], "excluded": {}, "adapters": [], "identityExclusions": {}, "bindingSources": []}
            (item / CONFIG).write_text(json.dumps(config))
            git(root, "add", "."); git(root, "commit", "-m", "Rules")
            git(root, "update-ref", "refs/remotes/origin/main", "HEAD")
            for path, text in (("modules/video/Player.qml", "import QtQuick\nItem {}\n"), ("loose/Note.qml", "Item {}\n"),
                               ("apps/Window.qml", 'import QtQuick\nimport "video"\nItem {}\n')):
                (upstream / "src" / path).parent.mkdir(parents=True, exist_ok=True)
                (upstream / "src" / path).write_text(text)
            (upstream / "src/apps/video").symlink_to("../modules/video")
            (upstream / "src/apps/loose").symlink_to("../loose")
            git(upstream, "add", "."); git(upstream, "commit", "-m", "Links")
            with mock.patch.object(cli, "GitSource", side_effect=lambda cache, repo, branch, pins, fetch=True: GitSource(cache, repo, branch, pins, remote=str(upstream))):
                self.assertEqual(cli.run(args), 0)
            self.assertIn('import "../modules/video"', (item / "qml/apps/Window.qml").read_text())
            conflicts = json.loads((item / "data/upstream/conflicts.json").read_text())["conflicts"]
            self.assertEqual([(c["target"], c["kind"]) for c in conflicts], [("qml/apps/loose", "link")])


if __name__ == "__main__":
    unittest.main()
