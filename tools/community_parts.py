#!/usr/bin/env python3
"""Community parts of a subshell: plugins, extensions and other code by strangers.

One file, written here (tools/community_parts.py) and copied unchanged into each item
that needs it. It downloads one GitHub repository at one commit, refuses what is not a
plain file inside its own folder, and keeps everything under
$XDG_DATA_HOME/ryoku/community-parts/<item>. Not inside ryoku/subshells/<item>: a Store
update swaps that folder whole. Removing the item deletes it from the desktop's side.
It never runs anything it downloads. git does the download and checks every object
against the commit's hash.

    community_parts.py <item> catalog <https url>       the maker's list, as JSON
    community_parts.py <item> resolve <owner/repo>      the newest commit, to show and pin
    community_parts.py <item> agree                     the person read the warning
    community_parts.py <item> install <owner/repo> [--commit SHA] [--name NAME]
    community_parts.py <item> remove <name>
    community_parts.py <item> list
    community_parts.py <item> off | on                  the switch for all of them
    community_parts.py <item> start                     before loading: what to load
    community_parts.py <item> loaded                    after loading: it did not crash
    community_parts.py <item> purge
    community_parts.py <item> pack <name> <owner/repo> --commit SHA [--dir FOLDER] [--only png,webp]
    community_parts.py <item> fetch <name> <file> <https url> <sha256>
    community_parts.py <item> packs
    community_parts.py <item> remove-pack <name>

Packs are pictures, fonts, sounds and theme files: `pack` takes a repository at one commit,
`fetch` one file checked against its checksum. Only the kinds in PACK_KINDS are ever written,
so nothing in a pack is code, and they need no `agree`, switch or crash mark. An SVG with a
script or a reference outside itself is not taken, nor is markup posing as a picture.

Every command prints one JSON object with "ok". Install is also how a part is updated or
taken back: give the commit. Nothing is ever fetched by itself.

Take `--commit` only from `resolve` or from the maker's own list: GitHub also serves a
fork's commit through the address of the repository it was forked from.

The page must show this before the first install, and `agree` records that it did:
"Made by others, not checked by Ryoku. It runs with your rights."

A part that takes the shell down while loading is kept off: `start` leaves a mark that
only `loaded` removes, and a `start` that finds the mark switches every part off. Call
`start` once per shell, from one singleton (not once per screen), and `loaded` a few
seconds after the parts are created.
"""
import argparse
import fcntl
import hashlib
import json
import os
import re
import resource
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
import xml.etree.ElementTree as ElementTree
from contextlib import contextmanager
from pathlib import Path

REMOTE = "https://github.com/{}.git"  # tests point this at a local repository
PROTOCOLS = "https"
MAX_BYTES = 64 * 1024 * 1024  # one part unpacked, and the download itself
MAX_FILES = 4000
MAX_LISTING = 4 * 1024 * 1024
MAX_DEPTH = 40
TIMEOUT = 120
MAX_CATALOG = 5 * 1024 * 1024
MAX_PACK = 256 * 1024 * 1024  # one pack unpacked and its download
PACK_KINDS = frozenset("png jpg jpeg webp gif avif bmp svg ttf otf ttc woff2 wav ogg oga opus mp3 flac "
                       "mp4 webm json jsonc toml yaml yml ini conf css txt md".split())

ITEM = re.compile(r"[a-z0-9][a-z0-9-]{0,63}")
REPO = re.compile(r"[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9._-]{1,100}")
NAME = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,139}")
COMMIT = re.compile(r"[0-9a-f]{40}")
SHA256 = re.compile(r"[0-9a-f]{64}")
# Qt reads a picture by its content, whatever its name says, so the content has to be that kind
MAGIC = {"png": rb"\x89PNG", "jpg": rb"\xff\xd8", "jpeg": rb"\xff\xd8", "gif": rb"GIF8",
         "webp": rb"RIFF.{4}WEBP", "avif": rb"\x00\x00\x00.ftypavi[fs]", "bmp": rb"BM"}


class Refused(Exception):
    pass


def checked(pattern, value, what):
    if not isinstance(value, str) or not pattern.fullmatch(value) or value.split("/")[-1] in (".", ".."):
        raise Refused(f"Not a valid {what}: {str(value)[:80]!r}")
    return value


