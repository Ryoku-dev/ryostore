#!/usr/bin/env bash
# Upstream's scripts/colors/switchwall.sh on Ryoku. Every wallpaper pick, light/
# dark toggle, colour pick and preset apply calls it with upstream's command
# line; upstream switched the wallpaper itself (mpvpaper, Wallpaper Engine) and
# ran matugen into the shell and every app (terminals, GTK/KDE, Kvantum, VS
# Code, Discord, OpenRGB). On Ryoku the wallpaper is Ryogami's and the palette
# Ryoku's, so each request goes to Ryoku's own writers, and Ryoku themes the
# apps from its palette (Settings > Wallpaper > Matugen: its app templates and
# the palette bridge):
#   [--image] <path>   Ryogami sets the wallpaper (pictures and videos) and Ryoku
#                      derives the palette from it; the item's settings keep the
#                      path as upstream's did. No path and no other flag: a file
#                      chooser picks one, as upstream.
#   --lightmode        the path is the light-mode wallpaper (the item's setting;
#                      Ryogami shows it while the desktop is light)
#   --lockscreen       the path is the lock screen's own wallpaper (the item's setting)
#   --mode dark|light  the applied theme preset of this item in that mode
#                      (`ryoku-shell shells apply`), or Ryoku's palette mode
#   --type <scheme>    the variant Ryoku's palette is generated with; a theme name
#                      (one of the item's themes) applies that theme preset
#   --color [hex|clear] the item's accent setting, as upstream; Ryoku's palette
#                      has no seed colour, so a colour opens Settings > Style
#   --noswitch         re-applies the settings' palette type (and the light-mode
#                      wallpaper with --lightmode)
#   --colors-only, --refresh-frame, --request-seq N   accepted; Ryoku keeps the
#                      palette and the video frame it samples
# A low-resolution picture offers Ryogami's upscaler, as upstream offered Upscayl.
set -u
ITEM=ii-p3drovfx
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHELL_CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/subshells/$ITEM/settings.json"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/subshells/$ITEM"
CONFIG_LOCK_FILE="$STATE_DIR/config-write.lock"
SHELLS_INDEX="${XDG_STATE_HOME:-$HOME/.local/state}/ryoku/store/shells.json"

config_value() {
    jq -r "$1 // empty" "$SHELL_CONFIG_FILE" 2>/dev/null
}

# Upstream's serialized read/compare/write of one settings value.
update_config_value_if_changed() {
    local jq_filter="$1" value="$2" current_value temp_file
    [[ -f "$SHELL_CONFIG_FILE" ]] || return 0
    mkdir -p "$STATE_DIR" || return 1
    exec 200>"$CONFIG_LOCK_FILE"
    flock -x 200
    current_value=$(jq -r "${jq_filter} // \"\"" "$SHELL_CONFIG_FILE" 2>/dev/null)
    if [[ "$current_value" != "$value" ]] && temp_file=$(mktemp "${SHELL_CONFIG_FILE}.tmp.XXXXXX"); then
        if jq --indent 4 --arg value "$value" "${jq_filter} = \$value" "$SHELL_CONFIG_FILE" > "$temp_file"; then
            mv -f -- "$temp_file" "$SHELL_CONFIG_FILE"
        else
            rm -f -- "$temp_file"
        fi
    fi
    flock -u 200
    exec 200>&-
}

# The largest screen, in pixels, from Ryoku's window-manager seam.
largest_screen() {
    ryoku wm state 2>/dev/null | jq -r '[.outputs[]? | (.mode // "" | capture("^(?<w>[0-9]+)x(?<h>[0-9]+)")) // empty]
        | if length > 0 then "\(map(.w | tonumber) | max) \(map(.h | tonumber) | max)" else empty end' 2>/dev/null
}

is_video() {
    case "${1##*.}" in
        mp4 | MP4 | mkv | webm | avi | mov | m4v | ogv | gif) return 0 ;;
    esac
    return 1
}

