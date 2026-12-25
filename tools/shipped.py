#!/usr/bin/env python3
"""Measure what a fresh Ryoku install has, and write tools/shipped.json.

Run it when Ryoku's dependencies change:

    python3 tools/shipped.py --ryoku ../../desktop/ryoku/unstable-dev --port ../../desktop/Ryoku-on-NixOS

It reads the live package indexes of Arch, Fedora and Void, follows the hard dependencies of
`ryoku-desktop` on each, and keeps only what all of them install. Optional packages never
count: they are what a developer's PC has and a new user's does not. The indexes are about
300 MB and stay in --cache."""
from __future__ import annotations

import argparse
from collections import defaultdict
from collections.abc import Iterable
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
import json
from pathlib import Path
import plistlib
import re
import subprocess
import tarfile
import xml.etree.ElementTree as ElementTree


OUTPUT = Path(__file__).resolve().parent / "shipped.json"
ARCH = "https://geo.mirror.pkgbuild.com/{repo}/os/x86_64/{repo}.files.tar.gz"
FEDORA = "https://dl.fedoraproject.org/pub/fedora/linux/{tree}/{version}/Everything/x86_64/{sub}"
FEDORA_VERSIONS = ("44", "45")
VOID = "https://repo-default.voidlinux.org/current/"
# The NixOS port lists its QML packages by hand: Arch name -> the name it uses there.
NIXOS = {
    "qt6-declarative": "qt6.qtdeclarative", "qt6-multimedia": "qt6.qtmultimedia", "qt6-quick3d": "qt6.qtquick3d",
    "qt6-wayland": "qt6.qtwayland", "qt6-5compat": "qt6.qt5compat", "kirigami": "kdePackages.kirigami.unwrapped",
    "syntax-highlighting": "kdePackages.syntax-highlighting",
}
_QML = re.compile(r"/?usr/lib(?:64)?/qt6/qml/(.+)/qmldir")
_BIN = re.compile(r"/?usr/s?bin/([^/]+)")
_PYTHON = re.compile(r"/?usr/lib(?:64)?/python3\.\d+/site-packages/([A-Za-z_]\w*)(?:/__init__\.py|\.py|\.(?:cpython|abi3)\S*\.so)")


class Distro:
    """One distro's packages: names to hard dependencies, and who provides what."""

    def __init__(self, own: dict[str, list[str]]) -> None:
        self.needs = dict(own)
        self.providers: dict[str, set[str]] = defaultdict(set)

    def closure(self) -> set[str]:
        seen: set[str] = set()
        pending = ["ryoku-desktop"]
        while pending:
            wanted = pending.pop()
            name = wanted
            if wanted not in self.needs:
                options = self.providers.get(wanted, set())
                if not options or options & seen:
                    continue
                name = min(options, key=lambda option: (len(option), option))
            if name not in seen:
                seen.add(name)
                pending.extend(self.needs[name])
        return seen


def fetch(url: str, path: Path) -> Path:
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        part = path.with_name(path.name + ".part")
        subprocess.run(["curl", "-sfL", "--retry", "3", "-o", str(part), url], check=True)
        part.rename(path)
    return path


def bare(requirement: str) -> str:
    return re.split(r"[<>=]", requirement)[0]


def sourced(recipe: Path, variable: str) -> list[str]:
    script = f'cd "$(dirname "$1")" && source "$1" >/dev/null 2>&1; printf "%s\\n" "${{{variable}[@]}}"'
    return subprocess.run(["bash", "-c", script, "_", str(recipe)], capture_output=True, text=True, check=False).stdout.split()


def recipe_programs(recipes: Iterable[Path], own: dict[str, list[str]]) -> set[str]:
    """What Ryoku's own packages install is in their recipes, not in an index. A package they
    name counts as a program too: `hypridle` comes from Ryoku's repository on Fedora."""
    found = set(re.findall(r"(?:usr/bin|%\{_bindir\})/([\w.-]+)", "\n".join(path.read_text() for path in recipes)))
    return found.union(*own.values())


