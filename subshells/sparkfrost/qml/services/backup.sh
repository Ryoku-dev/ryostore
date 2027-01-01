#!/bin/sh
# Copies of settings.json, kept beside it in backups/, for you alone to read.
#
#   backup.sh list  <dir>
#   backup.sh save  <dir> <settings.json> <kind>   kind: mine, day or before;
#                                                  says "ok" first when done
#   backup.sh daily <dir> <settings.json>          at most one a day
#   backup.sh show  <dir> <name>
#   backup.sh drop  <dir> <name>
#
# A copy is called <date>-<time>-<kind>.json. Yours stay until you delete
# them; of the ones made by themselves the last few stay.
set -eu
umask 077
what=$1 dir=$2

list() { ls -1 "$dir" 2>/dev/null | grep -E '^[0-9]{8}-[0-9]{6}-(mine|day|before)\.json$' | sort -r || true; }
named() {
    case "$1" in */* | .*) exit 2 ;; esac
    list | grep -qxF -- "$1" || exit 3
}
save() { # settings kind
    # Nothing there to copy: no reason to hold back a restore.
    if [ ! -s "$1" ]; then [ "$2" != mine ] || exit 1; return 0; fi
    mkdir -p "$dir"
    last=$(list | head -n 1)
    # The same as the newest copy: that one will do, unless you asked.
    if [ "$2" != mine ] && [ -n "$last" ] && cmp -s "$1" "$dir/$last"; then return 0; fi
    name=$(date +%Y%m%d-%H%M%S)-$2.json
    cp "$1" "$dir/.new" && mv "$dir/.new" "$dir/$name" || exit 1
    case "$2" in day) keep=7 ;; before) keep=10 ;; *) return 0 ;; esac
    list | grep -- "-$2\.json$" | tail -n "+$((keep + 1))" | while read -r old; do rm -f -- "$dir/$old"; done
}

case "$what" in
list) list ;;
save) save "$3" "$4"; echo ok; list ;;
daily)
    list | grep -q "^$(date +%Y%m%d)-[0-9]*-day\.json$" || (save "$3" day) || true
    list
    ;;
show) named "$3"; cat -- "$dir/$3" ;;
drop) named "$3"; rm -f -- "$dir/$3"; list ;;
*) exit 2 ;;
esac
