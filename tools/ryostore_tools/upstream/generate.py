"""Port files written whole from upstream sources the item carries, named by `generate` in integration.json.

A generator module has HEADERS (the folder it reads), TARGET (the folder it writes), `outputs(item)` and `stale(item)`."""
from __future__ import annotations

from pathlib import Path

from .extractors import caelestia_config
from .model import GENERATORS, UpstreamError, local_path

MODULES = {"caelestia-config": caelestia_config}
assert set(MODULES) == set(GENERATORS)


class GenerateError(UpstreamError):
    """A generator could not read its sources; `folder` holds them."""

    def __init__(self, folder: str, error: Exception):
        super().__init__(str(error))
        self.folder = folder


def generate(item: Path, names: list[str], *, write: bool) -> list[str]:
    """The generated files that differ from their sources, after rewriting them when `write`."""
    changed = []
    for name in names:
        module = MODULES[name]
        try:
            files = {path.relative_to(item).as_posix(): text for path, text in module.outputs(item).items()}
            found = [f"{module.TARGET}/{entry}" for entry in module.stale(item)]
        except (ValueError, OSError) as error:
            raise GenerateError(module.HEADERS, error) from error
        changed += found
        for relative in found if write else []:
            path = local_path(item, relative)
            if relative in files:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(files[relative], encoding="utf-8")
            else:
                path.unlink(missing_ok=True)
    return changed
