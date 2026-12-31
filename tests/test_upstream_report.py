"""What the bot settles by itself, what it says an update needs, and what its pull request puts first."""
from __future__ import annotations

from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from ryostore_tools.upstream import hunks
from ryostore_tools.upstream.needs import new_needs, shell_programs, uses
from ryostore_tools.upstream.report import BODY_LIMIT, STORE_CHECK, gain, markdown, description


def merged(base: str, ours: str, theirs: str):
    content, places, settled = hunks.merge(base.encode(), ours.encode(), theirs.encode())
    return content.decode(), places, [row["how"] for row in settled]


class HunkTests(unittest.TestCase):
    def test_edits_to_different_words_of_a_line_both_stay(self):
        text, places, how = merged("color: Qt.alpha(T.surface, T.opacity)\n", "color: bare ? \"transparent\" : Qt.alpha(T.surface, T.opacity)\n",
                                   "color: Qt.alpha(T.surface, T.opacity * root.fade)\n")
        self.assertEqual((text, places), ("color: bare ? \"transparent\" : Qt.alpha(T.surface, T.opacity * root.fade)\n", []))
        self.assertEqual(how, ["both sides changed different words"])

    def test_edits_to_the_same_word_stay_open(self):
        text, places, _ = merged("a\ngrabFocus: Wm.isNiri\nb\n", "a\ngrabFocus: Wm.overview\nb\n", "a\ngrabFocus: false\nb\n")
        self.assertEqual(text, "a\ngrabFocus: Wm.overview\nb\n")
        self.assertEqual(places, [{"line": 2, "was": "grabFocus: Wm.isNiri\n", "upstream": "grabFocus: false\n"}])

    def test_import_changes_of_both_sides_are_kept(self):
        text, places, _ = merged("import QtQuick\nimport qs.old\n\nItem {}\n", "import QtQuick\nimport qs.old\nimport Ryoku\n\nItem {}\n", "import QtQuick\nimport qs.new\n\nItem {}\n")
        self.assertEqual((text, places), ("import QtQuick\nimport Ryoku\nimport qs.new\n\nItem {}\n", []))

    def test_two_versions_of_one_import_stay_open(self):
        _, places, _ = merged("import A 1.0\nItem {}\n", "import A 1.1\nItem {}\n", "import A 2.0\nItem {}\n")
        self.assertEqual(len(places), 1)

    def test_lines_ryoku_removed_do_not_come_back(self):
        base = "menu: [\n  { id: \"suspend\", icon: \"a\", label: \"Suspend\" },\n  { id: \"hibernate\", icon: \"b\", label: \"Hibernate\" },\n  { id: \"lock\", icon: \"c\", label: \"Lock\" }\n]\n"
        ours = base.replace("  { id: \"hibernate\", icon: \"b\", label: \"Hibernate\" },\n", "")
        theirs = base.replace("icon: \"a\"", "icon: icons.a").replace("icon: \"b\"", "icon: icons.b").replace("icon: \"c\"", "icon: icons.c")
        self.assertNotIn("hibernate", merged(base, ours, theirs)[0])
        text, places, how = merged("one\nold: thing.one(1, 2, 3)\ntwo\n", "one\ntwo\n", "one\nold: thing.one(1, 2, 4)\ntwo\n")
        self.assertEqual((text, places), ("one\ntwo\n", []))
        self.assertIn("stay out", how[0])

    def test_half_of_a_rebuilt_block_does_not_fit(self):
        base = "Item {\n  A { x: 1 }\n  y: 1\n  z: 1\n  B {}\n}\n"
        ours = base.replace("x: 1", "x: Wm.gap")
        theirs = "Item {\n  Box {\n    A { x: 2 }\n  y: 1\n  z: 1\n  B {}\n  }\n}\n"
        text, places, _ = merged(base, ours, theirs)
        self.assertEqual(len(places), 1)
        self.assertFalse(hunks.fits("qml/A.qml", ours.encode(), text.encode()))
        self.assertTrue(hunks.fits("qml/A.qml", ours.encode(), theirs.encode()))
        self.assertTrue(hunks.fits("notes.md", b"a", b"{"))
        self.assertFalse(hunks.fits("data/a.json", b"[1]", b"[1"))

    def test_no_merge_marker_ever_reaches_a_file(self):
        for newline in ("\n", "\r\n"):
            with self.subTest(newline=newline):
                text, places, _ = merged(*(f"a{newline}{word}{newline}b{newline}" for word in ("base", "ours", "theirs")))
                self.assertEqual((text, len(places)), (f"a{newline}ours{newline}b{newline}", 1))


