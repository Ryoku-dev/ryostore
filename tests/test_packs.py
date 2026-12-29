"""The archives of the listed versions: complete, the same every time, only from good files."""

from __future__ import annotations

import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
import tarfile
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

import packs as command
from ryostore_tools import packs
from ryostore_tools.security import SecurityError, payload_files
from ryostore_tools.tracks import Git


def git(root: Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(root), *args], check=True, capture_output=True, text=True).stdout.strip()


class PacksTest(unittest.TestCase):
    def setUp(self) -> None:
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name) / "store"
        self.root.mkdir()
        self.out = Path(folder.name) / "out"
        git(self.root, "init", "-q", "-b", "unstable-dev")
        git(self.root, "config", "user.email", "test@example.invalid")
        git(self.root, "config", "user.name", "Test")
        self.rows: dict[str, dict] = {}

    def item(self, item_id: str, version: str, count: int, wrong: str = "") -> str:
        folder = self.root / "subshells" / item_id
        folder.mkdir(parents=True, exist_ok=True)
        files = []
        for number in range(count):
            data = f"{item_id} {version} {number}\n".encode()
            (folder / f"f{number}.qml").write_bytes(data if wrong != f"f{number}.qml" else b"other\n")
            files.append({"source": f"f{number}.qml", "destination": f"f{number}.qml", "sha256": hashlib.sha256(data).hexdigest(),
                          "mode": "0644", "size": len(data), "install": number != 1})
        raw = json.dumps({"files": files}).encode()
        (folder / "manifest.json").write_bytes(raw)
        self.rows[item_id] = {"id": item_id, "manifestSha256": hashlib.sha256(raw).hexdigest()}
        return self.rows[item_id]["manifestSha256"] + ".tar.gz"

    def commit(self, pins: dict[str, str]) -> str:
        (self.root / "subshells" / "registry.json").write_text(json.dumps({"schema": 1, "subshells": list(self.rows.values())}))
        rows = {item_id: {"commit": commit, "version": "1"} for item_id, commit in pins.items()}
        (self.root / "stable.json").write_text(json.dumps({"schema": 1, "subshells": rows, "rices": {}}))
        git(self.root, "add", "-A")
        git(self.root, "commit", "-qm", "x")
        return git(self.root, "rev-parse", "HEAD")

    def run_tool(self, *args: str) -> int:
        with mock.patch("sys.stdout", io.StringIO()), mock.patch("sys.stderr", io.StringIO()):
            return command.main(["--root", str(self.root), *args, str(self.out)])

    def names(self) -> set[str]:
        return {path.name for path in self.out.iterdir()}

    def test_both_tracks_are_packed_and_small_items_are_not(self) -> None:
        old = self.item("big", "1", 60)
        first = self.commit({})
        new, small = self.item("big", "2", 70), self.item("small", "1", 10)
        self.commit({"big": first})
        self.assertEqual(self.run_tool(), 0)
        self.assertEqual(self.names(), {old, new})
        self.assertNotIn(small, self.names())
        with tarfile.open(self.out / old) as archive:
            members = archive.getmembers()
            self.assertEqual(len(members), 59)  # f1 is not installed
            self.assertTrue(all(member.isreg() for member in members))
            self.assertEqual(archive.extractfile("f7.qml").read(), b"big 1 7\n")

    def test_the_same_files_make_the_same_archive(self) -> None:
        name = self.item("big", "1", 60)
        head = self.commit({})
        made = [packs.pack(Git(self.root), head, "subshells/big", "manifest.json", name) for _ in range(2)]
        self.assertEqual(made[0], made[1])
        self.assertEqual(made[0][4:8], b"\0\0\0\0", "the archive carries the time it was made")

    def test_what_is_published_is_not_made_again(self) -> None:
        name = self.item("big", "1", 60)
        self.commit({})
        have = self.root.parent / "have"
        have.write_text(name + "\n")
        self.assertEqual(self.run_tool("--have", str(have)), 0)
        self.assertEqual(self.names(), set())

    def test_files_that_are_not_the_manifests_stop_it(self) -> None:
        self.item("big", "1", 60, wrong="f9.qml")
        self.commit({})
        self.assertEqual(self.run_tool(), 1)
        self.assertEqual(self.names(), set())

    def test_a_manifest_that_is_not_the_registrys_stops_it(self) -> None:
        self.item("big", "1", 60)
        self.rows["big"]["manifestSha256"] = "0" * 64
        self.commit({})
        self.assertEqual(self.run_tool(), 1)

    def test_only_old_archives_nobody_lists_make_room(self) -> None:
        name = self.item("big", "1", 60)
        head = self.commit({})
        pins = {category: {} for category in packs.CATEGORIES}
        with mock.patch.object(packs, "KEEP", 3):
            _, spare = packs.write(Git(self.root), pins, head, [name, "a", "b"], self.out)
            self.assertEqual(spare, [])
            _, spare = packs.write(Git(self.root), pins, head, [name, "a", "b", "c", "d"], self.out)
            self.assertEqual(spare, ["a", "b"])

    def test_an_item_with_an_archive_in_it_is_refused(self) -> None:
        for data in (b"\x1f\x8b\x08\x00", b"PK\x03\x04", b"\x28\xb5\x2f\xfd"):
            self.item("big", "1", 3)
            (self.root / "subshells" / "big" / "pack.dat").write_bytes(data)
            with self.assertRaisesRegex(SecurityError, "archives are forbidden"):
                payload_files(self.root / "subshells" / "big", "subshells/big")


class WorkflowTest(unittest.TestCase):
    def test_no_pull_request_starts_it(self) -> None:
        text = (ROOT / ".github" / "workflows" / "packs.yml").read_text(encoding="utf-8")
        head = text.split("\njobs:")[0]
        self.assertNotIn("pull_request:", head)
        self.assertNotIn("pull_request_target", text)
        self.assertIn("branches: [unstable-dev]", head)
        self.assertIn("contents: read", head)
        self.assertIn("if: github.ref == 'refs/heads/unstable-dev'", text)


if __name__ == "__main__":
    unittest.main()
