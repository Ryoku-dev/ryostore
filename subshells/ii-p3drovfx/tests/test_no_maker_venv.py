"""Ryoku has no Python environment of the maker's: a feature runs on the system's Python or says what it needs."""

import pathlib
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parents[1] / "data/scripts"


class NoVenv(unittest.TestCase):
    def test_depth_says_which_packages_are_missing(self):
        with tempfile.TemporaryDirectory() as tmp:
            # a python3 that finds none of the packages
            fake = Path(tmp) / "python3"
            fake.write_text('#!/bin/sh\necho "python-numpy python-opencv"\n')
            fake.chmod(0o755)
            env = {"PATH": f"{tmp}:/usr/bin:/bin", "HOME": tmp}
            out = subprocess.run(["bash", str(SCRIPTS / "depth/depth.sh"), "--root", tmp, "status"],
                                 env=env, check=True, capture_output=True, text=True).stdout
            self.assertEqual(json.loads(out), {"event": "missing", "packages": "python-numpy python-opencv"})

    def test_generator_does_not_start_in_the_maker_venv(self):
        self.assertNotIn("ILLOGICAL", (SCRIPTS / "colors/generate_colors_material.py").read_text().splitlines()[0])

    def test_previews_need_only_matugen(self):
        # -I and the poisoned modules: neither Material library nor Pillow, only a matugen
        roles = ("primary", "primary_container", "secondary", "tertiary")
        answer = {r: {"dark": {"color": "#111111"}, "light": {"color": "#eeeeee"}} for r in roles}
        with tempfile.TemporaryDirectory() as tmp:
            fake = Path(tmp) / "matugen"
            fake.write_text("#!/bin/sh\n[ \"$1\" = --version ] && echo 'matugen 999.0' && exit\n"
                            f"cat <<'J'\n{json.dumps({'colors': answer})}\nJ\n")
            fake.chmod(0o755)
            env = {"PATH": f"{tmp}:/usr/bin:/bin", "HOME": tmp}
            run = ("import runpy, sys; sys.modules['materialyoucolor'] = sys.modules['PIL'] = None; "
                   "sys.argv = sys.argv[1:]; runpy.run_path(sys.argv[0], run_name='__main__')")

            def colours(script, *args):
                out = subprocess.run([sys.executable, "-I", "-c", run, str(SCRIPTS / "colors" / script), *args],
                                     env=env, check=True, capture_output=True, text=True).stdout
                return json.loads(out)

            self.assertEqual(colours("generate_colors_material.py", "--path", "w.png", "--preview"),
                             dict.fromkeys(roles, "#111111"))
            target = Path(tmp) / "previews.json"
            subprocess.run([sys.executable, "-I", "-c", run, str(SCRIPTS / "colors/generate_colors_material.py"),
                            "--path", "w.png", "--mode", "light", "--all-previews", str(target)], env=env, check=True)
            self.assertEqual(json.loads(target.read_text())["scheme-intense"], dict.fromkeys(roles, "#eeeeee"))
            schemes = colours("color_overrides.py", "schemes", "--color", "#4285f4")
            self.assertEqual(schemes["scheme-content"]["dark"]["primary"], "#111111")

    def test_colour_preview_commands_quote_their_paths(self):
        button = (SCRIPTS.parents[1] / "qml/modules/common/widgets/ColorPreviewButton.qml").read_text()
        commands = [line for line in button.splitlines() if "jq -r '" in line or "--preview`" in line]
        self.assertEqual(len(commands), 3)
        for line in commands:
            names = re.findall(r"\$\{([^}]*)\}", line)
            self.assertTrue(names and all(n.startswith("PreviewLogic.shellQuote(") for n in names), line)

    def test_download_and_save_commands_quote_what_they_are_given(self):
        qml = SCRIPTS.parents[1] / "qml"
        for name, marker in (("modules/common/utils/ImageDownloaderProcess.qml", "curl -sSL"),
                             ("modules/ii/sidebarPolicies/anime/BooruImage.qml", "curl -sSL"),
                             ("modules/ii/sidebarPolicies/wallpaperBrowser/WallpaperImage.qml", "&& curl "),
                             ("services/ai/blocks/AiMessageCodeBlock.qml", "`echo ")):
            line = next(line for line in (qml / name).read_text().splitlines() if marker in line)
            raw = re.findall(r"\$\{(?!q\(|processFilePath\(\)|StringUtils\.shellSingleQuoteEscape\(|String\(segmentLang)([^}]*)\}", line)
            self.assertEqual(raw, [], name)

    def test_leaving_reloads_hyprland(self):
        item = pathlib.Path(__file__).resolve().parents[1]
        self.assertIn('deactivate = "bin/deactivate"', (item / "item.toml").read_text())
        self.assertIn("hyprctl reload", (item / "bin/deactivate").read_text())

    def test_phone_commands_quote_their_paths(self):
        services = SCRIPTS.parents[1] / "qml/services"
        for name in ("KdeConnectService.qml", "PhoneCameraService.qml", "PhoneMicService.qml"):
            code = (services / name).read_text()
            self.assertNotRegex(code, r'org\.kde\.kdeconnect " \+ (leafPath|path)\b', name)
            self.assertNotRegex(code, r'\n\s*"/modules/kdeconnect/devices/" \+ devId \+\s', name)
            # nor is a device id glued into a shell string
            self.assertNotRegex(code, r'\$QDBUS org\.kde\.kdeconnect /modules|\n\s*\+ devId \+ "/sftp', name)


if __name__ == "__main__":
    unittest.main()