def sort_files(names: Iterable[str], modules: dict[str, str], programs: set[str], python: set[str], package: str) -> None:
    for name in names:
        if match := _QML.fullmatch(name):
            modules[match.group(1).replace("/", ".")] = package
        elif match := _BIN.fullmatch(name):
            programs.add(match.group(1))
        elif match := _PYTHON.fullmatch(name):
            python.add(match.group(1))


def arch(ryoku: Path, cache: Path) -> tuple[dict[str, str], set[str], set[str]]:
    recipes = sorted((ryoku / "release/packages").glob("*/PKGBUILD"))
    own = {path.parent.name: [bare(name) for name in sourced(path, "depends")] for path in recipes}
    distro = Distro(own)
    files: dict[str, list[str]] = {}
    for repo in ("core", "extra"):
        with tarfile.open(fetch(ARCH.format(repo=repo), cache / f"{repo}.files.tar.gz")) as archive:
            for member in archive:
                if not member.isfile():
                    continue
                text = archive.extractfile(member).read().decode()  # type: ignore[union-attr]
                folder, _, kind = member.name.partition("/")
                if kind == "files":
                    files[folder.rsplit("-", 2)[0]] = text.splitlines()[1:]
                elif kind == "desc":
                    fields = {key: value.split("\n") for key, value in re.findall(r"%(\w+)%\n((?:.+\n?)*)", text)}
                    name = fields["NAME"][0]
                    distro.needs.setdefault(name, [bare(entry) for entry in fields.get("DEPENDS", []) if entry])
                    for entry in fields.get("PROVIDES", []):
                        if entry:
                            distro.providers[bare(entry)].add(name)
    found: tuple[dict[str, str], set[str], set[str]] = ({}, recipe_programs(recipes, {}), set())
    for name in distro.closure():
        sort_files(files.get(name, []), *found, name)
    return found


def fedora(version: str, ryoku: Path, cache: Path) -> tuple[dict[str, str], set[str], set[str]]:
    common, rpm, lists = ("{http://linux.duke.edu/metadata/%s}" % name for name in ("common", "rpm", "filelists"))
    recipes = sorted((ryoku / "fedora/packages/rpm").glob("*.spec"))
    own = {}
    for path in recipes:
        text = path.read_text()
        name = re.search(r"(?m)^Name:\s*(\S+)", text).group(1)  # type: ignore[union-attr]
        own[name] = [entry.strip("(").split()[0].replace("%{?_isa}", "(x86-64)")
                     for entry in re.findall(r"(?m)^Requires:\s*(.+)$", text)]
    distro = Distro(own)

    def packages(kind: str, tag: str):
        for tree, sub in (("releases", "os/"), ("updates", "")):
            base = FEDORA.format(tree=tree, version=version, sub=sub)
            index = fetch(base + "repodata/repomd.xml", cache / f"f{version}-{tree}.xml").read_text()
            href = re.search(rf'<data type="{kind}">.*?href="([^"]+)"', index, re.DOTALL).group(1)  # type: ignore[union-attr]
            path = fetch(base + href, cache / f"f{version}-{tree}-{kind}{Path(href).suffix}")
            stream = subprocess.Popen(["zstdcat" if path.suffix == ".zst" else "zcat", str(path)], stdout=subprocess.PIPE)
            for _, element in ElementTree.iterparse(stream.stdout):  # type: ignore[arg-type]
                if element.tag == tag:
                    yield element
                    element.clear()

    for package in packages("primary", common + "package"):
        if package.find(common + "arch").text not in ("x86_64", "noarch"):
            continue
        name = package.find(common + "name").text
        shape = package.find(common + "format")
        provided = [entry.get("name") for entry in shape.iterfind(f"{rpm}provides/{rpm}entry")]
        provided += [entry.text for entry in shape.iterfind(common + "file")]
        if name not in own:
            distro.needs[name] = [entry.get("name") for entry in shape.iterfind(f"{rpm}requires/{rpm}entry")]
        for entry in provided:
            distro.providers[entry].add(name)
    installed = distro.closure()
    found: tuple[dict[str, str], set[str], set[str]] = ({}, recipe_programs(recipes, own), set())
    for package in packages("filelists", lists + "package"):
        if package.get("name") in installed and package.get("arch") in ("x86_64", "noarch"):
            sort_files((entry.text or "" for entry in package.iterfind(lists + "file")), *found, package.get("name"))
    return found


