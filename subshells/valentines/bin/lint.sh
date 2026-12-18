#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QMLLINT="${QMLLINT_BIN:-/usr/bin/qmllint}"

if [[ ! -x "$QMLLINT" ]]; then
    QMLLINT="$(command -v qmllint || command -v qmllint-qt6 || true)"
fi
if [[ -z "$QMLLINT" || ! -x "$QMLLINT" ]]; then
    echo "error: qmllint not found." >&2
    exit 1
fi

mapfile -t files < <(find "$ROOT/qml" -maxdepth 6 -name '*.qml' 2>/dev/null | sort)
if [[ ${#files[@]} -eq 0 ]]; then
    echo "No QML files found."
    exit 0
fi

RYOKU_QS="${HOME}/.config/quickshell"
status=0
for f in "${files[@]}"; do
    if [[ "$f" == *"/qml/ryoku/"* || "$f" == *"/qml/components/"* || "$f" == *"/qml/Scene.qml" ]]; then
        if [[ -d "$RYOKU_QS" ]]; then
            "$QMLLINT" -I /usr/lib/qt6/qml -I "$ROOT/qml" -I "$RYOKU_QS" "$f" || status=1
        else
            "$QMLLINT" -I /usr/lib/qt6/qml -I "$ROOT/qml" "$f" || true
        fi
    else
        "$QMLLINT" -I /usr/lib/qt6/qml -I "$ROOT/qml" "$f" || status=1
    fi
done

exit "$status"
