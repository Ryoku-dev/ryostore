"""Compile changed QML without executing it or requiring live shell imports."""

from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
import tempfile


# Where distributions keep Qt 6's QML compiler; NixOS links it into a profile's libexec.
# Not PATH: the qmlcachegen there is often Qt 5's, which cannot read these files.
DISTRO_COMPILERS = (
    "/usr/lib/qt6/qmlcachegen", "/usr/lib/qt6/libexec/qmlcachegen", "/usr/lib64/qt6/libexec/qmlcachegen",
    "/usr/libexec/qt6/qmlcachegen", "/run/current-system/sw/libexec/qmlcachegen", "~/.nix-profile/libexec/qmlcachegen",
)


def local_compiler() -> Path | None:
    """This machine's Qt 6 qmlcachegen: RYOSTORE_QMLCACHEGEN, then the usual places."""
    paths = (os.environ.get("RYOSTORE_QMLCACHEGEN"), *DISTRO_COMPILERS)
    return next((Path(path).expanduser() for path in paths if path and Path(path).expanduser().is_file()), None)


def compiler() -> Path | None:
    """CI pins PySide6's compiler, the shipped shell's grammar; a person's own Qt also works."""
    if os.environ.get("RYOSTORE_QMLCACHEGEN"):
        return local_compiler()
    try:
        import PySide6
    except ImportError:
        return local_compiler()
    pinned = Path(PySide6.__file__).parent / "Qt" / "libexec" / "qmlcachegen"
    return pinned if pinned.is_file() else local_compiler()


def main():
    found = compiler()
    if found is None:
        print("No qmlcachegen here: install PySide6-Essentials or Qt's declarative tools, or set RYOSTORE_QMLCACHEGEN", file=sys.stderr)
        return 1
    subprocess.run([found, "--version"], check=True)
    paths = [os.fsdecode(name) for name in sys.stdin.buffer.read().split(b"\0") if name]
    with tempfile.TemporaryDirectory() as tmp:
        def compile_file(path):
            with tempfile.TemporaryDirectory(dir=tmp) as work:
                output = Path(work) / "check.qmlc"
                result = subprocess.run([found, "--only-bytecode", "-o", output, "--", path])
                if result.returncode or not output.is_file() or not output.stat().st_size:
                    print(f"Could not compile {path}", file=sys.stderr)
                    return False
                return True

        with ThreadPoolExecutor(max_workers=4) as pool:
            passed = sum(pool.map(compile_file, paths))
    print(f"Compiled {passed} of {len(paths)} QML files")
    return int(passed != len(paths))


if __name__ == "__main__":
    sys.exit(main())