def home_of(item):
    data = os.environ.get("XDG_DATA_HOME") or ""
    if not os.path.isabs(data):
        data = os.path.join(os.path.expanduser("~"), ".local", "share")
    return Path(data, "ryoku", "community-parts", checked(ITEM, item, "item"))


@contextmanager
def locked(path):
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        yield


@contextmanager
def state(home):
    """The index, locked; written back when the block ends without an error."""
    with locked(home / "lock"):
        try:
            index = json.loads((home / "index.json").read_text(encoding="utf-8"))
        except FileNotFoundError:
            index = {}
        except (OSError, ValueError):
            # an index we cannot read says nothing about what is safe to load
            index = {"off": "The list of installed parts could not be read."}
        index.setdefault("agreed", False)
        index.setdefault("off", "")
        index.setdefault("parts", {})
        index.setdefault("packs", {})
        yield index
        new = home / "index.json.new"
        new.write_text(json.dumps(index, indent=1) + "\n", encoding="utf-8")
        new.replace(home / "index.json")


def git_call(args):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    # an empty GIT_ASKPASS also keeps SSH_ASKPASS quiet: a private repository must not open a password window
    env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull, GIT_TERMINAL_PROMPT="0", GIT_ASKPASS="",
               GIT_ALLOW_PROTOCOL=PROTOCOLS, GIT_NO_REPLACE_OBJECTS="1", LC_ALL="C")
    command = ["git", "-c", "core.hooksPath=" + os.devnull, "-c", "transfer.fsckObjects=true",
               "-c", "fetch.unpackLimit=1", "-c", "gc.auto=0", "-c", "maintenance.auto=false", *args]
    return command, env


def git(*args, cwd=None, data=None, limit=0):
    command, env = git_call(args)
    cap = (lambda: resource.setrlimit(resource.RLIMIT_FSIZE, (limit, limit))) if limit else None
    try:
        done = subprocess.run(command, cwd=cwd, env=env, input=data, capture_output=True, timeout=TIMEOUT, preexec_fn=cap)
    except FileNotFoundError:
        raise Refused("This needs git, which is not installed.")
    except subprocess.TimeoutExpired:
        raise Refused("The download took too long.")
    if done.returncode:
        said = done.stderr.decode("utf-8", "replace").strip().splitlines()
        large = f" It may be larger than {limit // 1048576} MB." if limit else ""
        raise Refused(f"git {args[0]} failed: {said[-1][:200] if said else 'it was stopped'}{large}")
    return done.stdout


def listing(commit, scratch):
    """Every file of a commit, cut off: a few hundred bytes of repeated folders can name millions."""
    command, env = git_call(["ls-tree", "-r", "-z", "-l", "--full-tree", commit])
    with subprocess.Popen(command, cwd=scratch, env=env, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL) as process:
        timer = threading.Timer(TIMEOUT, process.kill)
        timer.start()
        try:
            out = process.stdout.read(MAX_LISTING + 1)
            if len(out) > MAX_LISTING:
                process.kill()
                raise Refused("Too large: the list of files alone is over the limit.")
            code = process.wait()
        finally:
            timer.cancel()
    if code:
        raise Refused("The list of files could not be read in time.")
    return out


def resolve(repo):
    out = git("ls-remote", "--exit-code", REMOTE.format(checked(REPO, repo, "repository")), "HEAD").decode()
    return checked(COMMIT, out.split()[0] if out.split() else "", "commit")


def safe_path(path):
    parts = path.split("/")
    if len(parts) > MAX_DEPTH or any(p in ("", ".", "..") or p.lower() == ".git" for p in parts) or "\\" in path or any(ord(c) < 32 for c in path):
        raise Refused(f"A file name leaves the folder or is not allowed: {path[:120]!r}")
    return parts


def kind_of(name):
    return name.rsplit(".", 1)[-1].lower() if "." in name else ""


