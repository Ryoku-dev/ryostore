"""`ryostore new`, `test --check` and the pull request body, on every starter."""

from __future__ import annotations

import contextlib
import io
import os
from pathlib import Path
import re
import sys
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import contribute
from ryostore_tools import standards
from ryostore_tools.submissions import evaluate, repository_image, screenshot_references

README = """# Clock

## What it does
Shows the time in two cities.

## How you use it
Place it on the desktop and pick the cities in its menu.

## Why install it
It reads well from across the room.
"""


class ContributeTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.folder = Path(temporary.name)
        patches = mock.patch.object(contribute, "ryoku_version", return_value="2.0"), mock.patch.dict(os.environ, {"GIT_CONFIG_GLOBAL": "/dev/null"})
        for patch in patches:
            patch.start()
            self.addCleanup(patch.stop)

    def check(self, target: Path):
        folder, metadata = contribute.folder_item(target)
        return contribute.Checked(folder, metadata, Path(tempfile.mkdtemp(dir=self.folder)))

    def finished(self, kind: str = "widget") -> Path:
        """A starter with everything a person has to write themselves."""
        target = contribute.new(kind, "City Clock", self.folder)
        path = target / "item.toml"
        text = path.read_text()
        text = re.sub(r"your-github(?=/)", "someone", text).replace('"Your Name"', '"Someone"')
        text = re.sub(r'(?m)^description = .*$', f'description = "{"Two cities side by side, with the hour hand of each in its own colour. " * 2}"', text)
        text = text.replace("screenshots = []", "screenshots = [" + ", ".join(f'"screenshots/{n}.webp"' for n in range(4)) + "]")
        path.write_text(text)
        notice = target / "NOTICE"
        notice.write_text(notice.read_text().replace("your-github", "someone").replace("Your Name", "Someone"))
        (target / "README.md").write_text(README)
        (target / "screenshots").mkdir()
        # real pictures with one byte of padding each, so they differ
        picture = next(path for path in sorted((ROOT / "subshells").glob("*/screenshots/*.webp")) if min(standards.webp_dimensions(path)) >= 720).read_bytes()
        for index, name in enumerate(["preview.webp", *(f"screenshots/{n}.webp" for n in range(4))]):
            data = picture + b"JUNK" + (2).to_bytes(4, "little") + bytes([index, 0])
            (target / name).write_bytes(data[:4] + (len(data) - 8).to_bytes(4, "little") + data[8:])
        return target

    def test_every_starter_works_before_it_is_changed(self):
        for kind, named in contribute.STARTERS.items():
            with self.subTest(kind=kind):
                target = contribute.new(kind, f"my {kind}", self.folder)
                self.assertEqual(target.name, f"ryoku-{named}-my-{kind}")
                checked = self.check(target)
                self.assertEqual(checked.broken, [])
                self.assertEqual(checked.kind, named)
                leftovers = [path.name for path in target.rglob("*") if path.suffix in {".toml", ".qml", ".json", ".md"} and "xample" in path.read_text()]
                self.assertEqual(leftovers, [])
                # and none of them may be submitted as they are
                self.assertTrue(any("starter" in line for line in checked.todo), checked.todo)

    def test_a_finished_addition_has_nothing_left_to_do(self):
        self.assertEqual(self.check(self.finished()).todo, [])

    def test_every_starter_carries_a_notice_in_its_makers_name(self):
        def run(*command, **_):
            return {"gh": "someone\n", "git": "Some One\n" if "config" in command else ""}.get(command[0], "")

        with mock.patch.object(contribute, "run", side_effect=run), mock.patch.object(contribute.shutil, "which", return_value="/usr/bin/gh"):
            for kind, named in contribute.STARTERS.items():
                with self.subTest(kind=kind):
                    target = contribute.new(kind, f"rain {kind}", self.folder)
                    text = (target / "NOTICE").read_text()
                    self.assertIn(f"Based on Rain {kind.capitalize()} by Some One, made for Ryoku (https://github.com/someone/ryoku-{named}-rain-{kind})", text)
                    self.assertEqual(standards.notice_problems(target, "GPL-3.0-or-later"), [])

    def test_the_credit_line_at_the_top_costs_no_words(self):
        readme = self.finished() / "README.md"
        words = " ".join(["word"] * (standards.README_WORDS - len(README.split())))
        readme.write_text("Based on Rain Clock by Someone, made for Ryoku (https://github.com/someone/ryoku-widget-rain-clock)\n\n" + README + words)
        self.assertEqual(standards.readme_problems(readme.parent), [])
        readme.write_text(readme.read_text() + " and four words more")
        self.assertTrue(standards.readme_problems(readme.parent))

    def test_a_notice_with_gaps_or_without_the_gpl_is_named(self):
        with mock.patch.object(contribute.shutil, "which", return_value=None):  # signed out of GitHub
            target = contribute.new("widget", "Bare Clock", self.folder)
        self.assertEqual(standards.notice_problems(target, "GPL-3.0-only"), ["NOTICE: put in your name and your repo"])
        target = self.finished("dock")
        item = target / "item.toml"
        item.write_text(item.read_text().replace('"GPL-3.0-or-later"', '"MIT"'))
        self.assertEqual([line for line in self.check(target).todo if "NOTICE" in line],
                         ["NOTICE: its terms only work with the GPL, and item.toml says MIT; delete NOTICE or go back to the GPL"])
        (target / "NOTICE").unlink()
        self.assertEqual(self.check(target).todo, [])

    def test_undeclared_access_is_named_with_its_line(self):
        target = self.finished()
        widget = next(target.rglob("Widget.qml"))
        widget.write_text(widget.read_text().replace("    SystemClock {", "    property var request: new XMLHttpRequest()\n    SystemClock {", 1))
        line = next(line for line in self.check(target).todo if "[access]" in line)
        self.assertRegex(line, r"Widget\.qml:\d+: touches network; .*network = ")
        item = target / "item.toml"
        item.write_text(item.read_text().replace("# [access]\n# network", "[access]\nnetwork"))
        checked = self.check(target)
        self.assertEqual(checked.todo, [])
        self.assertIn("What it touches\nNetwork: Gets the forecast", checked.row["description"])

    def test_the_wrong_repo_name_is_caught(self):
        target = self.finished("dock")
        item = target / "item.toml"
        item.write_text(item.read_text().replace("ryoku-other-", "ryoku-widget-"))
        self.assertTrue(any("ryoku-other-city-clock" in line for line in self.check(target).todo))

    def test_ignored_and_dot_files_stay_out_of_the_store(self):
        target = self.finished()
        (target / ".gitignore").write_text("secret.txt\n")
        (target / "secret.txt").write_text("x")
        (target / "notes.md").write_text("x")
        names = {path.name for path in self.check(target).item.iterdir()}
        self.assertIn("notes.md", names)
        self.assertFalse({"secret.txt", ".gitignore", ".git"} & names)

    def test_the_generated_pull_request_passes_the_form(self):
        target = self.finished()
        checked, head, fork = self.check(target), "a" * 40, "someone/ryostore"
        record = {"ryoku": "v2.0.0", "machine": "niri", "minutes": 30}
        body = contribute.pull_request_body(checked, "b" * 40, record, f"https://raw.githubusercontent.com/{fork}/{head}/subshells/{checked.id}")
        checked.metadata["official"] = True
        official = contribute.pull_request_body(checked, "b" * 40, record, "https://example.org")
        self.assertIn("## Classification\nofficial\n", official)
        pictures = {ref: repository_image(ref, fork, head) for ref in screenshot_references(body)}
        result = evaluate(body, head, "someone", [f"subshells/{checked.id}/item.toml"], screenshot_ids=pictures,
                          title="[ryoku-widget] City Clock 0.1.0", repos={f"subshells/{checked.id}": checked.metadata["repo"]})
        self.assertEqual(result.problems, ())

    def test_submit_refuses_work_that_was_not_used_here(self):
        with mock.patch.dict(os.environ, {"XDG_STATE_HOME": str(self.folder / "state")}):
            checked = self.check(self.finished())
            with self.assertRaisesRegex(contribute.Stop, "has not been used"):
                contribute.submit(checked)
            contribute.write_json(contribute.record_path(checked.id), {"passed": True, "print": "another version"})
            with self.assertRaisesRegex(contribute.Stop, "has not been used"):
                contribute.submit(checked)

    def test_without_a_qml_compiler_it_does_not_claim_the_files_parse(self):
        # NixOS keeps qmlcachegen in the store, so none of the usual paths exist there.
        with mock.patch.object(contribute, "local_compiler", return_value=None):
            checked = self.check(self.finished())
            with contextlib.redirect_stdout(io.StringIO()) as out:
                checked.report()
        self.assertEqual(checked.broken, [])
        self.assertNotIn("every file parses", out.getvalue())
        self.assertIn("QML not parsed here", out.getvalue())
        self.assertEqual(checked.todo, [])

    def test_a_named_compiler_wins_and_nix_profiles_are_searched(self):
        import check_qml
        compiler = self.folder / "qmlcachegen"
        compiler.write_text("#!/bin/sh\n")
        with mock.patch.dict(os.environ, {"RYOSTORE_QMLCACHEGEN": str(compiler)}):
            self.assertEqual(check_qml.local_compiler(), compiler)
            self.assertEqual(check_qml.compiler(), compiler)
        nix = self.folder / "home/.nix-profile/libexec/qmlcachegen"
        nix.parent.mkdir(parents=True)
        nix.write_text("#!/bin/sh\n")
        with mock.patch.dict(os.environ, {"RYOSTORE_QMLCACHEGEN": "", "HOME": str(self.folder / "home")}), \
                mock.patch.object(check_qml, "DISTRO_COMPILERS", ("/nonexistent/qmlcachegen", "~/.nix-profile/libexec/qmlcachegen")):
            self.assertEqual(check_qml.local_compiler(), nix)

    def test_an_item_already_in_the_store_gets_its_reviewed_exceptions(self):
        # MacShell's clock timers are allowlisted for CI, so test --check must not call them broken.
        checked = self.check(ROOT / "subshells/gokko")
        self.assertFalse([line for line in checked.broken if "Timer" in line], checked.broken)

    def test_an_item_already_in_the_store_is_held_to_what_ci_asks(self):
        # CI skips the submission standards for an item that came before own repos, so test --check passes it too.
        checked = self.check(ROOT / "subshells/gokko")
        self.assertEqual(checked.broken, [])
        self.assertEqual(checked.todo, [])
        with contextlib.redirect_stdout(io.StringIO()) as out:
            checked.report()
        self.assertIn("pull request to the Store", out.getvalue())
        # and submit says how such an item is updated instead of failing on the missing repo
        with mock.patch.dict(os.environ, {"XDG_STATE_HOME": str(self.folder / "state")}):
            contribute.write_json(contribute.record_path(checked.id), {"passed": True, "print": checked.print})
            with mock.patch.object(contribute, "github_login", return_value="someone"), \
                    self.assertRaisesRegex(contribute.Stop, "pull request to the Store"):
                contribute.submit(checked)

    def test_an_items_own_tests_find_the_store_tools(self):
        # Caelestia's tests import ryostore_tools from the tools folder beside subshells/, as in CI.
        self.assertEqual(self.check(ROOT / "subshells/caelestia").broken, [])

    def test_messages_instead_of_tracebacks(self):
        with contextlib.redirect_stderr(io.StringIO()) as errors:
            self.assertEqual(contribute.main(["test", str(self.folder)]), 1)
            self.assertEqual(contribute.main(["new", "rice", "x", "--in", str(self.folder)]), 1)
        self.assertIn("ryostore new widget", errors.getvalue())
        self.assertIn("ryoku-other-", errors.getvalue())


if __name__ == "__main__":
    unittest.main()
