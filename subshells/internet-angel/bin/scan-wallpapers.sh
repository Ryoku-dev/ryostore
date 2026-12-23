#!/usr/bin/env sh
# SPDX-License-Identifier: GPL-3.0-only
# Dynamically discovers static & live wallpapers without hardcoding a single user path.
# Args: $1 = optional custom wallpaper dir, $2 = optional currently active wallpaper path
set -eu

CUSTOM_DIR="${1:-}"
ACTIVE_WALL="${2:-}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/internet-angel/wall-thumbs"
mkdir -p "$CACHE_DIR"

PIC_DIR=""
if command -v xdg-user-dir >/dev/null 2>&1; then
    PIC_DIR="$(xdg-user-dir PICTURES 2>/dev/null || true)"
fi
[ -z "$PIC_DIR" ] && PIC_DIR="$HOME/Pictures"

ACTIVE_DIR=""
if [ -n "$ACTIVE_WALL" ] && [ -e "$ACTIVE_WALL" ]; then
    ACTIVE_DIR="$(dirname "$ACTIVE_WALL")"
fi

# Collect unique existing candidate wallpaper directories (never sweeping all of ~/Pictures!)
DIRS=""
add_dir() {
    d="$1"
    [ -n "$d" ] && [ -d "$d" ] || return 0
    case "$DIRS" in
        *"|$d|"*) return 0 ;;
    esac
    DIRS="${DIRS}|${d}|"
}

add_dir "$CUSTOM_DIR"
add_dir "$ACTIVE_DIR"
add_dir "$PIC_DIR/Wallpapers"
add_dir "$PIC_DIR/wallpapers"
add_dir "$HOME/Wallpapers"
add_dir "$HOME/wallpapers"
add_dir "${XDG_DATA_HOME:-$HOME/.local/share}/wallpapers"
add_dir "${XDG_DATA_HOME:-$HOME/.local/share}/ryoku/wallpapers"

HAVE_FFMPEG=0
command -v ffmpeg >/dev/null 2>&1 && HAVE_FFMPEG=1

# Emit tab-separated lines: TYPE<TAB>NAME<TAB>PATH<TAB>THUMB_PATH
emit_video_thumb() {
    vpath="$1"
    if [ "$HAVE_FFMPEG" -eq 0 ]; then
        printf ''
        return
    fi
    key="$(printf '%s' "$vpath" | cksum | awk '{print $1"_"$2}')"
    tpath="$CACHE_DIR/${key}.jpg"
    if [ ! -s "$tpath" ]; then
        ffmpeg -nostdin -loglevel error -ss 00:00:01 -i "$vpath" -frames:v 1 -vf "scale=320:-1" -q:v 5 "$tpath" 2>/dev/null || \
        ffmpeg -nostdin -loglevel error -i "$vpath" -frames:v 1 -vf "scale=320:-1" -q:v 5 "$tpath" 2>/dev/null || true
    fi
    if [ -s "$tpath" ]; then
        printf '%s' "$tpath"
    fi
}

OLD_IFS="$IFS"
IFS="|"
for d in $DIRS; do
    [ -n "$d" ] && [ -d "$d" ] || continue
    # Skip our own bundled subshell assets dir if active wallpaper happened to be bundled
    case "$d" in
        *"/internet-angel/qml/assets/"*|*"/internet-angel/"*"/qml/assets/"*) continue ;;
    esac
    find "$d" -maxdepth 2 -type f \( \
        -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.avif' -o \
        -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.mov' -o -iname '*.gif' \
    \) 2>/dev/null | sort -u | head -n 160 | while IFS= read -r fp; do
        [ -n "$fp" ] || continue
        base="$(basename "$fp")"
        lower="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]')"
        case "$lower" in
            *.mp4|*.webm|*.mkv|*.mov)
                thumb="$(emit_video_thumb "$fp")"
                printf 'live\t%s\t%s\t%s\n' "$base" "$fp" "$thumb"
                ;;
            *.gif)
                printf 'live\t%s\t%s\t%s\n' "$base" "$fp" "$fp"
                ;;
            *)
                printf 'static\t%s\t%s\t%s\n' "$base" "$fp" "$fp"
                ;;
        esac
    done
done
IFS="$OLD_IFS"

# Also detect Wallpaper Engine workshop items if installed locally
WE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/Steam/steamapps/workshop/content/431960"
if [ -d "$WE_DIR" ]; then
    find "$WE_DIR" -maxdepth 2 -type f -name 'project.json' 2>/dev/null | head -n 40 | while IFS= read -r pj; do
        pdir="$(dirname "$pj")"
        title="$(sed -n 's/.*"title"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$pj" | head -n1)"
        [ -z "$title" ] && title="$(basename "$pdir")"
        thumb=""
        for cand in "$pdir/preview.jpg" "$pdir/preview.png" "$pdir/preview.gif" "$pdir/preview.webp"; do
            if [ -f "$cand" ]; then thumb="$cand"; break; fi
        done
        printf 'live\t%s\t%s\t%s\n' "$title" "$pdir" "$thumb"
    done
fi
