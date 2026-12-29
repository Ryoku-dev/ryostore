#!/usr/bin/env python3
"""Make, try and submit an addition, or submit a rice. Ryoku runs this as `ryostore new`, `ryostore test` and `ryostore submit`."""

from __future__ import annotations

import argparse
from datetime import datetime
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time
import tomllib
from typing import Any
from urllib.parse import urlencode

from check_qml import local_compiler
from measure import argv, machine_info
from ryostore_tools.catalogue import CatalogueError, json_bytes, load_item
from ryostore_tools import rices
from ryostore_tools.standards import ACCESS, REPO_PATTERN, kind_of, problems as standard_problems


KIT = Path(__file__).resolve().parent.parent
STORE = "Ryoku-dev/ryostore"
# Pull requests go here. Ryoku's unstable channel installs from it; what works moves to main.
BRANCH = "unstable-dev"
SOURCE = "Being tested"
SCHEMA = f"https://raw.githubusercontent.com/{STORE}/main/schema/"
# what `ryostore new` takes, and the kind the repo is named for
STARTERS = {"subshell": "subshell", "widget": "widget", "bar": "other", "dock": "other", "launcher": "other"}
# where each part is picked: (hub route, what to tell people)
PLACES = {
    "subshell": ("subshells", "Ryoku Settings, under Desktop, then Subshells"),
    "bar": ("bar", "Ryoku Settings, under Appearance, then Bar"),
    "dock": ("dock", "Ryoku Settings, under Appearance, then Dock"),
    "launcher": ("launcher", "Ryoku Settings, under Appearance, then App launcher"),
    "desktopWidgets": ("widgets", "the widget list: right-click the desktop, Edit desktop, Widgets"),
    "lockscreen": ("lock-screen", "Ryoku Settings, under Lock screen"),
}
PROMISES = (
    "I used this on my own machine before opening the pull request.",
    "I will fix failing checks within a week.",
    "I will update it when a new Ryoku version needs it.",
)
RICE_PROMISES = (
    "I made this look myself.",
    "I may share its wallpaper and pictures, and I said who made the wallpaper.",
    "I will update it when a new Ryoku version needs it.",
)


class Stop(Exception):
    """A message for the person at the terminal, in place of a traceback."""


def home(variable: str, fallback: str) -> Path:
    return Path(os.environ.get(variable) or Path.home() / fallback)


def desk() -> Path:
    """A small local store holding only what is being tested. Ryoku installs from it like from any other."""
    return home("XDG_DATA_HOME", ".local/share") / "ryoku/being-tested"


def record_path(item_id: str) -> Path:
    return home("XDG_STATE_HOME", ".local/state") / "ryoku/being-tested" / f"{item_id}.json"


def run(*command: str, check: str = "", cwd: Path | None = None, timeout: float = 900) -> str:
    """The command's output. `check` is what to tell the person when it fails."""
    try:
        result = subprocess.run(command, cwd=cwd, capture_output=True, text=True, timeout=timeout)
    except (OSError, subprocess.TimeoutExpired) as error:
        raise Stop(f"{check or command[0]}: {error}") from error
    if check and result.returncode:
        raise Stop(f"{check}: {(result.stderr or result.stdout).strip()}")
    return result.stdout


def say(mark: str, text: str) -> None:
    colour = {"ok": "32", "fix": "31", "todo": "33"}.get(mark, "0")
    mark = f"{mark:<5}"
    print(f"  \033[{colour}m{mark}\033[0m {text}" if sys.stdout.isatty() else f"  {mark} {text}")


