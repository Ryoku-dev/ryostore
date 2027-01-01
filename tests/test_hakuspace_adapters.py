"""HakuSpace's adapters are what the next upstream merge copies over qml/.

An edit made only in the copy, such as the HakuThemes line in the service
qmldir, is lost at that merge.
"""
from pathlib import Path
import os
import json
import re
import shutil
import subprocess
import tempfile
import unittest

ITEM = Path(__file__).resolve().parents[1] / "subshells" / "hakuspace"


class HakuSpaceAdapters(unittest.TestCase):
    def test_singletons_are_listed(self):
        for qmldir in ITEM.glob("qml/**/qmldir"):
            listed = {line.split()[-1] for line in qmldir.read_text().splitlines() if line.startswith("singleton ")}
            for path in qmldir.parent.glob("*.qml"):
                if path.read_text().startswith("pragma Singleton"):
                    self.assertIn(path.name, listed, qmldir)

    def test_shipped_qmldir_is_the_adapter(self):
        adapter = ITEM / "adapters/qml/hakuspace/services/qmldir"
        self.assertEqual(adapter.read_text(), (ITEM / "qml/hakuspace/services/qmldir").read_text())

    def test_the_dock_lists_drives_and_not_root_its_subvolumes_or_images(self):
        adapter = (ITEM / "qml/hakuspace/services/SysStats.qml").read_text()
        parser = re.search(r"    function parseDrives\(.*?\n    }\n", adapter, re.S)[0]
        df = ("Filesystem      Size  Used Use% Mounted on\n"
              "/dev/sda2       100G   40G  40% /\n"
              "/dev/sda2       100G   40G  40% /.snapshots\n"
              "/dev/sda1       300M  364K   1% /efi\n"
              "tmpfs            16G     0   0% /tmp\n"
              "/dev/loop0      120M  120M 100% /var/lib/snapd/snap/x\n"
              "/dev/sdb1        58G   12G  21% /run/media/me/My Stick\n"
              "/dev/loop1       700M  700M 100% /run/media/me/an-image\n")
        out = subprocess.run(["node", "-p", parser + f"JSON.stringify(parseDrives({df!r}).map(m => [m.target, m.percent]))"],
                             capture_output=True, text=True, check=True).stdout
        self.assertEqual('[["/run/media/me/My Stick",21],["/run/media/me/an-image",100]]\n', out)

    def test_a_settings_file_is_made_so_the_shell_has_one_to_watch(self):
        # With no file at shell start, what the settings window wrote later showed only after a restart.
        store = (ITEM / "qml/hakuspace/services/ShellSettingsStore.qml").read_text()
        block = re.search(r'command: \["sh", "-c",\n(.*?)\n\s*"hakuspace-settings-move"', store, re.S)[1]
        script = "".join(json.loads(part) for part in re.findall(r'"(?:[^"\\]|\\.)*"', block))
        with tempfile.TemporaryDirectory() as tmp:
            old, new = Path(tmp, "old.json"), Path(tmp, "item/settings.json")
            run = lambda: subprocess.run(["sh", "-c", script, "x", str(old), str(new.parent)], check=True)
            run()
            self.assertEqual("{}\n", new.read_text())
            old.write_text('{"a": 1}')
            run()
            self.assertEqual("{}\n", new.read_text())
            new.unlink()
            run()
            self.assertEqual('{"a": 1}', new.read_text())
            self.assertEqual(["settings.json"], [f.name for f in new.parent.iterdir()])

    def test_every_wallpaper_change_choice_picks_a_way_that_is_drawn(self):
        qml = (ITEM / "qml/components/bar/hakuspace/WallpaperTransitions.qml").read_text()
        pick = re.search(r"    function pick\(.*?\n    }\n", qml, re.S)[0].replace("(chosen: string): string", "(chosen)")
        pages = json.loads((ITEM / "data/settings/hakuspace-settings.json").read_text())["pages"]
        row = next(r for p in pages for r in p["rows"] if r["id"] == "wallpaperTransition")
        choices = [o["value"] for o in row["options"] if o["value"] != "ryoku"]
        script = pick + f"JSON.stringify({choices!r}.map(c => [...new Set(Array.from({{length: 400}}, () => pick(c)))].sort()))"
        out = subprocess.run(["node", "-p", script], capture_output=True, text=True, check=True).stdout
        drawn = dict(zip(choices, json.loads(out)))
        self.assertEqual({"fade": ["fade"], "wipe": ["bottom", "left", "right", "top"], "grow": ["any", "center", "outer"],
                          "random": ["any", "bottom", "center", "fade", "left", "outer", "right", "top"]}, drawn)

    def test_the_agent_is_only_ever_the_pinned_commit(self):
        # "Update" failed on an unset variable, and would have installed the newest unread commit.
        script = ITEM / "qml/hakuspace/services/agent-repo.sh"
        pin = re.search(r"^pin=([0-9a-f]{40})$", script.read_text(), re.M)[1]
        with tempfile.TemporaryDirectory() as tmp:
            services = Path(tmp, "qml/hakuspace/services")
            services.mkdir(parents=True)
            shutil.copy(script, services)
            Path(tmp, "qml/community_parts.py").write_text(
                "import json, os, sys\n"
                "open(os.environ['CALLS'], 'a').write(' '.join(sys.argv[2:]) + '\\n')\n"
                "print(json.dumps({'parts': [{'commit': os.environ['HAS']}]}))\n")
            Path(tmp, "systemd-run").write_text("#!/bin/sh\n")
            Path(tmp, "systemd-run").chmod(0o755)
            env = dict(os.environ, PATH=f"{tmp}:{os.environ['PATH']}", XDG_DATA_HOME=f"{tmp}/data", CALLS=f"{tmp}/calls")
            for action, has, installs in (("update", "0" * 40, 1), ("update", pin, 0), ("reclone", pin, 1)):
                Path(tmp, "calls").write_text("")
                subprocess.run(["bash", services / "agent-repo.sh", action], env=dict(env, HAS=has), check=True, capture_output=True)
                calls = Path(tmp, "calls").read_text().splitlines()
                self.assertNotIn("resolve", " ".join(calls))
                self.assertEqual([c.split()[-1] for c in calls if c.startswith("install")], [pin] * installs, (action, has))

    def test_switching_away_stops_the_agent_with_its_own_command(self):
        with tempfile.TemporaryDirectory() as tmp:
            part = Path(tmp, "ryoku/community-parts/hakuspace/parts/tensey-agent")
            runtime = part / "src/tensey_agent"
            runtime.mkdir(parents=True)
            (runtime / "__main__.py").write_text(
                "import json, os, sys\n"
                "from pathlib import Path\n"
                "serving = Path(os.environ['XDG_STATE_HOME'], 'serving')\n"
                "if sys.argv[-1] == 'stop': serving.unlink(missing_ok=True)\n"
                "print(json.dumps({'state': 'ready' if serving.exists() else 'stopped'}))\n")
            state = part.parent.parent / "data/state"
            state.mkdir(parents=True)
            (state / "serving").write_text("")
            def run(*args):
                return subprocess.run([ITEM / "bin/stop-agent", *args], env=dict(os.environ, XDG_DATA_HOME=tmp)).returncode
            self.assertEqual(1, run("--check"))
            self.assertEqual(0, run())
            self.assertEqual(0, run("--check"))


if __name__ == "__main__":
    unittest.main()
