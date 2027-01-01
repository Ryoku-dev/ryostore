#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
# Compile every qml/shaders/*.frag and *.vert into a Qt 6 .qsb package.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../qml/shaders" && pwd)"
QSB="${QSB:-/usr/lib/qt6/bin/qsb}"
shopt -s nullglob
for src in "$DIR"/*.frag "$DIR"/*.vert; do
    "$QSB" --glsl "100es,120,150" --hlsl 50 --msl 12 -o "$src.qsb" "$src"
    echo "built $(basename "$src").qsb"
done
