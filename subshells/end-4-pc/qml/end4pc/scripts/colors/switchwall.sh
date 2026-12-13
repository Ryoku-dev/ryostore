#!/usr/bin/env bash
# Ryoku stand-in for end-4-PC's scripts/colors/switchwall.sh, which every light/dark
# toggle, the launcher's colour actions, the scheme pickers and the presets call.
# Upstream regenerated colours with matugen and switched the wallpaper itself; in
# Ryoku the palette is Ryoku's and the wallpaper Ryogami's, so this records the
# choice in the item's own settings (as upstream does) and hands each request to
# Ryoku's own writers:
#   --scheme-name <id|clear>, --scheme-primary <accent>, --scheme-secondary <accent>
#                      store appearance.palette.namedScheme* like upstream, then
#                      apply the scheme: a shipped scheme with its default accents
#                      is the item's store preset (`ryoku-shell shells apply`);
#                      a user scheme or other accents go through named_scheme.py,
#                      which writes Ryoku colour schemes and applies them;
#                      "clear" (Material) is Ryoku's palette from the wallpaper
#   --mode dark|light  the applied scheme of this item in that mode, or Ryoku's
#                      palette mode when no scheme of this item is applied
#   --type scheme-*    the variant Ryoku's wallpaper palette is generated with
#   --color [hex]      a seed colour, which Ryoku's palette takes in Settings > Style
#   --image <path>, or a bare path
#                      the wallpaper: Ryogami sets it (`ryogami wallpaper set`);
#                      with no arguments at all Ryogami's picker opens
#   --noswitch alone   regenerates with the settings' palette type, unless one of
#                      this item's schemes is in use (a named scheme ignores it)
set -u
# No arguments: upstream asks for an image; Ryogami's picker chooses it.
if (($# == 0)); then
    exec ryogami wallpaper ui
fi
item=end-4-pc
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
settings="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/subshells/$item/settings.json"
mode="" type="" color=0 regenerate=0 scheme_set=0 scheme_name="" primary="-" secondary="-" image=""
while (($#)); do
    case $1 in
    --noswitch) regenerate=1 ;;
    --mode) mode=${2:-}; shift ;;
    --type) type=${2:-}; shift ;;
    --scheme-name) scheme_set=1; scheme_name=${2:-}; shift ;;
    --scheme-primary) scheme_set=1; primary=${2:-}; shift ;;
    --scheme-secondary) scheme_set=1; secondary=${2:-}; shift ;;
    --image) image=${2:-}; shift ;;
    --start-dir) shift ;;
    --color)
        color=1
        [[ ${2:-} == \#* || ${2:-} =~ ^[0-9a-fA-F]{6}$ || ${2:-} == clear ]] && shift ;;
    --*) ;;
    *) [[ -z $image ]] && image=$1 ;;
    esac
    shift
done

# Read or update appearance.palette in the item's settings. "set" prints the
# stored scheme, primary and secondary accent, one per line.
palette() {
    python3 - "$settings" "$@" <<'PY'
import json, sys
path, action, *rest = sys.argv[1:]
try:
    data = json.load(open(path))
except (OSError, ValueError):
    data = {}
pal = data.setdefault("appearance", {}).setdefault("palette", {})
if action == "set":
    name, primary, secondary = rest
    if name != "-":
        name = "" if name == "clear" else name
        if pal.get("namedScheme", "") != name:
            pal["namedSchemePrimary"] = ""
            pal["namedSchemeSecondary"] = ""
        pal["namedScheme"] = name
    for key, value in (("namedSchemePrimary", primary), ("namedSchemeSecondary", secondary)):
        if value != "-":
            pal[key] = "" if value == "clear" else value
    with open(path + ".tmp", "w") as out:
        json.dump(data, out, indent=2)
    import os
    os.replace(path + ".tmp", path)
print(pal.get("namedScheme", ""))
print(pal.get("namedSchemePrimary", ""))
print(pal.get("namedSchemeSecondary", ""))
print(pal.get("type", "auto"))
PY
}

current_mode() {
    local m
    m=$(ryogami settings get theme.mode 2>/dev/null | tr -d '"[:space:]')
    [[ $m == light ]] && echo light || echo dark
}

