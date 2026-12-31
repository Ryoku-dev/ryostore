"""Ryoku: the command for the mixer's missing dependencies (stdlib only).

The daemon sends the result with its dependency report and the Music app shows it. Upstream keeps a
table of every distribution's package manager; Ryoku's own installer knows the one it runs on.
"""

from __future__ import annotations

from typing import Any

_PKGS = {"numpy": "python-numpy", "scipy": "python-scipy", "ffmpeg": "ffmpeg",
         "libpulse": "libpulse", "rubberband": "rubberband"}


def install_plan(missing_required: list[str], missing_optional: list[str] | None = None) -> dict[str, Any]:
    """{distro, distroName, options: [{id, label, command, kind, extras}]}, only with what is missing."""
    needed = [n for n in missing_required if n in _PKGS]
    extras = [n for n in (missing_optional or []) if n in _PKGS]
    command = " ".join(["ryoku-pkg-add", *(_PKGS[n] for n in needed + extras)]) if needed else ""
    return {"distro": "ryoku", "distroName": "Ryoku",
            "options": [{"id": "ryoku", "label": "Ryoku", "command": command, "kind": "command", "extras": extras}]}
