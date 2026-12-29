from __future__ import annotations

import os
import subprocess
from pathlib import Path, PurePosixPath
import re
import stat

from .imports import DEAD, ImportGate


MAX_FILES = 8192
MAX_FILE_SIZE = 256 * 1024 * 1024
MAX_PRODUCT_SIZE = 512 * 1024 * 1024

_SCRIPT_EXTENSIONS = {".sh", ".bash", ".zsh"}
_TEXT_EXTENSIONS = {".qml", ".js", ".mjs", ".cjs", ".py"} | _SCRIPT_EXTENSIONS
_BINARY_MAGIC = (
    b"\x7fELF",
    b"MZ",
    b"\xfe\xed\xfa\xce",
    b"\xfe\xed\xfa\xcf",
    b"\xce\xfa\xed\xfe",
    b"\xcf\xfa\xed\xfe",
)
_SECRET_PATTERNS = (
    re.compile(r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |PGP |ENCRYPTED )?PRIVATE KEY-----"),
    re.compile(r"\b(?:AKIA|ASIA|AGPA|AIDA|AROA|ANPA|AIPA)[0-9A-Z]{16}\b"),
    re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{22,})\b"),
    re.compile(r"\bxox[baprs]-[0-9A-Za-z-]{10,}\b"),
    re.compile(r"\b(?:sk|rk)_live_[0-9A-Za-z]{20,}\b"),
    re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b"),
    re.compile(r"\bpypi-AgEIcHlwaS[0-9A-Za-z_-]{40,}\b"),
)
_PRIVILEGE = re.compile(r"(?:^|[;&|]\s*|\b(?:then|do)\s+)(?:sudo|doas|su|pkexec)(?:\s|$)")
_SHELL_SHEBANG = re.compile(rb"^#!\s*\S*(?:/|env\s+)(?:ba|z|da)?sh\b")


class SecurityError(ValueError):
    pass


def safe_relative(value: str) -> bool:
    if not value or value == "." or "\\" in value or "\x00" in value:
        return False
    path = PurePosixPath(value)
    return not path.is_absolute() and path.as_posix() == value and all(part not in ("", ".", "..") for part in path.parts)


def _ignored(item_dir: Path) -> tuple[str, ...]:
    """Paths git ignores under the item, relative to it; folders end in "/".

    A local build must pack what a clean checkout holds: bytecode or caches a
    run left beside the sources would otherwise land in the manifest here and
    nowhere in CI. Outside a git checkout nothing is ignored."""
    try:
        listed = subprocess.run(
            ["git", "-C", str(item_dir), "ls-files", "--others", "--ignored", "--exclude-standard", "--directory", "-z", "."],
            capture_output=True, check=True,
        ).stdout
    except (OSError, subprocess.CalledProcessError):
        return ()
    return tuple(entry.decode() for entry in listed.split(b"\0") if entry)


# gzip, zip, zstd, xz, bzip2, 7z, rar: nobody can read what is inside in a pull request
_ARCHIVE_MAGIC = (b"\x1f\x8b", b"PK\x03\x04", b"\x28\xb5\x2f\xfd", b"\xfd7zXZ", b"BZh", b"7z\xbc\xaf", b"Rar!")


def payload_files(item_dir: Path, label: str) -> list[tuple[str, Path]]:
    files: list[tuple[str, Path]] = []
    total = 0
    ignored = _ignored(item_dir)
    for current, dir_names, file_names in os.walk(item_dir, followlinks=False):
        base = Path(current)
        dir_names[:] = [name for name in dir_names
                        if (base / name).relative_to(item_dir).as_posix() + "/" not in ignored]
        for name in sorted(dir_names) + sorted(file_names):
            candidate = base / name
            relative = candidate.relative_to(item_dir).as_posix()
            if relative in ignored:
                continue
            mode = candidate.lstat().st_mode
            if stat.S_ISLNK(mode):
                raise SecurityError(f"{label}/{relative}: symlink is forbidden")
            if stat.S_ISDIR(mode):
                continue
            if not stat.S_ISREG(mode):
                raise SecurityError(f"{label}/{relative}: special file is forbidden")
            if relative == "manifest.json":
                continue
            with candidate.open("rb") as handle:
                if handle.read(6).startswith(_ARCHIVE_MAGIC):
                    raise SecurityError(f"{label}/{relative}: archives are forbidden; add the files themselves, the Store packs them after the merge")
            size = candidate.stat().st_size
            if size > MAX_FILE_SIZE:
                raise SecurityError(f"{label}/{relative}: file exceeds {MAX_FILE_SIZE} bytes")
            total += size
            files.append((relative, candidate))
    if not files:
        raise SecurityError(f"{label}: item has no payload files")
    if len(files) > MAX_FILES:
        raise SecurityError(f"{label}: item exceeds {MAX_FILES} files")
    if total > MAX_PRODUCT_SIZE:
        raise SecurityError(f"{label}: item exceeds {MAX_PRODUCT_SIZE} bytes")
    return sorted(files)


def screen_item(item_dir: Path, label: str, files: list[tuple[str, Path]], modules: tuple[list[str], list[str]] | None,
                draft: list[str] | None = None) -> None:
    """`modules` is (shell modules, requires.qmlModules) for shell items. An import of a file that is gone goes to `draft` when given: it breaks one file, not the item."""
    gate = ImportGate(item_dir, *modules) if modules is not None else None
    problems: list[str] = []
    for relative, path in files:
        display = f"{label}/{relative}"
        data = path.read_bytes()
        if any(data.startswith(magic) for magic in _BINARY_MAGIC):
            problems.append(f"{display}: compiled executable or object is forbidden")
            continue
        suffix = path.suffix.lower()
        is_script = suffix in _SCRIPT_EXTENSIONS or bool(_SHELL_SHEBANG.match(data))
        if suffix not in _TEXT_EXTENSIONS and path.name != "qmldir" and not is_script:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError as error:
            problems.append(f"{display}: source file is not UTF-8: {error}")
            continue
        if any(pattern.search(text) for pattern in _SECRET_PATTERNS):
            problems.append(f"{display}: credential or private key material is forbidden")
        if is_script and _PRIVILEGE.search(text):
            problems.append(f"{display}: item scripts may not escalate privileges")
        if gate is not None:
            for problem in gate.problems(display, path, text):
                (draft if draft is not None and problem.endswith(DEAD) else problems).append(problem)
    if problems:
        raise SecurityError("\n".join(problems))
