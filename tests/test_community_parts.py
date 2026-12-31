"""The helper that brings strangers' code onto a computer (tools/community_parts.py)."""
import hashlib
import importlib.util
import io
import json
import os
import stat
import subprocess
import tempfile
import threading
import unittest
from contextlib import redirect_stdout
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "tools" / "community_parts.py"
spec = importlib.util.spec_from_file_location("community_parts", SOURCE)
parts = importlib.util.module_from_spec(spec)
spec.loader.exec_module(parts)


class CommunityParts(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = Path(self.tmp.name)
        self.remotes = base / "remotes"
        self.data = base / "data"
        old = (parts.REMOTE, parts.PROTOCOLS, parts.MAX_BYTES, parts.MAX_FILES, parts.TIMEOUT, os.environ.get("XDG_DATA_HOME"))
        parts.REMOTE, parts.PROTOCOLS = f"file://{self.remotes}/{{}}", "file"
        os.environ["XDG_DATA_HOME"] = str(self.data)

        def restore():
            parts.REMOTE, parts.PROTOCOLS, parts.MAX_BYTES, parts.MAX_FILES, parts.TIMEOUT, home = old
            os.environ.pop("XDG_DATA_HOME") if home is None else os.environ.__setitem__("XDG_DATA_HOME", home)
        self.addCleanup(restore)
        # outside ryoku/subshells/<item>: the Store swaps that folder whole on every update
        self.home = self.data / "ryoku/community-parts/demo"

    def git(self, repo, *args, data=None):
        done = subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@t", "-C", str(self.remotes / repo), *args],
                              input=data, capture_output=True, check=True)
        return done.stdout.decode().strip()

    def repo(self, repo="ann/clock", files=None):
        path = self.remotes / repo
        path.mkdir(parents=True, exist_ok=True)
        if not (path / ".git").exists():
            self.git(repo, "init", "-q")
            self.git(repo, "config", "uploadpack.allowAnySHA1InWant", "true")
        for name, text in (files or {"Widget.qml": "Item {}\n"}).items():
            (path / name).parent.mkdir(parents=True, exist_ok=True)
            (path / name).write_bytes(text if isinstance(text, bytes) else text.encode())
        self.git(repo, "add", "-A")
        self.git(repo, "commit", "-qm", "x", "--allow-empty")
        return self.git(repo, "rev-parse", "HEAD")

    def raw_commit(self, repo, mode, name, blob=b"x\n"):
        """A commit whose tree holds an entry git's own commands would not write."""
        self.repo(repo)
        oid = self.git(repo, "hash-object", "-w", "--stdin", data=blob)
        entry = f"{mode} {name}\0".encode() + bytes.fromhex(oid)
        tree = self.git(repo, "hash-object", "-w", "-t", "tree", "--literally", "--stdin", data=entry)
        commit = self.git(repo, "commit-tree", "-m", "x", tree)
        self.git(repo, "update-ref", "HEAD", commit)
        return commit

    def run_cli(self, *argv):
        out = io.StringIO()
        with redirect_stdout(out):
            code = parts.main(["demo", *argv])
        answer = json.loads(out.getvalue())
        self.assertEqual(code == 0, answer["ok"])
        return answer

    def leftovers(self):
        return sorted(str(p.relative_to(self.home)) for p in self.home.rglob("*") if p.is_file())

    def refused(self, *argv, says=""):
        answer = self.run_cli(*argv)
        self.assertFalse(answer["ok"], answer)
        self.assertIn(says, answer["error"])
        self.assertEqual([p for p in self.leftovers() if p.startswith(("parts/", ".tmp-"))], [])
        self.assertEqual(list(self.home.glob(".tmp-*")), [])

    def test_nothing_installs_before_the_person_accepted(self):
        self.repo()
        self.refused("install", "ann/clock", says="warning")

    def test_install_shows_and_stores_the_commit_then_updates_and_goes_back(self):
        first = self.repo()
        self.run_cli("agree")
        part = self.run_cli("install", "ann/clock")["part"]
        self.assertEqual((part["name"], part["commit"], part["previous"]), ("ann.clock", first, ""))
        self.assertIn(first, part["source"])
        self.assertEqual(Path(part["path"], "Widget.qml").read_text(), "Item {}\n")
        second = self.repo(files={"Widget.qml": "Item { visible: false }\n"})
        self.assertEqual(self.run_cli("list")["parts"][0]["commit"], first, "nothing updates by itself")
        part = self.run_cli("install", "ann/clock", "--commit", second)["part"]
        self.assertEqual((part["commit"], part["previous"]), (second, first))
        part = self.run_cli("install", "ann/clock", "--commit", first)["part"]
        self.assertEqual(Path(part["path"], "Widget.qml").read_text(), "Item {}\n")

    def test_a_fixed_commit_wins_over_what_the_branch_holds_now(self):
        first = self.repo()
        self.repo(files={"Widget.qml": "changed\n"})
        self.run_cli("agree")
        part = self.run_cli("install", "ann/clock", "--commit", first)["part"]
        self.assertEqual(Path(part["path"], "Widget.qml").read_text(), "Item {}\n")

    def test_a_commit_that_is_not_there_is_refused(self):
        self.repo()
        self.run_cli("agree")
        self.refused("install", "ann/clock", "--commit", "0" * 40, says="git")

    def test_links_and_submodules_are_refused(self):
        self.run_cli("agree")
        self.raw_commit("ann/link", "120000", "away", b"/etc/passwd")
        self.refused("install", "ann/link", says="plain files")
        self.repo("ann/sub")
        self.git("ann/sub", "update-index", "--add", "--cacheinfo", "160000," + "1" * 40 + ",other")
        self.git("ann/sub", "commit", "-qm", "x")
        self.refused("install", "ann/sub", says="")

    def test_names_that_leave_the_folder_are_refused(self):
        self.run_cli("agree")
        for n, name in enumerate(("..", "../escape", "/tmp/escape", ".git", ".GIT", "a\\b")):
            self.raw_commit(f"ann/path{n}", "100644", name)
            self.refused("install", f"ann/path{n}")
        self.assertFalse((self.data / "ryoku/subshells/demo/escape").exists())
        for name in ("../x", "/x", "a//b", "a/./b", "a/.git/c", "a\nb"):
            with self.assertRaises(parts.Refused):
                parts.safe_path(name)

    def test_no_file_ever_gets_the_set_uid_bit(self):
        self.run_cli("agree")
        self.raw_commit("ann/suid", "104755", "run")
        answer = self.run_cli("install", "ann/suid")
        if answer["ok"]:
            self.assertFalse(Path(answer["part"]["path"], "run").stat().st_mode & (stat.S_ISUID | stat.S_ISGID))

    def test_size_and_count_limits(self):
        self.run_cli("agree")
        self.repo("ann/big", {"a": "x" * 3000, "b": "y" * 3000})
        parts.MAX_BYTES = 5000
        self.refused("install", "ann/big", says="")
        parts.MAX_BYTES, parts.MAX_FILES = 10**6, 1
        self.refused("install", "ann/big", says="Too large")

    def test_an_update_that_is_refused_keeps_the_old_version(self):
        self.run_cli("agree")
        first = self.repo()
        self.run_cli("install", "ann/clock")
        os.symlink("/etc/passwd", self.remotes / "ann/clock/away")
        bad = self.repo(files={"Widget.qml": "new\n"})
        answer = self.run_cli("install", "ann/clock", "--commit", bad)
        self.assertFalse(answer["ok"])
        part = self.run_cli("list")["parts"][0]
        self.assertEqual(part["commit"], first)
        self.assertEqual(sorted(p.name for p in Path(part["path"]).iterdir()), ["Widget.qml"])

    def test_a_name_belongs_to_one_repository(self):
        self.run_cli("agree")
        self.repo()
        self.repo("eve/clock")
        self.run_cli("install", "ann/clock", "--name", "clock")
        self.assertIn("already installed", self.run_cli("install", "eve/clock", "--name", "clock")["error"])

    def test_bad_arguments_are_refused(self):
        self.run_cli("agree")
        for argv in (("install", "../../etc"), ("install", "ann/.."), ("install", "https://evil/x"),
                     ("install", "ann/clock", "--name", "../x"), ("install", "ann/clock", "--commit", "HEAD"),
                     ("remove", ".."), ("catalog", "http://example.org/x.json"), ("catalog", "file:///etc/passwd")):
            self.assertFalse(self.run_cli(*argv)["ok"], argv)
        with self.assertRaises(parts.Refused):
            parts.home_of("../x")

    def test_removal_leaves_nothing_behind(self):
        self.run_cli("agree")
        self.repo(files={"deep/er/Widget.qml": "Item {}\n"})
        self.run_cli("install", "ann/clock")
        self.assertEqual(self.run_cli("remove", "ann.clock")["parts"], [])
        self.assertEqual(self.leftovers(), ["index.json", "installing", "lock"])
        self.assertEqual(list((self.home / "parts").iterdir()), [])
        self.run_cli("purge")
        self.assertFalse(self.home.exists())

    def test_the_switch_turns_all_of_them_off(self):
        self.run_cli("agree")
        self.repo()
        self.run_cli("install", "ann/clock")
        self.run_cli("off")
        self.assertEqual(self.run_cli("start")["parts"], [])
        self.assertEqual(len(self.run_cli("list")["parts"]), 1, "the page still shows them")
        self.run_cli("on")
        self.assertEqual(len(self.run_cli("start")["parts"]), 1)

    def test_a_part_that_takes_the_shell_down_stays_off(self):
        self.run_cli("agree")
        self.repo()
        self.run_cli("install", "ann/clock")
        self.assertEqual(len(self.run_cli("start")["parts"]), 1)
        self.run_cli("loaded")
        self.assertEqual(len(self.run_cli("start")["parts"]), 1, "a finished load is not a crash")
        answer = self.run_cli("start")  # the shell died before `loaded`
        self.assertEqual(answer["parts"], [])
        self.assertIn("stopped while", answer["off"])
        self.assertEqual(self.run_cli("start")["parts"], [], "and it stays off")
        self.run_cli("on")
        self.assertEqual(len(self.run_cli("start")["parts"]), 1)

    def test_an_unreadable_index_loads_nothing(self):
        self.home.mkdir(parents=True)
        (self.home / "index.json").write_text("{broken")
        self.assertEqual(self.run_cli("start")["parts"], [])

    def test_a_computer_that_never_used_it_gets_no_folder(self):
        self.assertEqual(self.run_cli("start")["parts"], [])
        self.assertEqual(self.run_cli("list")["parts"], [])
        self.assertFalse(self.home.exists())

    def nested(self, repo, levels, files):
        """A commit of `levels` folders that each repeat the one below ten times."""
        self.repo(repo)
        oid = self.git(repo, "hash-object", "-w", "--stdin", data=b"")
        leaf = "".join(f"100644 blob {oid}\tf{i}\n" for i in range(files))
        tree = self.git(repo, "mktree", data=leaf.encode())
        for _ in range(levels):
            tree = self.git(repo, "mktree", data="".join(f"040000 tree {tree}\td{i}\n" for i in range(10)).encode())
        self.git(repo, "update-ref", "HEAD", self.git(repo, "commit-tree", "-m", "x", tree))

    def test_a_few_bytes_cannot_name_millions_of_files_or_walk_forever(self):
        self.run_cli("agree")
        self.nested("ann/bomb", 5, 10)
        self.refused("install", "ann/bomb", says="list of files")
        self.nested("ann/hollow", 8, 0)  # prints nothing, only burns time
        parts.TIMEOUT = 2
        self.refused("install", "ann/hollow", says="in time")

    def test_a_very_deep_path_or_list_is_an_answer_not_a_crash(self):
        self.run_cli("agree")
        self.repo("ann/deep")
        oid = self.git("ann/deep", "hash-object", "-w", "--stdin", data=b"x")
        tree = self.git("ann/deep", "mktree", data=f"100644 blob {oid}\tf\n".encode())
        for _ in range(1100):
            tree = self.git("ann/deep", "mktree", data=f"040000 tree {tree}\td\n".encode())
        self.git("ann/deep", "update-ref", "HEAD", self.git("ann/deep", "commit-tree", "-m", "x", tree))
        self.refused("install", "ann/deep", says="not allowed")

        def deep_list(*args, **kwargs):
            answer = io.BytesIO(b"[" * 100000)
            answer.geturl = lambda: "https://example.org/list.json"
            return answer
        real, parts.urllib.request.urlopen = parts.urllib.request.urlopen, deep_list
        self.addCleanup(setattr, parts.urllib.request, "urlopen", real)
        self.assertFalse(self.run_cli("catalog", "https://example.org/list.json")["ok"])

    def test_a_private_repository_never_opens_a_password_window(self):
        class Private(BaseHTTPRequestHandler):
            def do_GET(self):
                self.send_response(401)
                self.send_header("WWW-Authenticate", 'Basic realm="x"')
                self.end_headers()

            def log_message(self, *args):
                pass
        server = HTTPServer(("127.0.0.1", 0), Private)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        asked = Path(self.tmp.name, "asked")
        askpass = Path(self.tmp.name, "askpass")
        askpass.write_text(f"#!/bin/sh\necho asked >> '{asked}'\n")
        askpass.chmod(0o755)
        old = os.environ.get("SSH_ASKPASS")
        os.environ["SSH_ASKPASS"] = str(askpass)
        self.addCleanup(lambda: os.environ.pop("SSH_ASKPASS") if old is None else os.environ.__setitem__("SSH_ASKPASS", old))
        parts.REMOTE, parts.PROTOCOLS = f"http://127.0.0.1:{server.server_port}/{{}}", "http"
        self.assertFalse(self.run_cli("resolve", "ann/private")["ok"])
        self.assertFalse(asked.exists())

    def test_the_switch_does_not_wait_behind_a_download(self):
        self.run_cli("agree")
        self.repo()
        real, waited = parts.unpack, []

        def slow(*args):
            other = threading.Thread(target=parts.switch, args=("demo", True), daemon=True)
            other.start()
            other.join(5)
            waited.append(other.is_alive())
            real(*args)
        parts.unpack = slow
        self.addCleanup(setattr, parts, "unpack", real)
        self.assertTrue(self.run_cli("install", "ann/clock")["ok"])
        self.assertEqual(waited, [False])
        self.assertTrue(self.run_cli("list")["off"], "and the install kept it off")

    def test_a_lost_index_still_lets_a_part_be_removed(self):
        self.run_cli("agree")
        self.repo()
        self.run_cli("install", "ann/clock")
        (self.home / "index.json").write_text("")
        self.assertTrue(self.run_cli("remove", "ann.clock")["ok"])
        self.assertEqual(list((self.home / "parts").iterdir()), [])

    def test_a_pack_takes_pictures_and_themes_and_never_code(self):
        commit = self.repo("ann/look", {"walls/a.png": b"\x89PNG", "walls/deep/b.JPG": b"\xff\xd8", "walls/run.sh": "x", "Widget.qml": "x",
                                        "other/c.png": b"\x89PNG", "walls/u16.png": "<svg/>".encode("utf-16")})
        os.symlink("/etc/passwd", self.remotes / "ann/look/walls/away.png")
        self.git("ann/look", "add", "-A")
        self.git("ann/look", "commit", "-qm", "link")
        commit = self.git("ann/look", "rev-parse", "HEAD")
        answer = self.run_cli("pack", "look", "ann/look", "--commit", commit, "--dir", "walls")
        self.assertEqual(answer["pack"]["files"], ["a.png", "deep/b.JPG"], answer)
        self.assertEqual(self.run_cli("list")["parts"], [], "a pack is not a part to load")
        self.assertEqual(self.run_cli("packs")["packs"][0]["files"], ["a.png", "deep/b.JPG"])
        only = self.run_cli("pack", "all", "ann/look", "--commit", commit, "--only", "png,sh,qml")["pack"]
        self.assertEqual(only["files"], ["other/c.png", "walls/a.png"], "asking for code gets none")
        self.run_cli("remove-pack", "look")
        self.run_cli("remove-pack", "all")
        self.assertEqual(list((self.home / "packs").iterdir()), [])
        self.assertFalse(self.run_cli("pack", "x", "ann/look", "--commit", commit, "--dir", "../..")["ok"])
        parts.MAX_PACK, old = 1, parts.MAX_PACK
        self.addCleanup(setattr, parts, "MAX_PACK", old)
        self.assertFalse(self.run_cli("pack", "big", "ann/look", "--commit", commit)["ok"])

    def test_a_fetched_file_must_match_its_checksum_and_kind(self):
        def served(*args, **kwargs):
            answer = io.BytesIO(b"\x89PNGpicture")
            answer.geturl = lambda: "https://example.org/w.png"
            return answer
        real, parts.urllib.request.urlopen = parts.urllib.request.urlopen, served
        self.addCleanup(setattr, parts.urllib.request, "urlopen", real)
        url, good = "https://example.org/w.png", hashlib.sha256(b"\x89PNGpicture").hexdigest()
        for argv, says in ((("walls", "w.png", url, "0" * 64), "checksum"),
                           (("walls", "w.sh", url, good), "kind"),
                           (("walls", "../w.png", url, good), "not allowed"),
                           (("..", "w.png", url, good), "name"),
                           (("walls", "w.png", "http://example.org/w.png", good), "https")):
            self.assertIn(says, self.run_cli("fetch", *argv)["error"], argv)
        self.assertFalse((self.home / "packs").exists())
        path = Path(self.run_cli("fetch", "walls", "sea/w.png", url, good)["path"])
        self.assertEqual(path.read_bytes(), b"\x89PNGpicture")
        parts.MAX_FILES, old = 1, parts.MAX_FILES
        self.addCleanup(setattr, parts, "MAX_FILES", old)
        self.assertIn("Too large", self.run_cli("fetch", "walls", "two.png", url, good)["error"])
        self.assertFalse(path.stat().st_mode & 0o111)
        self.run_cli("remove-pack", "walls")
        self.assertFalse(path.exists())

    def test_a_picture_that_runs_or_reaches_out_is_not_taken(self):
        svg = '<svg xmlns="http://www.w3.org/2000/svg" xmlns:x="http://www.w3.org/1999/xlink">{}</svg>'
        bad = ['<script>a()</script>', '<rect onload="a()"/>', '<image x:href="https://example.org/a.png"/>',
               '<image href="file:///etc/passwd"/>', '<image href="data:image/svg+xml;base64,AAAA"/>',
               '<image href="other.png"/>', '<style>@import "a.css";</style>', '<style>rect{fill:url(http://x/a)}</style>',
               '<rect fill="url(&#104;ttp://x/a)"/>', '<style>rect{fill:\\75rl(a)}</style>', '<foreignObject/>']
        files = {f"bad{n}.svg": svg.format(body) for n, body in enumerate(bad)}
        files.update({"entity.svg": '<!DOCTYPE svg [<!ENTITY a "b">]>' + svg.format("&a;"), "fake.png": svg.format(""),
                      "broken.svg": "<svg", "x.webp": "<!--aaaaWEBP-->" + svg.format(""),
                      "x.avif": "<!--ftyp-->" + svg.format(""), "good.webp": b"RIFF\x00\x00\x00\x00WEBP",
                      "good.avif": b"\x00\x00\x00 ftypavif", "good.svg": svg.format('<a href="#g"/><rect fill="url(#g)"/>'
                                                                    '<image href="data:image/png;base64,AAAA"/>')})
        commit = self.repo("ann/icons", files)
        self.assertEqual(self.run_cli("pack", "icons", "ann/icons", "--commit", commit)["pack"]["files"], ["good.avif", "good.svg", "good.webp"])

    def test_every_copy_in_an_item_is_this_file(self):
        for copy in (ROOT / "subshells").glob("*/**/community_parts.py"):
            self.assertEqual(copy.read_bytes(), SOURCE.read_bytes(), str(copy.relative_to(ROOT)))


if __name__ == "__main__":
    unittest.main()