def inert(name, body):
    """False for what a picture may not be: something else under its name, or an SVG that runs or reaches out."""
    kind = kind_of(name)
    if kind in MAGIC:
        return re.match(MAGIC[kind], body, re.DOTALL) is not None
    if kind != "svg":
        return True
    try:
        text = body.decode("utf-8-sig")
        if "<!ENTITY" in text or "<?xml-stylesheet" in text:
            return False
        for node in ElementTree.fromstring(text).iter():
            if node.tag.rsplit("}", 1)[-1].lower() in ("script", "foreignobject", "handler", "listener"):
                return False
            for key, value in node.attrib.items():
                key = key.rsplit("}", 1)[-1].lower()
                if key.startswith("on") or (key == "href" and not value.strip().startswith(("#", "data:image/png", "data:image/jpeg"))):
                    return False
            for value in (node.text or "", *node.attrib.values()):
                if "@import" in value or ("url(" in value.lower() and re.search(r"(?i)url\(\s*(?![\"']?(#|data:image/(png|jpeg)))", value)):
                    return False
            if node.tag.rsplit("}", 1)[-1] == "style" and "\\" in (node.text or ""):
                return False  # CSS escapes would hide a url()
    except (ValueError, RecursionError, ElementTree.ParseError):
        return False
    return True


def unpack(repo, commit, into, scratch, folder="", kinds=None):
    """The files of one commit, written into `into`. All of them are checked before the first one is.
    A pack passes `kinds`: other files are left out instead of written."""
    most = MAX_BYTES if kinds is None else MAX_PACK
    git("init", "--bare", "--quiet", str(scratch))
    git("fetch", "--quiet", "--depth=1", "--no-tags", REMOTE.format(repo), commit, cwd=scratch, limit=most)
    if git("rev-parse", "--verify", "FETCH_HEAD^{commit}", cwd=scratch).decode().strip() != commit:
        raise Refused("The download is not the commit that was asked for.")
    files, total = [], 0
    for entry in listing(commit, scratch).split(b"\0"):
        if not entry:
            continue
        info, _, raw = entry.partition(b"\t")
        mode, kind, oid, size = info.split()
        path = raw.decode("utf-8", "surrogateescape")
        if kind != b"blob" or mode not in (b"100644", b"100755"):
            if kinds is not None:
                continue  # many dotfile repositories hold links; a pack leaves them out
            raise Refused(f"Only plain files are accepted, not links or submodules: {path[:120]!r}")
        names = safe_path(path)
        if kinds is not None:
            if folder:
                if not path.startswith(folder + "/"):
                    continue
                names = names[len(folder.split("/")):]
            if kind_of(names[-1]) not in kinds:
                continue
        total += int(size)
        files.append((names, oid, 0o755 if mode == b"100755" and kinds is None else 0o644))
        if total > most or len(files) > MAX_FILES:
            raise Refused(f"Too large: the limit is {most // 1048576} MB and {MAX_FILES} files.")
    if not files:
        raise Refused("The repository has no files." if kinds is None else "There is nothing of the wanted kinds in it.")
    blobs = git("cat-file", "--batch", cwd=scratch, data=b"".join(oid + b"\n" for _, oid, _ in files))
    offset = 0
    for parts, oid, mode in files:
        end = blobs.index(b"\n", offset)
        size = int(blobs[offset:end].split()[2])
        body = blobs[end + 1:end + 1 + size]
        offset = end + size + 2
        if kinds is not None and not inert(parts[-1], body):
            continue
        target = into.joinpath(*parts)
        target.parent.mkdir(parents=True, exist_ok=True)
        with open(target, "xb") as out:
            out.write(body)
        target.chmod(mode)


def install(item, repo, commit="", name=""):
    checked(REPO, repo, "repository")
    name = checked(NAME, name or repo.replace("/", "."), "name")
    home = home_of(item)

    def allowed(index):
        if not index["agreed"]:
            raise Refused("Read and accept the warning first: made by others, not checked by Ryoku.")
        have = index["parts"].get(name)
        if have and have["repo"].lower() != repo.lower():
            raise Refused(f"{name} is already installed from {have['repo']}.")
        return have

    with state(home) as index:
        allowed(index)
    # its own lock: the switch and `start` never wait behind a download
    with locked(home / "installing"):
        for stale in home.glob(".tmp-*"):
            shutil.rmtree(stale, ignore_errors=True)
        commit = checked(COMMIT, commit, "commit") if commit else resolve(repo)
        with tempfile.TemporaryDirectory(prefix=".tmp-", dir=home) as tmp:
            staging = Path(tmp, "files")
            staging.mkdir()
            unpack(repo, commit, staging, Path(tmp, "git"))
            with state(home) as index:
                have = allowed(index)
                parts = home / "parts"
                parts.mkdir(exist_ok=True)
                if (parts / name).exists():
                    (parts / name).rename(Path(tmp, "old"))
                staging.rename(parts / name)
                previous = (have["previous"] if have and have["commit"] == commit else have["commit"]) if have else ""
                index["parts"][name] = {"repo": repo, "commit": commit, "previous": previous, "installed": int(time.time())}
                return {"part": describe(home, name, index["parts"][name])}