def void(ryoku: Path, cache: Path) -> dict[str, str]:
    """QML modules only: Void's index has no file lists, so programs would mean downloading
    every package. The ones that can hold QML are few enough to fetch."""
    distro = Distro({path.parent.name: [re.sub(r"^virtual\?", "", bare(name)) for name in " ".join(sourced(path, "depends")).split()]
                     for path in (ryoku / "void/packages/srcpkgs").glob("*/template")})
    raw = fetch(VOID + "x86_64-repodata", cache / "void.repodata")
    index = plistlib.loads(subprocess.run(["tar", "--zstd", "-xOf", str(raw), "index.plist"], capture_output=True, check=True).stdout)

    def name_of(entry: str) -> str:
        return bare(entry) if re.search(r"[<>=]", entry) else re.sub(r"-[^-]+$", "", entry)

    for name, record in index.items():
        distro.needs.setdefault(name, [name_of(entry) for entry in record.get("run_depends", [])])
        for entry in record.get("provides", []):
            distro.providers[name_of(entry)].add(name)
    modules: dict[str, str] = {}
    names = [name for name in distro.closure() if name in index and re.search(r"qt6|kf6|kirigami|quickshell|qqc2|kde", name)]

    def listing(name: str) -> tuple[str, list[str]]:
        package = f"{index[name]['pkgver']}.{index[name]['architecture']}.xbps"
        path = fetch(VOID + package, cache / "void" / package)
        text = subprocess.run(["tar", "--zstd", "-tf", str(path)], capture_output=True, text=True, check=True).stdout
        return name, [line.removeprefix(".") for line in text.splitlines()]

    with ThreadPoolExecutor(6) as pool:
        for name, names_in in pool.map(listing, names):
            sort_files(names_in, modules, set(), set(), name)
    return modules


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])  # type: ignore[union-attr]
    parser.add_argument("--ryoku", type=Path, required=True, help="a checkout of the desktop")
    parser.add_argument("--port", type=Path, required=True, help="a checkout of Ryoku-on-NixOS")
    parser.add_argument("--cache", type=Path, default=Path("~/.cache/ryostore-shipped").expanduser())
    args = parser.parse_args()
    args.ryoku = args.ryoku.resolve()  # recipes are sourced from their own folder
    args.cache.mkdir(parents=True, exist_ok=True)

    with ProcessPoolExecutor() as pool:
        first = pool.submit(arch, args.ryoku, args.cache)
        others = [pool.submit(fedora, version, args.ryoku, args.cache) for version in FEDORA_VERSIONS]
        last = pool.submit(void, args.ryoku, args.cache)
        on_arch, programs, python = first.result()
        everywhere = set(on_arch) & set(last.result())
        for other in others:
            modules, version_programs, version_python = other.result()
            everywhere &= set(modules)
            programs &= version_programs
            python &= version_python
    port = (args.port / "nix/modules/ryoku.nix").read_text()
    listed = re.search(r"qtQmlPath = [^\[]*\[(.*?)\]", port, re.DOTALL)
    if listed is None:
        parser.error("the NixOS port no longer has a qtQmlPath list: update NIXOS and this check")
    in_port = {package for package, name in NIXOS.items() if name in listed.group(1)} | {"quickshell"}

    packages: dict[str, list[str]] = defaultdict(list)
    for module in sorted(everywhere):
        # an underscore part is a module's private half: nothing imports it by name
        if on_arch[module] in in_port and not any(part.startswith("_") for part in module.split(".")):
            packages[on_arch[module]].append(module)
    OUTPUT.write_text(json.dumps({
        "schema": 1, "source": "tools/shipped.py",
        "qmlModules": dict(sorted(packages.items())), "programs": " ".join(sorted(programs)), "python": " ".join(sorted(python)),
    }, indent=2) + "\n", encoding="utf-8")
    print(f"{sum(map(len, packages.values()))} QML modules, {len(programs)} programs and {len(python)} Python modules")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