class NeedsTests(unittest.TestCase):
    def needs(self, incoming, shipped=None):
        with tempfile.TemporaryDirectory() as folder:
            item = Path(folder)
            for path, text in (shipped or {"qml/Main.qml": "import QtQuick\nItem {}\n"}).items():
                (item / path).parent.mkdir(parents=True, exist_ok=True)
                (item / path).write_text(text)
            return {(row["kind"], row["name"]) for row in new_needs(item, {path: [text] for path, text in incoming.items()}, ["shell"])}

    def test_a_module_a_fresh_ryoku_lacks_is_reported(self):
        weather = "import QtQuick\nimport QtPositioning\nimport shell.services\nItem {}\n"
        self.assertEqual(self.needs({"qml/Weather.qml": weather}), {("QML module", "QtPositioning")})
        self.assertEqual(self.needs({"qml/Weather.qml": weather}, {"qml/Old.qml": weather}), set())

    def test_programs_python_packages_and_services(self):
        self.assertEqual(self.needs({
            "qml/A.qml": 'import QtQuick\nItem {\n  // which way it goes\n  Process { command: ["sshfs", "x"] }\n  Process { command: ["bash", "-c", "rg foo | gcalcli list"] }\n  Process { command: ["systemctl", "start", "ufw"] }\n}\n',
            "data/run.sh": "#!/bin/bash\n# pandoc is only talked about\nhelper() { printf 'inkscape here'; }\nhelper\ncase $1 in\n  small|large) hostapd ;;\nesac\n",
            "data/tool.py": "import json\nimport oauthlib.oauth2\n"}),
            {("program", "sshfs"), ("program", "gcalcli"), ("program", "hostapd"), ("service", "ufw"), ("Python package", "oauthlib")} | self.known_missing("rg"))

    @staticmethod
    def known_missing(name):
        from ryostore_tools.platform import SHIPPED_PROGRAMS
        return set() if name in SHIPPED_PROGRAMS else {("program", name)}

    def rows(self, text: str) -> dict[str, bool]:
        from ryostore_tools.upstream.needs import new_needs
        with tempfile.TemporaryDirectory() as folder:
            return {row["name"]: bool(row.get("run")) for row in new_needs(Path(folder), {"qml/A.qml": [text]}, []) if row["kind"] == "program"}

    def test_only_a_program_the_code_starts_is_certain(self):
        # iris, 31 December: the description named `uuid`, an argument to nmcli, and `attention`, a UI message.
        self.assertEqual(self.rows('import QtQuick\nItem {\n  function off() { proc.exec(["nmcli", "down", ...(id ? ["uuid", id] : [])]) }\n}\n').keys() - {"nmcli"}, set())
        self.assertEqual(self.rows('import QtQuick\nItem {\n  Process { command: ["sshfs", "x"] }\n  property string key: "attention"\n  property string said: "Connection needs attention"\n}\n'),
                         {"sshfs": True, "attention": False})

    def test_a_program_kept_as_a_word_is_reported(self):
        self.assertEqual(self.needs({"qml/Agenda.qml": 'import QtQuick\nItem { property string tool: "gcalcli" }\n', "qml/Hint.js": 'const hint = "Signed out: run gcalcli init"\n'}),
                         {("program", "gcalcli")})

    def test_a_program_a_command_reaches_through_a_property_is_reported(self):
        paths = 'QtObject {\n  readonly property string engine: Quickshell.env("ENGINE") || `${root.data}/shell/shell-engine`\n  property string script: `${root.data}/run.sh`\n}\n'
        user = 'Item {\n  // run beside the "beside" one\n  Process { command: [Paths.engine, "go"] }\n  Process { command: [Paths.script] }\n  property string x: "beside"\n}\n'
        self.assertEqual(self.needs({"qml/Paths.qml": paths, "qml/A.qml": user}), {("program", "shell-engine")})
        self.assertEqual(self.needs({"qml/A.qml": user}, {"qml/Paths.qml": paths, "qml/B.qml": user}), set())

    def test_shell_words_that_are_not_programs(self):
        script = 'name="$(tool --x)" other=1\nlist=(one two)\nif [[ $x =~ (big|small) ]]; then :; fi\npython3 - <<\'PY\'\nfoo = 1\nPY\n'
        self.assertEqual(shell_programs(script), {"tool", "python3"})
        self.assertEqual(uses("data/x.py", "#!/usr/bin/env -S sh -c python\nusing = 1\n"), set())


def report(**values):
    empty = {name: [] for name in ("upstreams", "blockers", "conflicts", "todo", "warnings", "adopted", "new", "changes", "upstreamCommits", "localCommits", "keybindingChanges", "needs", "settled")}
    return empty | values


