#!/usr/bin/env python3
"""The screen-region helpers. Upstream reads the wallpaper with OpenCV in its own Python environment; Ryoku has
ImageMagick, so one resized picture gives the same grid."""
from __future__ import annotations

import argparse
import array
import sys

from . import core

MODES = ("fill", "fit", "stretch", "center", "tile")


def _placed(path: str, width: int, height: int, mode: str) -> list[str]:
    """ImageMagick's words for the wallpaper as the screen shows it (Wallpapers.fillMode)."""
    size, black = f"{width}x{height}", ["-background", "black", "-gravity", "center", "-extent", f"{width}x{height}"]
    if mode == "stretch":
        return ["-resize", f"{size}!"]
    if mode == "tile":
        code, out, _ = core.run(["magick", "identify", "-format", "%w %h", f"{path}[0]"])
        if code:
            return []
        w, h = map(int, out.split())
        # Qt tiles from a centred copy.
        x, y = (w - (width - w) // 2 % w) % w, (h - (height - h) // 2 % h) % h
        return ["-virtual-pixel", "tile", "-set", "option:distort:viewport", f"{size}+{x}+{y}", "-distort", "SRT", "0", "+repage"]
    return ([] if mode == "center" else ["-resize", size if mode == "fit" else f"{size}^"]) + black


def luma_grid(path: str, cell: int, width: int, height: int, mode: str) -> dict | None:
    """Mean colour, luma and squared luma of each cell of the screen; None when the picture cannot be read."""
    cols, rows = -(-width // cell), -(-height // cell)
    code, out, _ = core.run([
        "magick", f"{path}[0]", "-auto-orient", "-colorspace", "sRGB", "-background", "black", "-alpha", "remove", "-alpha", "off",
        *_placed(path, width, height, mode),
        # Whole cells: the last row and column repeat the picture's edge.
        "-virtual-pixel", "edge", "-set", "option:distort:viewport", f"{cols * cell}x{rows * cell}+0+0", "-distort", "SRT", "0", "+repage",
        "(", "+clone", "-grayscale", "Rec601Luma", ")", "(", "+clone", "-evaluate", "pow", "2", ")",
        "-scale", f"{cols}x{rows}!", "-depth", "16", "-endian", "LSB", "rgb:-"], timeout=20)
    cells = cols * rows
    if code or len(out) != cells * 18:
        return None
    data = array.array("H", out)
    if sys.byteorder == "big":
        data.byteswap()

    def frame(number: int, channel: int, top: int) -> list[int]:
        return [round(value * top / 65535) for value in data[number * cells * 3 + channel:(number + 1) * cells * 3:3]]
    return {"cols": cols, "rows": rows, "cell": cell, "width": width, "height": height,
            "mean": frame(1, 0, 255), "sq": frame(2, 0, 255 * 255),
            "r": frame(0, 0, 255), "g": frame(0, 1, 255), "b": frame(0, 2, 255)}


def quietest(grid: dict, width: int, height: int, pad_x: int, pad_y: int, busiest: bool) -> dict:
    """The box of cells whose luma varies least (or most), clear of the padding."""
    cell, cols, rows = grid["cell"], grid["cols"], grid["rows"]

    def span(size: int, pad: int, count: int) -> tuple[int, range]:
        pad = min(-(-pad // cell), (count - 1) // 2)
        wide = max(1, min(round(size / cell), count - 2 * pad))
        return wide, range(pad, count - pad - wide + 1)
    wide, lefts = span(width, pad_x, cols)
    tall, tops = span(height, pad_y, rows)
    best = None
    for top in tops:
        for left in lefts:
            cells = [row * cols + col for row in range(top, top + tall) for col in range(left, left + wide)]
            mean = sum(grid["mean"][i] for i in cells) / len(cells)
            spread = max(0.0, sum(grid["sq"][i] for i in cells) / len(cells) - mean * mean)
            if best is None or (spread > best[0] if busiest else spread < best[0]):
                best = (spread, mean, left, top, cells)
    spread, mean, left, top, cells = best
    colour = "#" + "".join(f"{round(sum(grid[c][i] for i in cells) / len(cells)):02x}" for c in "rgb")
    return {"center_x": round((left + wide / 2) * cell), "center_y": round((top + tall / 2) * cell), "width": wide * cell, "height": tall * cell,
            "variance": spread, "dominant_color": colour, "brightness": round(mean, 1), "brightness_std": round(spread ** 0.5, 1)}


def least_busy(args):
    """region: the wallpaper's brightness in cells (`--luma-grid`), or the quietest box on it."""
    parser = argparse.ArgumentParser(prog="shima region", exit_on_error=False)
    parser.add_argument("image")
    parser.add_argument("--luma-grid", type=int, default=0)
    parser.add_argument("--screen-mode", choices=MODES, default="fill")
    parser.add_argument("--busiest", action="store_true")
    for name, value in (("--screen-width", 1920), ("--screen-height", 1080), ("--width", 300), ("--height", 200),
                        ("--horizontal-padding", 50), ("--vertical-padding", 50)):
        parser.add_argument(name, type=int, default=value)
    try:
        want = parser.parse_args(args)
    except (argparse.ArgumentError, SystemExit) as error:
        return core.fail(f"shima: region: {error}", 2)
    if min(want.screen_width, want.screen_height) < 1 or want.luma_grid < 0:
        return core.fail("shima: region: a size is not positive", 2)
    grid = luma_grid(want.image, want.luma_grid or 24, want.screen_width, want.screen_height, want.screen_mode)
    if grid is None:
        return core.fail(f"shima: region: cannot read {want.image}", 1)
    core.dump(grid if want.luma_grid else quietest(
        grid, want.width, want.height, want.horizontal_padding, want.vertical_padding, want.busiest))
    return 0


def find_regions(args):
    """find-regions: upstream's selective search is seconds of work in Python, past the 300 ms a snip can wait."""
    return core.fail("shima: this build does not suggest regions inside a picture; drag the"
                     " box yourself", 1)
