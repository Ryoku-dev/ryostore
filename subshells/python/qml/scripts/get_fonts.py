#!/usr/bin/env python3
"""The maker's fonts, from the maker's own repository at the pinned commit, on a click.

Ryoku passes none of them on: each is fetched into the subshell's own folder, kept only if its
checksum matches assets/fonts.json, and goes away with the subshell.
"""
import json
from pathlib import Path
import sys

import community_parts as parts


def main():
    pinned = json.loads((Path(__file__).resolve().parent.parent / "assets" / "fonts.json").read_text(encoding="utf-8"))
    home = parts.home_of("python") / "packs" / "fonts"
    for font in pinned["fonts"]:
        if (home / font["file"]).is_file():
            continue
        try:
            parts.fetch("python", "fonts", font["file"], pinned["from"] + font["file"], font["sha256"])
        except (parts.Refused, OSError) as error:
            print(f"{font['file']}: {error}", file=sys.stderr)
            return 1
        print(font["file"], flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