def describe(home, name, record):
    return {"name": name, **record, "path": str(home / "parts" / name),
            "source": f"https://github.com/{record['repo']}/tree/{record['commit']}"}


def report(home, index, load=True):
    parts = [describe(home, n, r) for n, r in sorted(index["parts"].items()) if (home / "parts" / n).is_dir()]
    return {"agreed": index["agreed"], "off": index["off"], "parts": parts if load else []}


def remove(item, name):
    checked(NAME, name, "name")
    home = home_of(item)
    with state(home) as index:
        if name not in index["parts"] and not (home / "parts" / name).is_dir():  # a lost index leaves folders
            raise Refused(f"{name} is not installed.")
        shutil.rmtree(home / "parts" / name, ignore_errors=True)
        if (home / "parts" / name).exists():
            raise Refused(f"{name} could not be removed.")
        index["parts"].pop(name, None)
        return report(home, index)


def switch(item, off):
    home = home_of(item)
    with state(home) as index:
        index["off"] = "Turned off by you." if off else ""
        (home / "loading").unlink(missing_ok=True)
        return report(home, index)


def start(item):
    """What the subshell may load now. A mark left by an unfinished load turns everything off."""
    home = home_of(item)
    if not (home / "index.json").exists():
        return {"agreed": False, "off": "", "parts": []}
    with state(home) as index:
        mark = home / "loading"
        if mark.exists() and not index["off"]:
            index["off"] = "Turned off: the desktop stopped while these were loading."
        mark.unlink(missing_ok=True)
        if index["parts"] and not index["off"]:
            mark.touch()
        return report(home, index, load=not index["off"])


def pack(item, name, repo, commit, folder="", only=""):
    checked(NAME, name, "name")
    checked(REPO, repo, "repository")
    checked(COMMIT, commit, "commit")
    folder = folder.strip("/")
    if folder:
        safe_path(folder)
    kinds = PACK_KINDS & set(only.lower().split(",")) if only else PACK_KINDS
    home = home_of(item)
    with locked(home / "installing"):
        with tempfile.TemporaryDirectory(prefix=".tmp-", dir=home) as tmp:
            staging = Path(tmp, "files")
            staging.mkdir()
            unpack(repo, commit, staging, Path(tmp, "git"), folder, kinds)
            with state(home) as index:
                target = home / "packs" / name
                target.parent.mkdir(exist_ok=True)
                if target.exists():
                    target.rename(Path(tmp, "old"))
                staging.rename(target)
                index["packs"][name] = {"source": f"https://github.com/{repo}/tree/{commit}/{folder}".rstrip("/"),
                                        "installed": int(time.time())}
                return {"pack": describe_pack(home, name, index["packs"][name])}


def fetch(item, name, filename, url, sha256):
    """One file of a pack from the maker's own address, kept only if its checksum is the expected one."""
    checked(NAME, name, "name")
    checked(SHA256, sha256, "checksum")
    names = safe_path(filename)
    if kind_of(names[-1]) not in PACK_KINDS:
        raise Refused(f"This kind of file is not taken: {filename[:120]!r}")
    body = download(url, MAX_PACK, "file")
    if hashlib.sha256(body).hexdigest() != sha256:
        raise Refused("The file does not match its checksum.")
    if not inert(names[-1], body):
        raise Refused(f"This is not the picture its name says, or it runs or reaches outside itself: {filename[:120]!r}")
    home = home_of(item)
    with state(home) as index:
        folder = home / "packs" / name
        record = index["packs"].get(name)
        if record and not record.get("fetched"):
            raise Refused(f"{name} is a pack from {record['source']}; fetched files need another name.")
        have = [f.stat().st_size for f in folder.rglob("*") if f.is_file()]
        if sum(have) + len(body) > MAX_PACK or len(have) >= MAX_FILES:
            raise Refused(f"Too large: the limit is {MAX_PACK // 1048576} MB and {MAX_FILES} files.")
        target = folder.joinpath(*names)
        target.parent.mkdir(parents=True, exist_ok=True)
        part = home / ".fetch"
        part.write_bytes(body)
        part.replace(target)
        index["packs"].setdefault(name, {"source": url, "fetched": True, "installed": int(time.time())})
        return {"pack": describe_pack(home, name, index["packs"][name]), "path": str(target)}


