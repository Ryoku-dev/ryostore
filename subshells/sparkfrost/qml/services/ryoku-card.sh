#!/bin/sh
# The card of this machine, drawn by Ryoku itself into our own cache:
#   ryoku-card.sh draw <folder> [now]   "fresh", "kept" or "failed <why>"
#   ryoku-card.sh copy <folder>         draws it anew and copies it
# Ryoku's files are only read. The card is drawn again when it is ten minutes
# old, or when something in Ryoku was changed after it.
umask 077
dir=$2
card=$dir/ryoku-card.png
new=$dir/ryoku-card.new.$$.png
command -v ryoku-hub >/dev/null 2>&1 || { echo "failed none"; exit 0; }
mkdir -p "$dir" || { echo "failed folder"; exit 0; }

current() {
    [ -s "$card" ] || return 1
    [ -n "$(find "$card" -mmin -10 2>/dev/null)" ] || return 1
    [ -z "$(find "${XDG_CONFIG_HOME:-$HOME/.config}/ryoku" "${XDG_DATA_HOME:-$HOME/.local/share}/ryoku" "${XDG_CACHE_HOME:-$HOME/.cache}/ryoku/colors.json" -maxdepth 3 -type f -newer "$card" 2>/dev/null | head -n 1)" ]
}
draw() {
    rm -f "$new"
    if why=$(ryoku-hub cards render own still "$new" 2>&1) && [ -s "$new" ]; then
        chmod 600 "$new"
        mv -f "$new" "$card"
    else
        rm -f "$new"
        echo "failed $(printf '%s' "$why" | tr '\n' ' ' | cut -c1-160)"
        exit 0
    fi
}
case $1 in
draw)
    [ "$3" != now ] && current && { echo kept; exit 0; }
    draw
    echo fresh ;;
copy)
    draw
    if why=$(ryoku-hub cards copy "$card" 2>&1); then echo copied; else echo "failed $(printf '%s' "$why" | tr '\n' ' ' | cut -c1-160)"; fi ;;
esac