def read_json(path: Path) -> dict[str, Any]:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def write_json(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(json_bytes(value))


# ---------------------------------------------------------------- new

def new(kind: str, name: str, where: Path) -> Path:
    if kind not in STARTERS:
        raise Stop("Start with one of: " + ", ".join(STARTERS) + ".\nFor anything else, start from the closest one; the repo is then named ryoku-other-<name>.")
    item_id = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
    target = where / f"ryoku-{STARTERS[kind]}-{item_id}"
    if target.exists():
        raise Stop(f"{target} already exists")
    spec = importlib.util.spec_from_file_location("ryostore_new", KIT / "tools/new.py")
    scaffolder = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(scaffolder)
    owner = run("gh", "api", "user", "-q", ".login").strip() if shutil.which("gh") else ""
    author = run("git", "config", "user.name").strip() or owner
    with tempfile.TemporaryDirectory() as temporary:
        root = Path(temporary)
        shutil.copytree(KIT / "templates", root / "templates")
        try:
            made = scaffolder.scaffold(root, "widget" if kind == "widget" else "subshell", item_id, only=kind if STARTERS[kind] == "other" else "")
        except ValueError as error:
            raise Stop(str(error)) from error
        path = made / "item.toml"
        text = path.read_text(encoding="utf-8").replace("listed = false\n", "")
        text = text.replace('origin = "ryoku-original"\n', (
            'origin = "ryoku-original"\n'
            f'repo = "https://github.com/{owner or "your-github"}/{target.name}"\n'
            f'ryoku = "{ryoku_version() or "2.0"}"\n'
        ))
        if author:
            text = text.replace('"Your Name"', json.dumps(author, ensure_ascii=False))
        path.write_text(text, encoding="utf-8")
        notice = made / "NOTICE"
        text = notice.read_text(encoding="utf-8").replace(f"your-github/{item_id}", f"{owner or 'your-github'}/{target.name}")
        text = text.replace("(C) 2026", f"(C) {time.localtime().tm_year}")
        notice.write_text(text.replace("Your Name", author or "Your Name"), encoding="utf-8")
        for path in made.rglob("*.toml"):
            path.write_text(re.sub(r"(?m)^#:schema \S*/schema/", f"#:schema {SCHEMA}", path.read_text(encoding="utf-8")), encoding="utf-8")
        # the shortcut ledger is for ports of other desktops; yours says it under [access]
        for name in ("keybindings.json", "KEYBINDINGS.md"):
            (made / "data" / name).unlink(missing_ok=True)
        if (made / "data").is_dir() and not any((made / "data").iterdir()):
            (made / "data").rmdir()
        shutil.move(made, target)
    run("git", "init", "-q", "-b", "main", cwd=target)
    return target


# ---------------------------------------------------------------- checks

def folder_item(folder: Path) -> tuple[Path, dict[str, Any]]:
    folder = folder.expanduser().resolve()
    try:
        metadata = tomllib.loads((folder / "item.toml").read_text(encoding="utf-8"))
    except FileNotFoundError:
        raise Stop(f"{folder} has no item.toml. Start one with: ryostore new widget <name>")
    except (OSError, UnicodeDecodeError, tomllib.TOMLDecodeError) as error:
        raise Stop(f"item.toml: {error}") from error
    if not re.fullmatch(r"[a-z][a-z0-9-]{1,30}", str(metadata.get("id", ""))):
        raise Stop("item.toml: id is missing, or is not lowercase letters, digits and dashes")
    return folder, metadata


def copy_item(folder: Path, target: Path) -> None:
    """The folder as the Store keeps it: everything but dot files, ignored files and the generated manifest."""
    listed = subprocess.run(["git", "-C", str(folder), "ls-files", "-co", "--exclude-standard", "-z"], capture_output=True)
    if listed.returncode == 0:
        names = [os.fsdecode(name) for name in listed.stdout.split(b"\0") if name]
    else:
        names = [path.relative_to(folder).as_posix() for path in folder.rglob("*") if path.is_symlink() or path.is_file()]
    for name in names:
        source = folder / name
        if name.startswith(".") or name == "manifest.json" or not (source.is_symlink() or source.is_file()):
            continue
        (target / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, target / name, follow_symlinks=False)


def qml_problems(item: Path) -> list[str] | None:
    """Files Qt cannot parse, or None when this machine has no QML compiler. Nothing is run."""
    compiler = local_compiler()
    if compiler is None:
        return None
    found = []
    with tempfile.TemporaryDirectory() as temporary:
        for path in sorted((item / "qml").rglob("*.qml")):
            result = subprocess.run([compiler, "--only-bytecode", "-o", f"{temporary}/out.qmlc", "--", path], capture_output=True, text=True)
            if result.returncode:
                found.append((result.stderr.strip().splitlines() or ["does not parse"])[0].replace(f"{item}/", ""))
    return found


def own_tests(item: Path) -> list[str]:
    spec = importlib.util.spec_from_file_location("ryostore_item_tests", KIT / "tools/test.py")
    runner = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = runner  # its dataclass looks itself up
    spec.loader.exec_module(runner)
    found = []
    for command in runner.commands_for(item):
        result = subprocess.run(command.argv, cwd=item, capture_output=True, text=True, env=os.environ | {"PYTHONDONTWRITEBYTECODE": "1"})
        if result.returncode:
            found.append(f"tests: {command.label} failed\n" + (result.stderr or result.stdout).strip()[-1200:])
    return found


class Checked:
    """One folder after the checks: what stops it from running here, and what is left before it can be submitted."""

    def __init__(self, folder: Path, metadata: dict[str, Any], root: Path):
        self.folder, self.metadata, self.id = folder, metadata, metadata["id"]
        self.item = root / "subshells" / self.id
        copy_item(folder, self.item)
        # the Store's tools beside the item, as in CI: its reviewed exceptions, and the modules an item's own tests import
        (root / "tools").symlink_to(KIT / "tools", target_is_directory=True)
        self.broken: list[str] = []
        self.todo: list[str] = []
        self.row: dict[str, Any] = {}
        self.in_store = False
        prefix = f"subshells/{self.id}/"
        try:
            built = load_item(root, "subshells", self.item)
        except CatalogueError as error:
            self.broken = [line.replace(prefix, "") for line in str(error).splitlines()]
            return
        self.row = built.registry_entry
        (self.item / "manifest.json").write_bytes(built.manifest_bytes)
        self.provides = json.loads(built.manifest_bytes)["shell"]["provides"]
        parse = qml_problems(self.item)
        self.parsed = parse is not None
        self.broken = (parse or []) + own_tests(self.item)
        # CI skips the standards for an item that was in the Store before additions had their own repo
        self.in_store = not metadata.get("repo") and any(
            row["id"] == self.id and row.get("upstream") == self.row["upstream"]
            for row in read_json(KIT / "subshells/registry.json").get("subshells", []))
        self.todo = ([] if self.in_store else standard_problems(self.item, self.provides)) + self.taken()
        here = ryoku_version()
        if here and metadata.get("ryoku") and metadata["ryoku"] != here:
            self.todo.append(f"item.toml: ryoku says {metadata['ryoku']}, and this machine runs {here}")

    @property
    def print(self) -> str:
        """Changes when any file does."""
        return self.row["manifestSha256"]

    @property
    def kind(self) -> str:
        return kind_of(self.metadata, self.provides)

    def taken(self) -> list[str]:
        """Ids another addition in the Store already uses."""
        found = []
        for row in read_json(KIT / "subshells/registry.json").get("subshells", []):
            if row["id"] == self.id:
                if row.get("upstream") != self.row["upstream"]:
                    found.append(f"item.toml: the id {self.id} belongs to {row['name']} by {row['author']}; pick another")
                continue
            for kind, ids in row.get("provides", {}).items():
                found.extend(f"item.toml: the {kind} id {own} belongs to {row['name']}; start yours with {self.id}" for own in self.row.get("provides", {}).get(kind, []) if own in ids)
        return found

    def report(self) -> None:
        name = self.metadata.get("name", self.id)
        print(f"\n{name} {self.metadata.get('version', '')}\n")
        if self.broken:
            for problem in self.broken:
                say("fix", problem)
            return
        if self.parsed:
            say("ok", "it builds, every file parses, and the safety screen found nothing")
        else:
            say("ok", "it builds and the safety screen found nothing")
            say("note", "QML not parsed here: no qmlcachegen (install Qt's declarative tools or set RYOSTORE_QMLCACHEGEN); the Store's checks parse it")
        access = self.metadata.get("access", {})
        say("ok", "touches: " + (", ".join(ACCESS[key][0].lower() for key in ACCESS if key in access) or "nothing outside its own folder"))
        for problem in self.todo:
            say("todo", problem)
        if self.in_store:
            say("note", "already in the Store without its own repo: update it with a pull request to the Store; the checks there skip the submission standards for it")
        elif not self.todo:
            say("ok", "README, description and previews are ready")


# ---------------------------------------------------------------- this machine

def ryoku_version() -> str:
    match = re.search(r"(\d+\.\d+)", run("ryoku", "version") if shutil.which("ryoku") else "")
    return match[1] if match else ""


def shells_row(item_id: str) -> dict[str, Any]:
    index = read_json(home("XDG_STATE_HOME", ".local/state") / "ryoku/store/shells.json")
    return next((row for row in index.get("items", []) if row.get("id") == item_id and row.get("source") == "store"), {})


def source_id() -> str:
    config = read_json(home("XDG_CONFIG_HOME", ".config") / "ryoku/ryostore-sources.json")
    return next((row["id"] for row in config.get("sources", []) if row.get("url") == f"file://{desk()}"), "")


def ryostore() -> str:
    return os.environ.get("RYOSTORE_BIN") or "ryostore"


def put_on_desk(checked: Checked) -> None:
    shelf = desk() / "subshells"
    shutil.rmtree(shelf / checked.id, ignore_errors=True)
    shutil.copytree(checked.item, shelf / checked.id, symlinks=True)
    rows = [row for row in read_json(shelf / "registry.json").get("subshells", []) if row["id"] != checked.id]
    write_json(shelf / "registry.json", {"schema": 1, "subshells": sorted([*rows, checked.row], key=lambda row: row["id"])})
    write_json(desk() / "ryostore.json", {
        "schema": 1, "name": SOURCE, "categories": ["subshells"],
        "description": "What you are testing on this machine with ryostore test.",
    })


def clear_desk(item_id: str) -> None:
    shelf = desk() / "subshells"
    shutil.rmtree(shelf / item_id, ignore_errors=True)
    rows = [row for row in read_json(shelf / "registry.json").get("subshells", []) if row["id"] != item_id]
    if rows:
        write_json(shelf / "registry.json", {"schema": 1, "subshells": rows})
        return
    if source := source_id():
        run(ryostore(), "sources", "remove", source, check="Could not take the test store off the list")
    shutil.rmtree(desk(), ignore_errors=True)


def install(checked: Checked) -> None:
    first = not shells_row(checked.id)
    put_on_desk(checked)
    try:
        if not source_id():
            run(ryostore(), "sources", "add", str(desk()), check="Could not add the test store")
        run(ryostore(), "install", "subshells", checked.id, "--source", source_id(), check="Ryoku would not install it")
    except Stop:
        if first:
            clear_desk(checked.id)
        raise
    write_json(record_path(checked.id), {"version": checked.row["version"], "print": checked.print, "started": datetime.now().isoformat(timespec="seconds")})
    kinds = ["subshell"] if checked.kind == "subshell" else [*(["bar"] if checked.metadata["shell"].get("standaloneBar") else []), *checked.provides]
    route, place = next((PLACES[kind] for kind in kinds if kind in PLACES), ("subshells", "Ryoku Settings, under Desktop, then Subshells"))
    say("ok", f"it is on this machine now, in {place}")
    if first:
        subprocess.run(["ryoku-shell", "hub", "open", route], capture_output=True)
    print(f"\nTurn it on and use it like you would any other day. Try light and dark, and all four styles.\nChanged something? Run the same command again.\nHappy with it?\n\n  ryostore test {quoted(checked.folder)} --done\n")


def quoted(folder: Path) -> str:
    try:
        folder = folder.relative_to(Path.cwd())
    except ValueError:
        pass
    return f"'{folder}'" if re.search(r"[^\w./-]", str(folder)) else str(folder)


def shell_pid() -> int:
    for entry in Path("/proc").iterdir():
        if entry.name.isdigit():
            command = argv(int(entry.name))
            if command and Path(command[0]).name in {"qs", "quickshell"} and "shell" in {Path(part).name for part in command[1:]}:
                return int(entry.name)
    return 0


def log_problems(folder: str) -> list[str]:
    """Warnings and errors the running shell logged about this version's files."""
    pid = shell_pid()
    if not pid or not folder:
        return []
    log = run("qs", "log", "--pid", str(pid), timeout=60)
    log = re.sub(r"\x1b\[[0-9;]*m", "", log)
    part = folder.split("/unpacked/", 1)[-1]
    found = []
    for line in log.splitlines():
        if part in line and re.search(r"\b(?:WARN|ERROR|CRITICAL|FATAL)\b", line):
            line = re.sub(r"\S*" + re.escape(part) + "/", "", line.split(":", 1)[-1]).strip()
            if line not in found:
                found.append(line)
    return found


def still_running(item_id: str) -> list[str]:
    mark = f"/unpacked/subshells/{item_id}/"
    found = []
    for entry in Path("/proc").iterdir():
        if entry.name.isdigit() and int(entry.name) != os.getpid():
            command = " ".join(argv(int(entry.name)))
            if mark in command:
                found.append(command[:160])
    return found


def remove(item_id: str) -> None:
    if shells_row(item_id) and (source := source_id()):
        run(ryostore(), "remove", "subshells", item_id, "--source", source, check="Could not remove it")
    clear_desk(item_id)


def done(checked: Checked) -> None:
    record = read_json(record_path(checked.id))
    row = shells_row(checked.id)
    if not row or not record.get("started"):
        raise Stop("It is not on this machine. Run ryostore test first, without --done.")
    if record.get("print") != checked.print:
        raise Stop("You changed files since you last put it on this machine. Run ryostore test again, without --done, and check the change.")
    if not row.get("inUse"):
        raise Stop("It is installed but not turned on. Turn it on, use it, then run this again.")
    complaints = log_problems(row.get("dir", ""))
    if complaints:
        for line in complaints[:20]:
            say("fix", line)
        raise Stop(f"The shell logged {len(complaints)} problem{'s' * (len(complaints) != 1)} in your files. Fix them, then run ryostore test again.")
    say("ok", "the shell logged no problems in your files")
    minutes = max(1, round((datetime.now() - datetime.fromisoformat(record["started"])).total_seconds() / 60))
    machine = machine_info(shell_pid()) if shell_pid() else {"gpu": "unknown", "outputs": [], "scale": 1.0}
    remove(checked.id)
    deadline = time.monotonic() + 10
    while (left := still_running(checked.id)) and time.monotonic() < deadline:
        time.sleep(0.5)
    if left:
        for command in left:
            say("fix", f"still running after it was removed: {command}")
        raise Stop("Stop what you start. Anything you launch has to end when your work is switched off.")
    say("ok", "it came off cleanly, with nothing left running")
    compositor = re.search(r"(?m)^Provider:\s*(\S+)", run("ryoku", "wm", "status"))
    write_json(record_path(checked.id), record | {
        "passed": True, "minutes": minutes,
        "ryoku": run("ryoku", "version").strip(),
        "machine": ", ".join(filter(None, (
            compositor[1] if compositor else "", machine["gpu"].removesuffix("unknown"), " and ".join(machine["outputs"]), f"scale {machine['scale']:.3g}",
        ))),
    })
    print("\nIt is off this machine again. Pick your own look back in Ryoku Settings if you switched away from it.")
    if checked.todo:
        print("\nBefore you submit, finish the list above and run ryostore test once more.\n")
    else:
        print(f"\nReady. Push your repo, then:\n\n  ryostore submit {quoted(checked.folder)}\n")


# ---------------------------------------------------------------- submit

def pull_request_body(checked: Checked, commit: str, record: dict[str, Any], images: str) -> str:
    access = checked.metadata.get("access", {})
    previews = [checked.metadata.get("preview", "preview.webp"), *checked.metadata.get("screenshots", [])]
    return "\n".join([
        "## Classification", "official" if checked.metadata.get("official") else "community", "",
        "## Repo", checked.metadata["repo"], f"Commit: {commit}", "",
        "## What it does", checked.metadata["description"].strip(), "",
        "## Previews", *(f"![{Path(name).stem}]({images}/{name})" for name in previews), "",
        "## What it touches", *([f"{ACCESS[key][0]}: {access[key].strip()}" for key in ACCESS if key in access] or ["Nothing outside its own folder."]), "",
        "## Tested", f"Ryoku: {record['ryoku']}", f"Machine: {record['machine']}",
        f"Result: Used for {record['minutes']} min. No problems in the shell's log, and nothing left running after it was removed.", "",
        "## Promises", *(f"- [x] {promise}" for promise in PROMISES), "",
        "## Content declaration", "Adult content: no", "Extreme hate content: none", "",
    ])


def pushed_commit(checked: Checked) -> str:
    folder = checked.folder
    if run("git", "status", "--porcelain", cwd=folder, check="This folder is not a git repo yet"):
        raise Stop("You have changes that are not committed. Commit and push them first.")
    commit = run("git", "rev-parse", "HEAD", cwd=folder, check="Commit your work first").strip()
    repo = checked.metadata["repo"].removeprefix("https://github.com/")
    found = json.loads(run("gh", "repo", "view", repo, "--json", "isPrivate,isArchived", check=f"GitHub has no repo at {repo}. Create it and push"))
    if found["isPrivate"]:
        raise Stop(f"{repo} is private. People need to be able to read what they install.")
    if subprocess.run(["gh", "api", f"repos/{repo}/commits/{commit}", "--silent"], capture_output=True).returncode:
        raise Stop(f"Your last commit is not on GitHub yet. Push it to {repo} first.")
    return commit


def promise(promises: tuple[str, ...] = PROMISES) -> None:
    if not sys.stdin.isatty():
        raise Stop("Run ryostore submit in a terminal; it asks you three questions.")
    for line in promises:
        if input(f"  {line} [y/N] ").strip().lower() not in {"y", "yes"}:
            raise Stop("Nothing was sent.")


def github_login() -> str:
    """The person's GitHub name. Signs them in first when they are at a terminal."""
    if not shutil.which("gh"):
        raise Stop("This needs GitHub's own command, gh. It comes with Ryoku; install the github-cli package (gh on Fedora) to get it back.")
    if subprocess.run(["gh", "auth", "status", "--hostname", "github.com"], capture_output=True).returncode:
        if not sys.stdin.isatty():
            raise Stop("Sign in to GitHub first. Open a terminal and run: gh auth login --web")
        print("\nYou are not signed in to GitHub yet, so that comes first.\n")
        if subprocess.run(["gh", "auth", "login", "--hostname", "github.com", "--git-protocol", "https", "--web"]).returncode:
            raise Stop("You are still not signed in to GitHub. Nothing was sent.")
    return run("gh", "api", "user", "-q", ".login", check="GitHub").strip()


def fetch_store(tree: Path, shelf: str, item_id: str) -> None:
    """The newest list and this one folder. The Store itself is large."""
    run("git", "clone", "-q", "--depth", "1", "--branch", BRANCH, "--filter=blob:none", "--sparse", f"https://github.com/{STORE}.git", str(tree), check="Could not fetch the Store")
    run("git", "sparse-checkout", "set", "--no-cone", f"/{shelf}/registry.json", f"/{shelf}/{item_id}/", "/support.json", cwd=tree, check="Could not fetch the Store")


def push(tree: Path, login: str, shelf: str, item_id: str, row: dict[str, Any], branch: str, title: str) -> tuple[str, str]:
    """List the item, commit it and push it to the person's fork. Where its files are, and its open pull request."""
    registry = tree / shelf / "registry.json"
    rows = [other for other in read_json(registry).get(shelf, []) if other["id"] != item_id]
    write_json(registry, {"schema": 1, shelf: sorted([*rows, row], key=lambda other: other["id"])})
    links = tree / "support.json"
    if shelf == "subshells" and links.is_file():
        others = {key: value for key, value in read_json(links).get(shelf, {}).items() if key != item_id}
        link = tomllib.loads((tree / shelf / item_id / "item.toml").read_text(encoding="utf-8")).get("support")
        write_json(links, {"schema": 1, shelf: others | ({item_id: link} if link else {})})
    run("git", "checkout", "-q", "-b", branch, cwd=tree, check="Could not make a branch")
    run("git", "add", "-A", "-f", "--", f"{shelf}/{item_id}", f"{shelf}/registry.json", *(["support.json"] if links.is_file() else []), cwd=tree, check="Could not add your files")
    if not run("git", "status", "--porcelain", cwd=tree):
        raise Stop("The Store already has exactly this.")
    # GitHub's own address for the account, so nobody's real one ends up in the Store's history
    who = json.loads(run("gh", "api", "user", check="GitHub"))
    run("git", "-c", f"user.name={login}", "-c", f"user.email={who['id']}+{login}@users.noreply.github.com", "commit", "-q", "-m", title, cwd=tree, check="Could not commit")
    head = run("git", "rev-parse", "HEAD", cwd=tree).strip()
    run("gh", "repo", "fork", STORE, "--clone=false", check="Could not fork the Store")
    fork = f"{login}/{STORE.split('/')[1]}"
    run("git", "-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential", "push", "-q", "-f", f"https://github.com/{fork}.git", f"HEAD:refs/heads/{branch}", cwd=tree, check="Could not push to your fork")
    number = run("gh", "pr", "list", "-R", STORE, "--author", login, "--head", branch, "--state", "open", "--json", "number", "-q", ".[0].number").strip()
    return f"https://raw.githubusercontent.com/{fork}/{head}/{shelf}/{item_id}", number


def update_pull_request(number: str, title: str, body: Path) -> str:
    run("gh", "pr", "edit", number, "-R", STORE, "--base", BRANCH, "--title", title, "--body-file", str(body), check="Could not update your pull request")
    return f"https://github.com/{STORE}/pull/{number}"


def submit(checked: Checked) -> None:
    record = read_json(record_path(checked.id))
    if checked.broken or checked.todo:
        raise Stop("Finish the list above first.")
    if checked.in_store:
        raise Stop(f"{checked.metadata.get('name', checked.id)} has no repo of its own: change it in a pull request to the Store, not with ryostore submit.")
    if not record.get("passed") or record.get("print") != checked.print:
        raise Stop(f"This version has not been used on this machine yet. Run ryostore test {quoted(checked.folder)}, use it, then add --done.")
    login = github_login()
    commit = pushed_commit(checked)
    promise()
    branch = f"ryoku-{checked.kind}-{checked.id}"
    title = f"[ryoku-{checked.kind}] {checked.metadata['name']} {checked.row['version']}"
    with tempfile.TemporaryDirectory() as temporary:
        tree = Path(temporary) / "store"
        fetch_store(tree, "subshells", checked.id)
        target = tree / "subshells" / checked.id
        shutil.rmtree(target, ignore_errors=True)
        shutil.copytree(checked.item, target)
        images, number = push(tree, login, "subshells", checked.id, checked.row, branch, title)
        body = Path(temporary) / "body.md"
        body.write_text(pull_request_body(checked, commit, record, images), encoding="utf-8")
        if number:
            link = update_pull_request(number, title, body)
        else:
            link = run("gh", "pr", "create", "-R", STORE, "--base", BRANCH, "--head", f"{login}:{branch}", "--title", title, "--body-file", str(body), check="Could not open the pull request").strip()
    print(f"\n  {link}\n\nThe checks run on their own. If one fails you have a week to fix it: change your repo,\ntest again, and run ryostore submit again. A review can take a while.\n\nOnce it is accepted, people on Ryoku's unstable channel get it first. It reaches everyone\nwhen the Store's next batch moves to stable.\n")


# ---------------------------------------------------------------- rices

def rices_home() -> Path:
    return home("XDG_CONFIG_HOME", ".config") / "ryoku/rices"


def rice_folder(value: str) -> Path | None:
    """The saved rice a person means, by its name or its folder."""
    return next((folder for folder in (Path(value).expanduser(), rices_home() / value) if (folder / "rice.json").is_file()), None)


def to_webp(source: Path, target: Path, quality: int, *resize: str) -> None:
    tool = shutil.which("magick") or shutil.which("convert")
    if tool is None:
        raise Stop("This needs ImageMagick: install the imagemagick package.")
    target.parent.mkdir(parents=True, exist_ok=True)
    run(tool, str(source), "-auto-orient", "-strip", *resize, "-quality", str(quality), str(target), check=f"Could not read {source.name}")


def next_version(version: str) -> str:
    major, minor, _ = (int(part) for part in version.split("."))
    return f"{major}.{minor + 1}.0"


def pack_rice(source: Path, target: Path, about: dict[str, str], desktop: Path, pictures: list[Path]) -> list[str]:
    """Write the Store's copy of a saved rice. Returns what stayed behind."""
    rice = read_json(source / "rice.json")
    if not all(isinstance(rice.get(key), dict) for key in ("look", "assets", "color")):
        raise Stop(f"{source.name} is not a rice saved by Ryoku.")
    me = [re.escape(word) for word in {os.environ.get("USER", ""), os.uname().nodename} if len(word) > 2]
    look, left = rices.clean(rice["look"], re.compile(rf"\b(?:{'|'.join(me)})\b", re.IGNORECASE) if me else None)
    left += [f"layers.{name}" for name in rice.get("layers", {})]
    rice = {key: rice[key] for key in rices.RICE_KEYS if key in rice} | {"slug": about["id"], "name": about["name"], "author": about["author"], "blurb": about["summary"], "look": look}
    named = rice["assets"]
    readout = named.get("fastfetchStyle", "")
    if readout and (not (source / readout).is_file() or rices.RUNS_COMMANDS.search((source / readout).read_text(encoding="utf-8", errors="replace"))):
        del named["fastfetchStyle"]
        left.append("fastfetch.jsonc, which runs commands")
    for key in ("hero", "fastfetch"):
        if named.get(key) and Path(named[key]).suffix.lower() not in rices.MEDIA:
            left.append(named.pop(key))
    shutil.rmtree(target, ignore_errors=True)
    target.mkdir(parents=True)
    for name in sorted(rices.assets(rice)):
        if not rices.ASSET_PATTERN.fullmatch(name) or not (source / name).is_file():
            raise Stop(f"The rice is missing {name}. Save it again in Ryogami, then submit it.")
        shutil.copyfile(source / name, target / name)
    wall = named.get("wallpaper", "")
    if wall and Path(wall).suffix.lower() not in rices.VIDEO and (target / wall).stat().st_size > 8 << 20:
        (target / wall).unlink()
        named["wallpaper"] = Path(wall).stem + ".webp"
        to_webp(source / wall, target / named["wallpaper"], 92)
    to_webp(desktop, target / "preview.webp", 90, "-resize", "2560x2560>")
    for number, picture in enumerate(pictures, start=1):
        to_webp(picture, target / f"screenshots/{number}.webp", 90, "-resize", "2560x2560>")
    (target / "rice.json").write_bytes(json_bytes(rice))
    (target / "item.toml").write_text("".join(f"{field} = {json.dumps(about[field], ensure_ascii=False)}\n" for field in rices.FIELDS), encoding="utf-8")
    return left


def rice_colours(source: Path) -> tuple[str, str]:
    palette = read_json(source / "palette.json") or read_json(home("XDG_CACHE_HOME", ".cache") / "ryoku/colors.json")
    return tuple(value if re.fullmatch(r"#[0-9A-Fa-f]{6}", value := str(palette.get(key, ""))) else fallback for key, fallback in (("primary", "#7aa2f7"), ("surface", "#101010")))


def rice_body(about: dict[str, str], rice: dict[str, Any], pictures: list[str], images: str) -> str:
    compositor = re.search(r"(?m)^Provider:\s*(\S+)", run("ryoku", "wm", "status")) if shutil.which("ryoku") else None
    return "\n".join([
        "## Classification", "community", "",
        "## What it looks like", about["description"], "",
        "## Previews", *(f"![{Path(name).stem}]({images}/{name})" for name in ["preview.webp", *pictures]), "",
        "## Wallpaper", about["wallpaper"], "",
        "## What it changes", rices.touches(rice), "",
        "## Tested", f"Ryoku: {about['ryoku']}", f"Machine: {compositor[1] if compositor else 'Ryoku'}",
        "Result: It is on this machine, and the pictures were taken there.", "",
        "## Promises", *(f"- [x] {promise}" for promise in RICE_PROMISES), "",
        "## Content declaration", "Adult content: no", "Extreme hate content: none", "",
    ])


def form_link(login: str, branch: str, title: str, body: str) -> str:
    """GitHub's new pull request page, filled in. The person reads it and presses the button."""
    query = urlencode({"expand": "1", "title": title, "body": body})
    return f"https://github.com/{STORE}/compare/{BRANCH}...{login}:{STORE.split('/')[1]}:{branch}?{query}"


def ask(question: str, given: str) -> str:
    if given.strip() or not sys.stdin.isatty():
        return given.strip()
    return input(f"  {question}\n  > ").strip()


def empty_desktop(slug: str) -> Path:
    return Path(run("ryoku-hub", "rice", "picture", "--empty", slug, check="Could not take the picture of your empty desktop").strip())


def submit_rice(source: Path, args: argparse.Namespace) -> None:
    slug = re.sub(r"[^a-z0-9]+", "-", source.resolve().name.lower()).strip("-")
    saved = read_json(source / "rice.json")
    name = str(saved.get("name") or slug).strip()
    print(f"\n{name}\n")
    login = github_login()
    about_text = ask("What does it look like? Two or three sentences.", args.about)
    credit = ask("Who made the wallpaper, and where is it from?", args.wallpaper)
    pictures = args.picture or [Path(line).expanduser() for line in ask("Your pictures, one to three, separated by commas:", "").split(",") if line.strip()]
    missing = next((picture for picture in pictures if not picture.is_file()), None)
    if missing:
        raise Stop(f"There is no picture at {missing}.")
    if not args.yes:
        promise(RICE_PROMISES)
    accent, surface = rice_colours(source)
    summary = re.split(r"(?<=[.!?])\s", about_text)[0][:120]
    with tempfile.TemporaryDirectory() as temporary:
        tree = Path(temporary) / "store"
        fetch_store(tree, "rices", slug)
        row = next((row for row in read_json(tree / "rices/registry.json").get("rices", []) if row["id"] == slug), {})
        if row and row["upstream"].casefold() != f"https://github.com/{login}".casefold():
            raise Stop(f"The Store already has a rice called {row['name']}, by {row['author']}. Save yours under another name.")
        about = {
            "id": slug, "name": name, "version": next_version(row["version"]) if row else "1.0.0", "summary": summary, "description": about_text,
            "author": login, "github": login, "wallpaper": credit, "accent": accent, "surface": surface, "ryoku": ryoku_version() or "2.0",
        }
        item = tree / "rices" / slug
        left = pack_rice(source, item, about, args.desktop or empty_desktop(slug), pictures)
        try:
            built = rices.build_rice(item)
        except rices.RiceError as error:
            raise Stop("\n".join(line.replace(f"rices/{slug}/", "").replace("item.toml: ", "") for line in str(error).splitlines())) from error
        (item / "manifest.json").write_bytes(built.manifest_bytes)
        say("ok", "nothing in it runs, and nothing in it says who or where you are")
        if left:
            say("ok", f"left out {len(left)} private or machine settings: {', '.join(left[:6])}{' and more' if len(left) > 6 else ''}")
        branch, title = f"ryoku-rice-{slug}", f"[ryoku-rice] {name} {about['version']}"
        images, number = push(tree, login, "rices", slug, built.registry_entry, branch, title)
        text = rice_body(about, read_json(item / "rice.json"), built.registry_entry["screenshots"], images)
        if number:
            body = Path(temporary) / "body.md"
            body.write_text(text, encoding="utf-8")
            link = update_pull_request(number, title, body)
        else:
            link = form_link(login, branch, title, text)
    print(f"\n  {link}\n\n{'Your pull request is up to date.' if number else 'Read it over on GitHub, then press Create pull request.'}\n")
    if not args.no_browser and shutil.which("xdg-open"):
        subprocess.Popen(["xdg-open", link], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)


def main(arguments: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="ryostore", description=__doc__.split(". ")[0] + ".")
    commands = parser.add_subparsers(dest="command", required=True)
    make = commands.add_parser("new", help="Start a new addition in its own folder")
    make.add_argument("kind", help=", ".join(STARTERS))
    make.add_argument("name")
    make.add_argument("--in", dest="where", type=Path, default=Path.cwd(), help="folder to make it in; default: here")
    test = commands.add_parser("test", help="Check a folder and put it on this machine")
    test.add_argument("folder", type=Path, nargs="?", default=Path.cwd())
    mode = test.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true", help="only check; change nothing on this machine")
    mode.add_argument("--done", action="store_true", help="you have used it: read the shell's log, take it off again and remember the result")
    mode.add_argument("--remove", action="store_true", help="take it off this machine")
    send = commands.add_parser("submit", help="Open or update the pull request, for an addition or one of your rices")
    send.add_argument("folder", type=Path, nargs="?", default=Path.cwd(), help="the addition's folder, or the name of a saved rice")
    look = send.add_argument_group("rices", "left out, they are asked for")
    look.add_argument("--about", default="", help="what it looks like")
    look.add_argument("--wallpaper", default="", help="who made the wallpaper and where it is from")
    look.add_argument("--picture", type=Path, action="append", default=[], help="a picture of it in use; one to three")
    look.add_argument("--desktop", type=Path, help="a picture of the empty desktop; taken for you when left out")
    look.add_argument("--yes", action="store_true", help="you made it, may share it and will keep it working")
    look.add_argument("--no-browser", action="store_true", help="only print the link")
    args = parser.parse_args(arguments)
    try:
        if args.command == "new":
            target = new(args.kind, args.name, args.where.expanduser().resolve())
            print(f"\n{target}\n\nIt already works, so you can start by putting it on this machine:\n\n  ryostore test {quoted(target)}\n")
            return 0
        if args.command == "submit" and (saved := rice_folder(str(args.folder))):
            submit_rice(saved, args)
            return 0
        folder, metadata = folder_item(args.folder)
        if args.command == "test" and args.remove:
            remove(metadata["id"])
            print(f"{metadata.get('name', metadata['id'])} is off this machine.")
            return 0
        with tempfile.TemporaryDirectory() as temporary:
            checked = Checked(folder, metadata, Path(temporary))
            checked.report()
            if checked.broken:
                return 1
            if args.command == "submit":
                submit(checked)
            elif args.check:
                return 1 if checked.todo else 0
            elif args.done:
                done(checked)
            else:
                install(checked)
        return 0
    except Stop as error:
        sys.stdout.flush()
        print(f"\n{error}", file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
