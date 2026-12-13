"""Compile changed QML without executing it or requiring live shell imports."""

from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import PySide6


def main():
    compiler = Path(PySide6.__file__).parent / "Qt" / "libexec" / "qmlcachegen"
    subprocess.run([compiler, "--version"], check=True)
    paths = [os.fsdecode(name) for name in sys.stdin.buffer.read().split(b"\0") if name]
    with tempfile.TemporaryDirectory() as tmp:
        def compile_file(path):
            with tempfile.TemporaryDirectory(dir=tmp) as work:
                output = Path(work) / "check.qmlc"
                result = subprocess.run([compiler, "--only-bytecode", "-o", output, "--", path])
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
