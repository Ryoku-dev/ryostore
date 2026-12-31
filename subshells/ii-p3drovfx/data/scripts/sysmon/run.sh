#!/usr/bin/env bash
# Keep stdin/stdout for sysmon's live protocol. Setup progress goes to stderr.
set -eu
dir="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
helpers=(bash "$dir/../cpp-helpers.sh" --out-dir "$dir/../..")
action="$1"
shift

# Ryoku: upstream downloads its own ready-made collector first. Nothing compiled is
# fetched here: it is built on this computer from sysmon.cpp beside this script.
install_sysmon() {
    # The recorder and the app can arrive at the same time on a fresh checkout.
    flock -x 9
    if [[ "$action" == auto ]]; then
        case "$("${helpers[@]}" status sysmon)" in "sysmon ok" | "sysmon unknown") return 0 ;; esac
    fi
    echo "sysmon-setup:build" >&2
    "${helpers[@]}" build sysmon </dev/null >&2
}

case "$action" in
    auto|fetch|build) install_sysmon 9<"$dir" ;;
    run) ;; # Retry the installed binary without another download.
    *) exit 2 ;;
esac
exec "$dir/sysmon" "$@"
