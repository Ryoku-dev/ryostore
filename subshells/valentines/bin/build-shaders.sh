#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QSB="${QSB_BIN:-/usr/lib/qt6/bin/qsb}"

if [[ ! -x "$QSB" ]]; then
    QSB="$(command -v qsb || command -v qsb-qt6 || true)"
fi
if [[ -z "$QSB" || ! -x "$QSB" ]]; then
    echo "error: Qt6 Shader Baker (qsb) not found. Install qt6-shadertools." >&2
    exit 1
fi

OUT_DIR="$ROOT/qml/shaders"
mkdir -p "$OUT_DIR"

for frag in "$OUT_DIR"/*.frag; do
    base="$(basename "$frag")"
    out="$OUT_DIR/${base}.qsb"
    echo "Compiling $base -> qml/shaders/${base}.qsb"
    "$QSB" --glsl "100es,120,150" --hlsl 50 --msl 12 -o "$out" "$frag"
done

echo "All shaders compiled cleanly."
