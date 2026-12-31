"""No shipped item may end Ryoku's shell by name. ii's full game mode did: `killall qs quickshell` on a button."""
import pathlib
import re
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
NOT_ITEMS = {".github", "docs", "measurements", "security", "tests", "tools"}
GAP = r"""["']?(?:[\s,]+["']?-[\w-]+["']?)*[\s,]+["']?"""
KILLS = re.compile(rf"""\b(?:killall|pkill){GAP}(?:qs|quickshell)\b
    |\bqs(?:\s+-c\s+\S+)?["']?[\s,]+["']?kill\b(?!["']?[\s,]+["']?(?:-p|--pid|--path)\b)""", re.X)
# The exact command line of one window the item opened itself.
ONE_WINDOW = re.compile(r"pkill -x -f 'qs -c \w+'")


def kills(line):
    if line.lstrip().startswith(("#", "//", "*", "/*")):
        return False
    return bool(KILLS.search(ONE_WINDOW.sub("", line)))


class NoShellKill(unittest.TestCase):
    def test_the_pattern(self):
        for bad in ("killall qs quickshell", "pkill -x quickshell", 'exec(["pkill", "-f", "qs"])',
                    "qs kill -c ii", "qs -c ii kill", "qs kill"):
            self.assertTrue(kills(bad), bad)
        for fine in ('qs kill -p "$dir/x.qml"', 'qs kill --pid "$1"', "pkill -x -f 'qs -c keys' || qs -c keys",
                     "// after `qs kill`", "pkill -x easyeffects"):
            self.assertFalse(kills(fine), fine)

    def test_no_item_ends_the_shell(self):
        files = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True).stdout
        found = []
        for name in files.decode().split("\0"):
            path = ROOT / name
            parts = pathlib.PurePosixPath(name).parts
            if len(parts) < 2 or parts[0] in NOT_ITEMS or "tests" in parts or not path.is_file():
                continue
            # Scripts and code; extensionless files count when they start like a script.
            if path.suffix not in (".sh", ".bash", ".fish", ".py", ".qml", ".js", ".lua", ".conf"):
                if path.suffix or path.read_bytes()[:2] != b"#!":
                    continue
            for number, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
                if kills(line):
                    found.append(f"{name}:{number}: {line.strip()[:120]}")
        self.assertEqual(found, [])


if __name__ == "__main__":
    unittest.main()