# The scheme in the item's settings, in the given mode.
apply_scheme() {
    local want=$1 name=$2 first=$3 second=$4
    if [[ -z $name ]]; then
        ryoku-shell theme Wallpaper
        return
    fi
    local defaults
    defaults=$(python3 - "$here/../../../../data/end4pc/schemes/$name.json" \
        "${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/subshells/$item/schemes/$name.json" <<'PY'
import json, os, sys
shipped, user = sys.argv[1:]
if os.path.exists(user) or not os.path.exists(shipped):
    sys.exit()
d = json.load(open(shipped))["defaults"]
print(d["primary"], d["secondary"])
PY
)
    if [[ -n $defaults ]]; then
        read -r dp ds <<<"$defaults"
        if [[ ( -z $first || $first == "$dp" ) && ( -z $second || $second == "$ds" ) ]]; then
            ryoku-shell shells apply "$item" "$item-$name$([[ $want == light ]] && echo -light)"
            return
        fi
    fi
    python3 "$here/named_scheme.py" --scheme "$name" --primary "$first" --secondary "$second" --mode "$want" &&
        ryogami settings set theme.mode "$want" >/dev/null
}

if [[ -n $image && -f $image ]]; then
    ryogami wallpaper set "$image"
fi

if ((scheme_set)); then
    mapfile -t pal < <(palette set "${scheme_name:--}" "$primary" "$secondary")
    apply_scheme "${mode:-$(current_mode)}" "${pal[0]}" "${pal[1]}" "${pal[2]}"
    mode=""
fi

# Ryoku's applied colour scheme.
theme=$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get("theme", {}).get("theme", ""))' \
    "${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/shell.json" 2>/dev/null)

# Upstream regenerates from the wallpaper with the palette type, which a named
# scheme ignores: so with one of this item's schemes in use there is nothing to do.
if ((regenerate && !scheme_set)) && [[ -z $mode && -z $type && $color == 0 && $theme != "$item-"* ]]; then
    mapfile -t pal < <(palette get)
    type=${pal[3]:-}
fi

if [[ $mode == dark || $mode == light ]]; then
    # A scheme of this item made into Ryoku colour schemes: the other mode's twin.
    if [[ $theme == "$item-"*-custom || $theme == "$item-"*-custom-light ]]; then
        base=${theme%-light}
        twin=$base$([[ $mode == light ]] && echo -light)
        [[ $twin != "$theme" ]] && ryoku-shell theme "$twin"
        ryogami settings set theme.mode "$mode" >/dev/null
        mode=""
    fi
fi

if [[ $mode == dark || $mode == light ]]; then
    index="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/store/shells.json"
    preset=$(python3 - "$index" "$item" "$mode" <<'PY' 2>/dev/null
import json, sys

index, item, mode = sys.argv[1:]
data = json.load(open(index))
applied = data.get("lookApplied") or {}
if applied.get("item") != item:
    sys.exit()
record = next((r for r in data.get("items", []) if r.get("id") == item), {})
presets = (record.get("provides") or {}).get("preset") or []
current = next((p for p in presets if p.get("id") == applied.get("preset")), None)
system = ((current or {}).get("data") or {}).get("system") or {}
if not system.get("colorscheme"):
    sys.exit()
dark = mode == "dark"
if (system.get("mode") != "light") == dark:
    print("-")  # already in that mode
    sys.exit()
name = current.get("name", "")
base = name[:-len(" Light")] if name.endswith(" Light") else name
want = base if dark else base + " Light"
print(next((p["id"] for p in presets if p.get("name") == want), ""))
PY
)
    if [[ $preset == - ]]; then
        :
    elif [[ -n $preset ]]; then
        ryoku-shell shells apply "$item" "$preset"
    else
        ryoku-hub desktop matugen set "{\"mode\": \"$mode\"}"
    fi
fi

[[ $type == auto || $type == scheme-auto ]] && type=scheme-tonal-spot
if [[ $type == scheme-* ]]; then
    ryoku-hub desktop matugen set "{\"schemeType\": \"$type\"}"
fi

if ((color)); then
    ryoku-shell hub open style
fi
exit 0
