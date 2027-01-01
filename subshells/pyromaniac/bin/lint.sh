#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-only
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QMLLINT="${QMLLINT:-/usr/lib/qt6/bin/qmllint}"
if ! command -v "$QMLLINT" >/dev/null 2>&1; then
  QMLLINT="$(command -v qmllint)"
fi

mapfile -t FILES < <(find "$ROOT/qml" -name '*.qml' | sort)
if [ "${#FILES[@]}" -eq 0 ]; then
  echo "No QML files found under $ROOT/qml"
  exit 1
fi

"$QMLLINT" \
  -I "$ROOT/qml" \
  --uncreatable-type disable \
  --missing-property info \
  --incompatible-type info \
  --block-scope-var-declaration disable \
  --import disable \
  --unresolved-type info \
  --unqualified info \
  "${FILES[@]}"
