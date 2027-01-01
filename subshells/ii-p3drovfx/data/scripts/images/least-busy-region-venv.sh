#!/usr/bin/env bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Ryoku: system Python. Without OpenCV the widget stays put; say why, once per session.
if ! python3 -c 'import cv2' 2>/dev/null; then
    flag=${XDG_RUNTIME_DIR:-/tmp}/ii-p3drovfx-no-opencv
    [ -e "$flag" ] || { : >"$flag"; notify-send -a ii "Widget placement" \
        "Placing a widget in the quiet or busy area needs python-opencv, which is not installed."; }
    exit 1
fi
exec python3 "$SCRIPT_DIR/least_busy_region.py" "$@"