# Upstream's "Upscale?" prompt, with Ryogami's upscaler doing the work.
check_and_prompt_upscale() {
    local img="$1" screen img_width img_height action
    [[ "$(config_value '.background.upscaylPrompt')" == "false" ]] && return
    [[ "$(basename "$img")" == *-upscaled-[234]x.* ]] && return
    is_video "$img" && return
    command -v identify >/dev/null 2>&1 || return
    screen=$(largest_screen)
    [[ -n "$screen" ]] || return
    img_width=$(identify -format "%w" "$img" 2>/dev/null)
    img_height=$(identify -format "%h" "$img" 2>/dev/null)
    [[ "$img_width" =~ ^[0-9]+$ && "$img_height" =~ ^[0-9]+$ ]] || return
    if ((img_width < ${screen% *} || img_height < ${screen#* })); then
        action=$(notify-send "Upscale?" \
            "Image resolution (${img_width}x${img_height}) is lower than screen resolution (${screen/ /x})" \
            -A "upscale=Upscale" -a "Wallpaper switcher")
        [[ "$action" == "upscale" ]] && ryogami upscale start "$img"
    fi
}

# The applied theme preset of this item in the other mode: its id, "-" when it
# is already in that mode, nothing when no theme of this item is applied.
preset_for_mode() {
    python3 - "$SHELLS_INDEX" "$ITEM" "$1" <<'PY' 2>/dev/null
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
}

# ii's theme file stem (angel_light) as the preset name Ryoku derived from it (Angel Light).
theme_title() {
    local part title=""
    for part in ${1//[_-]/ }; do
        title+="${title:+ }${part^}"
    done
    printf '%s' "$title"
}

allowed_types=" scheme-content scheme-expressive scheme-fidelity scheme-fruit-salad scheme-monochrome scheme-neutral scheme-rainbow scheme-tonal-spot scheme-vibrant scheme-intense auto scheme-auto "

imgpath="" mode_flag="" type_flag="" color_given=0 color="" noswitch_flag="" colors_only_flag="" lightmode_flag="" lockscreen_flag=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --mode) mode_flag="${2:-}"; shift 2 ;;
        --type) type_flag="${2:-}"; shift 2 ;;
        --lockscreen) lockscreen_flag=1; shift ;;
        --lightmode) lightmode_flag=1; shift ;;
        --colors-only) colors_only_flag=1; shift ;;
        --refresh-frame) shift ;;
        --request-seq) shift 2 ;;
        --color)
            color_given=1
            if [[ "${2:-}" =~ ^#?[A-Fa-f0-9]{6}$ ]]; then
                color="#${2#\#}"
                shift 2
            elif [[ "${2:-}" == clear ]]; then
                color=clear
                shift 2
            else
                shift
            fi
            ;;
        --image) imgpath="${2:-}"; shift 2 ;;
        --noswitch) noswitch_flag=1; shift ;;
        *) [[ -z "$imgpath" ]] && imgpath="$1"; shift ;;
    esac
done
imgpath="${imgpath#file://}"

# ── Accent colour ───────────────────────────────────────────────────────────
if ((color_given)); then
    if [[ "$color" == clear ]]; then
        update_config_value_if_changed '.appearance.palette.accentColor' ""
    else
        [[ -n "$color" ]] && update_config_value_if_changed '.appearance.palette.accentColor' "$color"
        # Ryoku's palette follows the wallpaper or a Ryoku colour scheme, and
        # has no seed colour of its own; its Style page is where it is chosen.
        ryoku-shell hub open style
    fi
fi

# ── Wallpaper ───────────────────────────────────────────────────────────────
if [[ -z "$imgpath" && $color_given == 0 && -z "$colors_only_flag" && -z "$noswitch_flag" && -z "$mode_flag" && -z "$type_flag" ]]; then
    pictures=$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Pictures")
    start="$pictures/Wallpapers"
    [[ -d "$start" ]] || start="$pictures"
    if command -v zenity >/dev/null; then
        imgpath=$(cd "$start" 2>/dev/null; zenity --file-selection --title="Choose wallpaper" 2>/dev/null)
    elif command -v kdialog >/dev/null; then
        imgpath=$(kdialog --getopenfilename "$start" --title 'Choose wallpaper' 2>/dev/null)
    fi
    if [[ -z "$imgpath" ]]; then
        echo "Wallpaper selection cancelled."
        exit 0
    fi