class BodyTests(unittest.TestCase):
    def test_what_ryoku_lacks_comes_first_then_decisions_then_places(self):
        body = markdown("clock", report(
            needs=[{"kind": "program", "name": "gcalcli", "files": ["qml/A.qml"]}, {"kind": "QML module", "name": "QtPositioning", "files": ["qml/B.qml"]}],
            conflicts=[{"path": "a", "target": "qml/A.qml", "kind": "merge", "reason": "1 place(s)", "places": [{"line": 7, "was": "old\n", "upstream": "new ``` text\n"}]},
                       {"path": "LICENSE", "target": None, "kind": "licence", "reason": "changed"},
                       {"path": "data/keybindings.json", "target": "data/keybindings.json", "kind": "shortcut", "reason": "1 new", "items": ["IPC target clock in qml/A.qml"]}],
            upstreamCommits=[{"sha": "d" * 40, "url": "https://example.org", "author": "Someone", "subject": subject} for subject in ("feat: add alarms", "chore: bump", "fix(ui): stop flicker")]))
        order = ["2 things Ryoku does not ship, 2 decisions, 1 place to merge by hand in 1 file", "`QtPositioning`", "`gcalcli`", "add alarms", "licence", "IPC target clock", "`qml/A.qml`: line 7", "````diff", "Contributor credit"]
        places = [body.index(text) for text in order]
        self.assertEqual(places, sorted(places))
        self.assertNotIn("- chore: bump\n", body[:places[4]])

    def test_one_finding_in_many_files_is_one_short_line(self):
        reason = f"{STORE_CHECK}'a.sh' may load each of qml/a.sh, qml/b.sh, qml/c.sh and 4 more, which part 'bar', 'bar', 'dock/x', 'lock/y' does not hold; declare it with the row's include"
        body = markdown("clock", report(conflicts=[{"path": path, "target": path, "kind": "store", "reason": reason} for path in ("qml/A.qml", "qml/B.qml")]))
        self.assertIn("- [ ] `qml/A.qml`, `qml/B.qml`: 'a.sh' may load each of qml/a.sh, qml/b.sh and 5 more, which part 'bar', 'dock/x' and 1 more does not hold\n", body.replace("&#x27;", "'"))

    def test_an_update_without_new_needs_says_so(self):
        self.assertIn("Nothing new", markdown("clock", report()))

    def test_a_long_update_stays_whole_and_under_githubs_limit(self):
        commits = [{"sha": f"{n:040d}", "url": "https://github.com/example/shell/commit/" + f"{n:040d}", "author": "Someone", "subject": "feat: " + "x" * 200} for n in range(500)]
        conflicts = [{"path": f"src/{n}.qml", "target": f"qml/{n}.qml", "kind": "merge", "reason": "r", "places": [{"line": n, "was": "a\n" * 30, "upstream": "b\n" * 30}]} for n in range(400)]
        body = markdown("clock", report(conflicts=conflicts, upstreamCommits=commits, warnings=["w" * 400] * 100))
        self.assertLessEqual(len(body), BODY_LIMIT)
        self.assertEqual(body.count("<details>"), body.count("</details>"))
        self.assertIn("### Before accepting", body)


class SummaryTests(unittest.TestCase):
    def test_the_description_is_short_plain_and_says_what_is_left(self):
        report = {"upstreams": [{"repo": "snowarch/iNiR"}], "conflicts": [{"kind": "merge", "target": "a"}, {"kind": "carry", "target": "b"}],
                  "needs": [{"kind": "program", "name": n, "run": True} for n in ("hyprmon", "gcalcli", "zbar")] + [{"kind": "program", "name": "attention"}],
                  "gain": "sign in to wpa-enterprise wi-fi", "todo": [], "blockers": []}
        said = description(report, "https://example.invalid/UPDATE.md")
        self.assertIn("merge 1 file by hand and make 1 decision before this can be merged.", said)
        self.assertIn('You get, in their words: "sign in to wpa-enterprise wi-fi".', said)
        self.assertIn("like gcalcli and hyprmon.", said)
        self.assertNotIn("attention", said)
        prose = said.split("https://")[0]
        self.assertLessEqual(len(said.split()), 90)
        self.assertNotRegex(prose, r"[;!`#*]|\u2014")
        self.assertFalse(said.endswith("."))
        clean = description(dict(report, conflicts=[], needs=[]), "https://example.invalid/UPDATE.md")
        self.assertIn("nothing is left to merge by hand", clean)
        held = {"kind": "missing", "files": [{"target": "qml/A.qml", "unmerged": True}]}
        self.assertIn("merge 1 file by hand", description(dict(report, conflicts=[held]), "https://example.invalid/UPDATE.md"))

    def test_a_title_is_quoted_only_when_all_it_changed_came_over(self):
        commits = [{"sha": name, "subject": subject} for name, subject in (
            ("a", "feat(network): sign in to wpa-enterprise wi-fi (#12)"), ("b", "feat(themes): add a theme with a layout"), ("c", "fix(x): a fix"), ("d", "feat: cast to a TV \u2014 and more"))]
        touched = {"a": ["qml/Wifi.qml", "docs/wifi.md", "tests/wifi.sh"], "b": ["themes/preview.png", "themes/theme.toml"], "c": ["qml/Wifi.qml"], "d": ["qml/Wifi.qml"]}
        changes = [{"old": "qml/Wifi.qml", "new": "qml/Wifi.qml", "disposition": "merged; local changes preserved"},
                   {"old": "themes/preview.png", "new": "themes/preview.png", "disposition": "adopted"},
                   {"old": "themes/theme.toml", "new": "themes/theme.toml", "disposition": "outside port"}]
        self.assertEqual(gain(commits, touched, changes), "sign in to wpa-enterprise wi-fi")
        self.assertEqual(gain(commits, touched, []), "")


if __name__ == "__main__":
    unittest.main()
