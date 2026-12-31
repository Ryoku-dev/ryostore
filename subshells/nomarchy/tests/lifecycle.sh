#!/usr/bin/env bash
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
item_dir=$(cd -- "$here/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

export HOME=$tmp/home
export XDG_DATA_HOME=$HOME/data
export XDG_STATE_HOME=$HOME/state
export XDG_CONFIG_HOME=$HOME/config
export XDG_CACHE_HOME=$HOME/cache
export XDG_BIN_HOME=$HOME/bin
export XDG_RUNTIME_DIR=$tmp/run
export RYOKU_ITEM_DIR=$item_dir
export RYOKU_ITEM_ID=nomarchy
mkdir -p "$XDG_STATE_HOME/ryoku/subshells/nomarchy/current/theme"
printf 'accent = "#ffffff"\n' >"$XDG_STATE_HOME/ryoku/subshells/nomarchy/current/theme/colors.toml"
printf '[bar]\n' >"$XDG_STATE_HOME/ryoku/subshells/nomarchy/current/theme/shell.toml"

"$item_dir/bin/activate" --prepare
[[ ! -e $XDG_BIN_HOME/omarchy-theme-set ]]
"$item_dir/bin/activate"
"$item_dir/bin/activate" --check
[[ -L $XDG_DATA_HOME/ryoku/nomarchy/shell/shell.qml ]]
[[ $(readlink -- "$XDG_DATA_HOME/ryoku/nomarchy/config") == "$item_dir/data/config" ]]
[[ $(readlink -- "$XDG_DATA_HOME/ryoku/nomarchy/shell/Commons") == "$item_dir/qml/nomarchy/Commons" ]]
[[ -f $XDG_DATA_HOME/ryoku/nomarchy/default/omarchy/omarchy-menu.jsonc ]]
[[ -f $XDG_CONFIG_HOME/ryoku/subshells/nomarchy/shell.json ]]
[[ -L $XDG_BIN_HOME/omarchy-theme-set ]]

cat >"$tmp/palette.json" <<'JSON'
{
  "primary": "#112233",
  "error": "#ff0000",
  "surface": "#101010",
  "onSurface": "#f0f0f0",
  "outline": "#808080"
}
JSON
printf 'named-theme\n' >"$XDG_CONFIG_HOME/ryoku/subshells/nomarchy/current-theme"
"$item_dir/bin/palette" "$tmp/palette.json"
grep -qx 'accent = "#112233"' "$XDG_CACHE_HOME/ryoku/nomarchy-colors.toml"

# a theme upstream renamed still applies under the name a person saved
mkdir -p "$tmp/stub"
printf '#!/bin/sh\n' >"$tmp/stub/omarchy-shell"
printf '#!/bin/sh\necho "$*" >>"%s"\n' "$tmp/applied" >"$tmp/stub/ryoku-shell"
chmod +x "$tmp/stub/"*
PATH=$tmp/stub:$PATH "$XDG_BIN_HOME/omarchy-theme-set" retro-82 >/dev/null 2>&1 || true
grep -qx afterglow "$XDG_STATE_HOME/ryoku/subshells/nomarchy/current/theme.name"
grep -qx 'shells apply nomarchy nomarchy-retro-82' "$tmp/applied"
[[ -f $item_dir/data/presets/nomarchy-retro-82.json && -f $item_dir/data/colorschemes/nomarchy-retro-82.json ]]

"$item_dir/bin/deactivate"
"$item_dir/bin/deactivate" --check
[[ ! -e $XDG_BIN_HOME/omarchy-theme-set ]]

# every bar widget the default layout names is registered by a manifest
python3 - "$item_dir" <<'PY'
import json, pathlib, re, sys
root = pathlib.Path(sys.argv[1])
ids = {json.loads(p.read_text())["id"] for p in (root / "qml").rglob("*manifest.json")}
named = set(re.findall(r'"id":\s*"(omarchy\.[\w.-]+)"', (root / "data/config/omarchy/shell.json").read_text()))
# camera and mv7plus were already named without a manifest before 1.4.2; they draw nothing
missing = named - ids - {"omarchy.camera", "omarchy.mv7plus"}
assert not missing, f"no manifest for {sorted(missing)}"
PY

# a window list click must not minimize: Ryoku has nothing that brings the window back
! grep -q window-minimize "$item_dir/qml/plugins/bar/widgets/WindowList.qml" || exit 1

printf 'nomarchy-lifecycle: all checks passed\n'