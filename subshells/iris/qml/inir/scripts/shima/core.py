#!/usr/bin/env python3
"""Shared plumbing: paths, processes, output, private files, parent-death."""
from __future__ import annotations

import ctypes
import json
import os
from pathlib import Path
import signal
import stat
import subprocess
import sys
import tempfile

SCRIPTS = Path(os.path.realpath(__file__)).parent.parent
PYTHON = sys.executable or "python3"


def env(name: str, default: str = "") -> str:
    value = os.environ.get(name)
    return value if value else default


def home() -> str:
    return env("HOME") or str(Path.home())


def config_dir() -> str:
    return env("XDG_CONFIG_HOME") or f"{home()}/.config"


def data_dir() -> str:
    return env("XDG_DATA_HOME") or f"{home()}/.local/share"


def state_dir() -> str:
    return env("XDG_STATE_HOME") or f"{home()}/.local/state"


def cache_dir() -> str:
    return env("XDG_CACHE_HOME") or f"{home()}/.cache"


def runtime_dir() -> str:
    # own_private_dir checks the fallback: /tmp is everyone's.
    return env("XDG_RUNTIME_DIR") or f"{tempfile.gettempdir()}/shima-{os.getuid()}"


def say(data: str = "") -> None:
    sys.stdout.write(data + "\n")
    sys.stdout.flush()


def dump(value) -> None:
    say(json.dumps(value, ensure_ascii=False, separators=(",", ":")))


def fail(message: str, code: int = 1) -> int:
    sys.stderr.write(f"{message}\n")
    sys.stderr.flush()
    return code


def missing(program: str, hint: str = "") -> int:
    """A missing external program is an answer the caller can show, not a traceback."""
    line = f"{program} is not installed"
    return fail(f"{line}: {hint}" if hint else line, 127)


def run(argv, stdin: bytes | None = None, cwd: str = "", env_map: dict | None = None,
        timeout: float | None = None):
    """Run one argv list and return (code, stdout, stderr). Never a shell string."""
    try:
        done = subprocess.run(list(argv), input=stdin, capture_output=True,
                              cwd=cwd or None, env=dict(os.environ if env_map is None else env_map),
                              timeout=timeout)
    except FileNotFoundError:
        raise MissingProgram(argv[0])
    except subprocess.TimeoutExpired:
        return 124, b"", b"timed out\n"
    return done.returncode, done.stdout, done.stderr


def text(argv, **kwargs) -> tuple[int, str, str]:
    code, out, err = run(argv, **kwargs)
    return code, out.decode("utf-8", "replace"), err.decode("utf-8", "replace")


class MissingProgram(Exception):
    def __init__(self, program: str):
        super().__init__(program)
        self.program = program


def follow(argv, env_map: dict | None = None, cwd: str = "") -> int:
    """Become this program: its exit code, signals and pipes are then the caller's own."""
    if cwd:
        try:
            os.chdir(cwd)
        except OSError:
            pass
    sys.stdout.flush()
    sys.stderr.flush()
    # Python ignores these two, and exec would hand that on to the program.
    signal.signal(signal.SIGPIPE, signal.SIG_DFL)
    signal.signal(signal.SIGXFSZ, signal.SIG_DFL)
    try:
        os.execvpe(argv[0], list(argv), dict(os.environ if env_map is None else env_map))
    except FileNotFoundError:
        return missing(argv[0])
    except OSError as error:
        return fail(f"helper launch: {error.strerror or error}", 126)


def feed(argv, data: bytes) -> int:
    """Hand data to a program that forks and stays (wl-copy): captured pipes would never close."""
    try:
        return subprocess.run(list(argv), input=data, stdout=subprocess.DEVNULL,
                              stderr=subprocess.DEVNULL, timeout=30).returncode
    except FileNotFoundError:
        raise MissingProgram(argv[0])
    except subprocess.TimeoutExpired:
        return 124


def spawn(argv) -> int:
    """Run one program on our own stdin and stdout and come back with its exit code."""
    try:
        return subprocess.run(list(argv)).returncode
    except FileNotFoundError:
        return missing(argv[0])


def pdeathsig(signum: int = int(signal.SIGTERM)) -> bool:
    """Ask Linux to send us signum once our parent is gone. It survives exec."""
    try:
        return ctypes.CDLL(None, use_errno=True).prctl(1, int(signum), 0, 0, 0) == 0
    except (OSError, AttributeError):
        return False


def die_with_parent() -> bool:
    """For verbs the shell keeps running. False when the parent is already gone."""
    parent = os.getppid()
    return pdeathsig() and os.getppid() == parent


def supervise(argv, env_map: dict | None = None) -> int:
    """Run one program we have to clean up after: SIGTERM, SIGHUP and a dead parent end it too."""
    child = None
    stopped = []

    def stop(signum, frame):
        stopped.append(signum)
        if child is not None and child.poll() is None:
            child.terminate()

    for number in (signal.SIGTERM, signal.SIGHUP, signal.SIGINT):
        signal.signal(number, stop)
    die_with_parent()
    try:
        child = subprocess.Popen(list(argv), env=env_map, preexec_fn=pdeathsig)
    except FileNotFoundError:
        return missing(argv[0])
    except OSError as error:
        return fail(f"helper launch: {error.strerror or error}", 126)
    while True:
        try:
            code = child.wait(timeout=0.2)
            break
        except subprocess.TimeoutExpired:
            if stopped:
                try:
                    code = child.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    child.kill()
                    code = child.wait()
                break
    if stopped:
        return 128 + stopped[0]
    return code if code >= 0 else 128 - code


def private_dir(path) -> Path:
    """Make a directory, private when it is new. An existing one is left as it is."""
    target = Path(path)
    target.mkdir(mode=0o700, parents=True, exist_ok=True)
    return target


def own_private_dir(path) -> Path:
    """A directory that only ever holds our own private files: ours, 0700, no symlink."""
    target = private_dir(path)
    info = target.lstat()
    if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid():
        raise OSError(f"not a private directory: {target.name}")
    target.chmod(0o700)
    return target


def private_temp(prefix: str = "shima-") -> Path:
    root = own_private_dir(Path(runtime_dir()) / "shima")
    return Path(tempfile.mkdtemp(prefix=prefix, dir=str(root)))


def write_private(path, data: bytes, mode: int = 0o600) -> None:
    """Write a private sibling and rename, so the file is never world readable or half written."""
    target = Path(path)
    if target.is_symlink():
        raise OSError(f"refusing a symlink: {target.name}")
    private_dir(target.parent)
    handle, stage = tempfile.mkstemp(dir=str(target.parent), prefix=".shima-")
    try:
        with os.fdopen(handle, "wb") as out:
            out.write(data)
        os.chmod(stage, mode)
        os.replace(stage, str(target))
    except BaseException:
        Path(stage).unlink(missing_ok=True)
        raise