def describe_pack(home, name, record):
    folder = home / "packs" / name
    return {"name": name, **record, "path": str(folder),
            "files": sorted(str(f.relative_to(folder)) for f in folder.rglob("*") if f.is_file())}


def packs(home, index):
    return {"packs": [describe_pack(home, n, r) for n, r in sorted(index["packs"].items()) if (home / "packs" / n).is_dir()]}


def remove_pack(item, name):
    checked(NAME, name, "name")
    home = home_of(item)
    with state(home) as index:
        if name not in index["packs"] and not (home / "packs" / name).is_dir():
            raise Refused(f"{name} is not installed.")
        shutil.rmtree(home / "packs" / name, ignore_errors=True)
        if (home / "packs" / name).exists():
            raise Refused(f"{name} could not be removed.")
        index["packs"].pop(name, None)
        return packs(home, index)


def download(url, most, what):
    if not url.startswith("https://"):
        raise Refused(f"The {what} must come over https.")
    request = urllib.request.Request(url, headers={"User-Agent": "ryoku-subshell"})
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            if not response.geturl().startswith("https://"):
                raise Refused(f"The {what} was redirected away from https.")
            body = response.read(most + 1)
    except (OSError, ValueError) as error:
        raise Refused(f"The {what} could not be read: {error}")
    if len(body) > most:
        raise Refused(f"The {what} is too large.")
    return body


def catalog(url):
    try:
        return {"data": json.loads(download(url, MAX_CATALOG, "list"))}
    except (ValueError, RecursionError) as error:
        raise Refused(f"The list could not be read: {error}")


def run(argv):
    parser = argparse.ArgumentParser(prog="community_parts.py")
    parser.add_argument("item")
    commands = parser.add_subparsers(dest="command", required=True)
    for command, argument in (("catalog", "url"), ("resolve", "repo"), ("install", "repo"), ("remove", "name")):
        commands.add_parser(command).add_argument(argument)
    commands.choices["install"].add_argument("--commit", default="")
    commands.choices["install"].add_argument("--name", default="")
    taken = commands.add_parser("pack")
    for argument in ("name", "repo"):
        taken.add_argument(argument)
    taken.add_argument("--commit", required=True)
    taken.add_argument("--dir", default="")
    taken.add_argument("--only", default="")
    one = commands.add_parser("fetch")
    for argument in ("name", "file", "url", "sha256"):
        one.add_argument(argument)
    commands.add_parser("remove-pack").add_argument("name")
    for command in ("agree", "list", "off", "on", "start", "loaded", "purge", "packs"):
        commands.add_parser(command)
    args = parser.parse_args(argv)
    home = home_of(args.item)
    if args.command == "catalog":
        return catalog(args.url)
    if args.command == "resolve":
        return {"commit": resolve(args.repo)}
    if args.command == "install":
        return install(args.item, args.repo, args.commit, args.name)
    if args.command == "remove":
        return remove(args.item, args.name)
    if args.command == "pack":
        return pack(args.item, args.name, args.repo, args.commit, args.dir, args.only)
    if args.command == "fetch":
        return fetch(args.item, args.name, args.file, args.url, args.sha256)
    if args.command == "remove-pack":
        return remove_pack(args.item, args.name)
    if args.command == "packs":
        if not (home / "index.json").exists():
            return {"packs": []}
        with state(home) as index:
            return packs(home, index)
    if args.command in ("off", "on"):
        return switch(args.item, args.command == "off")
    if args.command == "start":
        return start(args.item)
    if args.command == "loaded":
        (home / "loading").unlink(missing_ok=True)
        return {}
    if args.command == "purge":
        shutil.rmtree(home, ignore_errors=True)
        return {}
    if args.command == "list" and not (home / "index.json").exists():
        return {"agreed": False, "off": "", "parts": []}  # opening a page writes nothing
    with state(home) as index:
        if args.command == "agree":
            index["agreed"] = True
        return report(home, index)


def main(argv=None):
    try:
        print(json.dumps({"ok": True, **run(sys.argv[1:] if argv is None else argv)}))
        return 0
    except (Refused, OSError) as error:
        print(json.dumps({"ok": False, "error": str(error)}))
        return 1


if __name__ == "__main__":
    sys.exit(main())
