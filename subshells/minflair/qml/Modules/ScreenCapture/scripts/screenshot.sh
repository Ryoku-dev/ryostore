#!/bin/sh
# Ryoku adapter for minflair's screenshot.sh: `full`, or `region "x,y WxH"`,
# saved under Ryoku's screenshot name and copied. Ryoku's grim wrapper hides
# the pointer, on every compositor.
set -eu
dir=${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots
file=$dir/$(date -u +%Y_%m_%d_%H_%M_%S)_screenshot.png
mkdir -p "$dir"
case $1 in
region) ryoku-cmd-grim -g "$2" "$file" ;;
*) ryoku-cmd-grim "$file" ;;
esac
wl-copy --type image/png <"$file"
ryoku-shell sound shutter || true
notify-send -a ryoku -i "$file" "Screenshot saved & copied" "Saved to $file" || true
