#!/bin/sh
# Has the graphics driver build every shader of the copy in $1 (version $2)
# once and keep them on the disk (warm.qml). Does nothing when that was done
# for this version, kernel and driver.
mark="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/shaders"
key="$2 $(uname -r) $(cat /sys/module/nvidia/version 2>/dev/null) $(ls -lL /usr/lib/libgallium*.so /usr/lib64/libgallium*.so /usr/lib/*-linux-gnu/libgallium*.so /run/opengl-driver/lib/libgallium*.so 2>/dev/null | md5sum | cut -c1-12)"
[ "$(cat "$mark" 2>/dev/null)" = "$key" ] && exit 0
qs=$(command -v qs || command -v quickshell) || exit 0
command -v timeout >/dev/null 2>&1 || exit 0
# One with a vertex shader of its own needs its pair.
all=$(ls "$1"/shaders/*.frag.qsb | while read -r f; do [ -e "${f%.frag.qsb}.vert.qsb" ] || echo "$f"; done)
# What was built is kept when the program ends: the slow ones, first.
for WARM in "$(echo "$all" | grep '/tag[0-9]')" "$(echo "$all" | grep -v '/tag[0-9]')"; do
    export WARM
    nice -n 10 timeout 120 "$qs" -p "$1/desktop/warm.qml" >/dev/null 2>&1 || exit 0
done
mkdir -p "${mark%/*}" && echo "$key" >"$mark"
