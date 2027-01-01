#!/bin/sh
# Hands what is copied to the launcher's page (Copied.qml), one line each:
# "text <base64>" or "image <base64 of a PNG>". It writes no file.
#   copied.sh watch text|image   every new one of that kind, until stopped
#   copied.sh now text|image     the one on standard input (the watcher's call)
case "$1 $2" in
"watch text") type=text ;;
"watch image") type=image/png ;;
"now text") most=99999 ;;
"now image") most=3000000 ;;
*) exit 1 ;;
esac
if [ "$1" = watch ]; then
    command -v wl-paste >/dev/null || { echo missing; exit 3; }
    exec wl-paste --no-newline --type $type --watch sh "$0" now "$2"
fi
secret() { case "$1" in *[pP]assword[mM]anager[hH]int* | *[cC]oncealed*) return 0 ;; esac; return 1; }
# What it is marked as is asked before it is read and again after: between the
# two another copy may have come.
first=$(wl-paste --list-types 2>/dev/null)
# One byte more than the most (a multiple of three) says it was cut: too big
# to keep. The rest is read and let go, so the program copying is not cut off.
data=$({ head -c $((most + 1)); cat >/dev/null; } | base64 -w0)
# Password managers mark what they copy; wl-paste passes it on.
case "$CLIPBOARD_STATE" in sensitive | nil | clear) exit 0 ;; esac
types=$(wl-paste --list-types 2>/dev/null) || exit 0
if secret "$first" || secret "$types"; then exit 0; fi
# A picture copied with words beside it (a page, a document) is its words.
[ "$2" = image ] && case "$types" in *text/plain*) exit 0 ;; esac
if [ -n "$data" ] && [ ${#data} -le $((most / 3 * 4)) ]; then
    echo "$2 $data"
fi
