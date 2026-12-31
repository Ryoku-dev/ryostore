#!/usr/bin/env python3
"""Ryoku: builds the music player's backend on this computer, only when the reader asks.

Upstream downloads a ready-made bundle. Nothing compiled is fetched from them here: their Kotlin
sources beside this script are built with a pinned Gradle (checked by sha256) whose libraries are
locked in kotlin/gradle/verification-metadata.xml, and the Python packages come from
requirements.txt with --require-hashes. Everything goes into community-parts/<item>/music, which outlives a
Store update and is deleted with the item. Nothing is written to ~/.gradle or ~/.m2, and no daemon stays
behind.

  build_backend.py          build the player
  build_backend.py home     the Java to run a finished build with, or the event that asks for one (exit 3)
  build_backend.py sign-in  the sign-in window, adding its packages the first time
"""
import hashlib
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

GRADLE = "9.9.0"
GRADLE_SHA256 = "0b00b0ffe07c4d4789c12d4935a44a7057d55774b7540bd4a3f76f336deb177a"
HERE = Path(__file__).resolve().parent
DATA = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share",
            "ryoku/community-parts/ii-p3drovfx/music")


def emit(state, percent=0, reason=""):
    print(json.dumps({"event": "backendSetup", "state": state, "percent": percent, "reason": reason}), flush=True)


def sources():
    kotlin = HERE / "kotlin"
    files = [p for p in kotlin.rglob("*") if p.is_file() and not {"build", ".gradle", ".kotlin"} & set(p.parts)]
    return sorted(files) + [HERE / "requirements.txt"]


def stamp():
    digest = hashlib.sha256()
    for path in sources():
        digest.update(f"{path.relative_to(HERE)}\0".encode() + path.read_bytes())
    return digest.hexdigest()[:16]


def java_home():
    """A JDK 21 or newer (it needs the compiler too), or None."""
    found = [os.environ.get("JAVA_HOME", "")]
    if javac := shutil.which("javac"):
        found.append(str(Path(javac).resolve().parents[1]))
    found += sorted(map(str, Path("/usr/lib/jvm").glob("*")), reverse=True)
    for home in filter(None, found):
        javac = Path(home, "bin/javac")
        if javac.is_file():
            out = subprocess.run([javac, "-version"], capture_output=True, text=True).stdout
            if (m := re.match(r"javac (\d+)", out)) and int(m[1]) >= 21:
                return home
    return None


def missing():
    """Java builds and runs the player, yt-dlp needs Node.js to read YouTube's addresses, mpv plays."""
    return not java_home() or not shutil.which("node") or not shutil.which("mpv")


def run(cmd, log, **kwargs):
    """A step in its own process group, so closing the app stops all of it."""
    child = subprocess.Popen(cmd, stdin=subprocess.DEVNULL, stdout=log, stderr=log, start_new_session=True, **kwargs)

    def stop(*_):
        os.killpg(child.pid, signal.SIGTERM)
        sys.exit(1)

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGHUP, stop)
    if child.wait():
        raise RuntimeError(f"{Path(cmd[0]).name} failed")


def fetch_gradle():
    archive = DATA / "gradle.zip"
    with urllib.request.urlopen(f"https://services.gradle.org/distributions/gradle-{GRADLE}-bin.zip", timeout=60) as r, \
            open(archive, "wb") as out:
        total, done, shown = int(r.headers.get("Content-Length") or 0), 0, -1
        while block := r.read(1 << 16):
            out.write(block)
            done += len(block)
            if total and done * 100 // total != shown:
                shown = done * 100 // total
                emit("downloading", shown)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != GRADLE_SHA256:
        raise ValueError("corrupted")
    with zipfile.ZipFile(archive) as z:
        z.extractall(DATA)
    archive.unlink()


def pip_install(lock, log):
    venv = DATA / "venv"
    if not (venv / "bin/python").exists():
        run([sys.executable, "-m", "venv", str(venv)], log)
    run([str(venv / "bin/python"), "-m", "pip", "install", "--disable-pip-version-check", "--no-input",
         "--no-cache-dir", "--only-binary=:all:", "--require-hashes", "-r", str(HERE / lock)], log)


def build(log):
    home = java_home()
    if missing():
        emit("needed", reason="java")
        return 1
    emit("downloading")
    for leftover in ("src", "gradle-home", "lib", f"gradle-{GRADLE}"):
        shutil.rmtree(DATA / leftover, ignore_errors=True)
    fetch_gradle()
    emit("building")
    shutil.copytree(HERE / "kotlin", DATA / "src", ignore=shutil.ignore_patterns("build", ".gradle", ".kotlin"))
    env = dict(os.environ, JAVA_HOME=home, GRADLE_USER_HOME=str(DATA / "gradle-home"),
               JAVA_TOOL_OPTIONS=f"-Duser.home={DATA / 'home'}")
    run(["sh", str(DATA / f"gradle-{GRADLE}/bin/gradle"), "--no-daemon", "--console=plain",
         "-Pkotlin.compiler.execution.strategy=in-process", "-p", str(DATA / "src"), "installDist"], log, env=env)
    pip_install("requirements.txt", log)
    shutil.copytree(DATA / "src/build/install/ii-music/lib", DATA / "lib")
    # the build's own 500 MB is not needed again: a changed source builds from nothing
    for spent in ("src", "gradle-home", "home", f"gradle-{GRADLE}"):
        shutil.rmtree(DATA / spent, ignore_errors=True)
    (DATA / "java").write_text(home + "\n")
    (DATA / "stamp").write_text(stamp() + "\n")
    return 0


def built_with():
    """The Java of a finished build of exactly these sources, or None."""
    try:
        home = (DATA / "java").read_text().strip()
        if (DATA / "stamp").read_text().strip() == stamp() and Path(home, "bin/java").is_file():
            return home
    except OSError:
        pass
    return None


def main(what="build"):
    if what == "home":
        if (home := built_with()) and shutil.which("node") and shutil.which("mpv"):
            print(home)
            return 0
        emit("needed", reason="java" if missing() else "")
        return 3
    os.umask(0o077)
    DATA.mkdir(parents=True, exist_ok=True)
    with open(DATA / "build.log", "w", encoding="utf-8") as log:
        try:
            if what == "sign-in":
                python = str(DATA / "venv/bin/python")
                if subprocess.run([python, "-c", "import PySide6"], capture_output=True).returncode:
                    pip_install("web-login.txt", log)
                return subprocess.call([python, str(HERE / "web-login.py")])
            else:
                code = build(log)
        except ValueError:
            emit("failed", reason="corrupted")
            return 1
        except OSError:
            emit("failed", reason="offline")
            return 1
        except RuntimeError:
            emit("failed", reason="build_failed")
            return 1
    if code == 0:
        emit("ready")
    return code


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:2]))