fi

if [[ -n "$imgpath" && -z "$colors_only_flag" && -z "$noswitch_flag" ]]; then
    if [[ -n "$lightmode_flag" ]]; then
        update_config_value_if_changed '.background.lightModeWallpaperPath' "$imgpath"
        [[ "$(ryogami settings get theme.mode 2>/dev/null)" == '"light"' && -f "$imgpath" ]] \
            && ryogami wallpaper set "$imgpath"
    elif [[ -n "$lockscreen_flag" ]]; then
        update_config_value_if_changed '.background.lockscreenWallpaperPath' "$imgpath"
    elif [[ -e "$imgpath" ]]; then
        # A new picture drops the hand-picked accent, as upstream.
        if [[ "$imgpath" != "$(config_value '.background.wallpaperPath')" && ( -z "$color" || "$color" == clear ) ]]; then
            update_config_value_if_changed '.appearance.palette.accentColor' ""
        fi
        update_config_value_if_changed '.background.wallpaperPath' "$imgpath"
        ryogami wallpaper set "$imgpath"
        check_and_prompt_upscale "$imgpath" &
    elif [[ "$imgpath" =~ ^[0-9]+$ ]]; then
        # A Wallpaper Engine id: Ryogami's Workshop collection plays those.
        ryogami wallpaper collection workshop
    else
        echo "[switchwall.sh] No such wallpaper: $imgpath" >&2
        exit 1
    fi
elif [[ -n "$lightmode_flag" && -n "$noswitch_flag" && -n "$imgpath" ]]; then
    update_config_value_if_changed '.background.lightModeWallpaperPath' "$imgpath"
    echo "[switchwall.sh] Saved light mode wallpaper path."
    exit 0
fi

# ── Mode ────────────────────────────────────────────────────────────────────
if [[ $mode_flag == dark || $mode_flag == light ]]; then
    preset=$(preset_for_mode "$mode_flag")
    if [[ $preset == - ]]; then
        :
    elif [[ -n $preset ]]; then
        ryoku-shell shells apply "$ITEM" "$preset"
    else
        ryoku-hub desktop matugen set "{\"mode\": \"$mode_flag\"}"
    fi
    # Upstream's light-mode wallpaper follows the mode.
    light_wall=$(config_value '.background.lightModeWallpaperPath')
    dark_wall=$(config_value '.background.wallpaperPath')
    if [[ -n "$light_wall" ]]; then
        target=$dark_wall
        [[ $mode_flag == light ]] && target=$light_wall
        [[ -n "$target" && -e "$target" ]] && ryogami wallpaper set "$target"
    fi
fi

# ── Palette type ────────────────────────────────────────────────────────────
if [[ -z "$type_flag" && ( -n "$noswitch_flag" || -n "$colors_only_flag" ) && -z "$mode_flag" && $color_given == 0 ]]; then
    type_flag=$(config_value '.appearance.palette.type')
fi
if [[ -n "$type_flag" ]]; then
    if [[ "$allowed_types" == *" $type_flag "* ]]; then
        # Ryoku's palette picks its own variant for "auto" from the wallpaper.
        [[ $type_flag == auto || $type_flag == scheme-auto ]] && type_flag=scheme-smart
        ryoku-hub desktop matugen set "{\"schemeType\": \"$type_flag\"}"
    else
        # One of ii's themes: the item's store preset derived from it, its
        # light variant while the desktop is light (as upstream picked <theme>_light).
        title=$(theme_title "$type_flag")
        if [[ "$(ryogami settings get theme.mode 2>/dev/null)" == '"light"' ]] \
            && "$SCRIPT_DIR/../presets.sh" load "$title Light" 2>/dev/null; then
            :
        elif ! "$SCRIPT_DIR/../presets.sh" load "$title"; then
            echo "[switchwall.sh] Warning: Invalid type '$type_flag'" >&2
        fi
    fi
fi
exit 0
