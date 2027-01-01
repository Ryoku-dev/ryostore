#!/bin/sh
# Ryoku adapter: starts one of ii's standalone apps (qml/apps/<app>.qml) in its
# own `qs -p` process, as upstream does, so closing it gives all of its memory
# back. Upstream runs `qs -p ~/.config/quickshell/ii/apps/<app>.qml` and relies
# on Quickshell treating apps/ as the `qs` root: there the shared widgets'
# `import qs.modules.common` lands on the slim stand-ins in apps/modules/common.
# In Ryoku the payload is this item's folder with relative imports, so this
# script builds the same arrangement in the item's cache folder:
#
#   <cache>/qml/apps                    -> <item>/qml/apps
#   <cache>/qml/ryoku/qmldir            names the apps' RyokuHost (no shell.services in an app)
#   <cache>/qml/modules/common/<dir>    -> <item>/qml/modules/common/<dir>  (widgets, functions, models, animations)
#   <cache>/qml/modules/common/qmldir   names the apps' stand-ins (Appearance, Config, Directories, ...)
#   <cache>/qml/services/qmldir         names the apps' slim services
#   <cache>/qml/qmldir                  names the apps' GlobalStates
#   <cache>/run/<app>.qml               the qs root: the entry's pragmas, then the entry by file URL
#   <cache>/run/{assets,translations,scripts} -> the item's, for Quickshell.shellPath()
#
# Quickshell drops any relative URL that leaves the qs root, so the root holds
# only the runner; the app itself loads by file URL and its relative imports
# resolve inside <cache>/qml, where a widget's ".." is the stand-in folder.
# The qmldirs point into apps/ by relative paths, so each stand-in loads once.
#
# usage:
#   launch.sh open <app> <float 0|1> <width|-> <height|-> <ipc function> [args ...]
#       asks the running instance (ipc call <app> <function> args) and starts
#       one when none answers; the new process inherits this script's
#       environment (II_<APP>_INITIAL_* as upstream sets them). float=1 floats
#       and centres the new window through `ryoku wm act window.place`.
#   launch.sh toggle <app> <float 0|1> <width|-> <height|->
#       quits the running instance, or starts one.
#   launch.sh runner <app>
#       builds the runtime and prints the runner's path, for ii's own launch
#       scripts (video, text editor) to give to `qs -p`.
#   launch.sh focus <app>
#       brings the running app's window forward (for the maker's own scripts).
#   launch.sh call <app> <ipc function> [args ...]
#       only asks the running instance (quit, reload, ...).
set -u

item_id=ii-p3drovfx
here=$(cd "$(dirname "$0")" && pwd -P) || exit 1
apps=${here%/ryoku}
qml=${apps%/apps}
item=${qml%/qml}
cache=${XDG_CACHE_HOME:-$HOME/.cache}/ryoku/subshells/$item_id/apps-runtime

mode=${1:-}
app=${2:-}
case $app in
calculator | calendar | camera | clock | email | filemanager | files | gallery | monitor | music | notes | programs | texteditor | video | weather) ;;
*)
    echo "launch.sh: unknown app '$app'" >&2
    exit 2
    ;;
esac
[ -f "$apps/$app.qml" ] || exit 1
runner=$cache/run/$app.qml

# Write $2 to $1 only when it differs, so a running app never sees its qmldir rewritten.
put() {
    if [ ! -f "$1" ] || [ "$(cat "$1")" != "$2" ]; then
        printf '%s\n' "$2" >"$1.tmp" && mv -f "$1.tmp" "$1"
    fi
}

# Every type line of a qmldir, with its file reached through $2 (relative to the new qmldir).
forward() {
    sed -n "s#^\(\(singleton \)\{0,1\}[A-Za-z_][A-Za-z0-9_]* [0-9.]* \)\([^ /]*\.qml\)\$#\1$2/\3#p" "$1"
}

# Link every folder of $1 into $2, except the names that follow.
links() {
    from=$1 to=$2
    shift 2
    for dir in "$from"/*/; do
        dir=${dir%/}
        case " $* " in *" ${dir##*/} "*) continue ;; esac
        [ -d "$to/${dir##*/}" ] && [ ! -L "$to/${dir##*/}" ] && continue
        ln -sfn "$dir" "$to/${dir##*/}"
    done
}

# services/<name>/qmldir names one service one folder up. Where the apps have a
# slim stand-in for it, the folder's qmldir names that one instead.
slim_folders() {
    for dir in "$qml"/services/*/; do
        dir=${dir%/}
        line=$(sed -n 's#^singleton \([A-Za-z0-9_]*\) \([0-9.]*\) \.\./\([A-Za-z0-9_]*\.qml\)$#\1 \2 \3#p' "$dir/qmldir" 2>/dev/null)
        [ -n "$line" ] || continue
        set -- $line
        [ -f "$apps/services/$3" ] || continue
        out=$cache/qml/services/${dir##*/}
        [ -L "$out" ] && rm -f "$out"
        mkdir -p "$out"
        put "$out/qmldir" "singleton $1 $2 ../../apps/services/$3"
    done
}

build() {
    mkdir -p "$cache/qml/modules/common" "$cache/qml/services" "$cache/qml/ryoku" "$cache/run" || exit 1
    ln -sfn "$apps" "$cache/qml/apps"
    # Everything of the item stays reachable by the path it has in the item; only
    # the folders whose qmldir the apps replace are real folders here.
    links "$qml" "$cache/qml" apps modules services ryoku
    links "$qml/modules" "$cache/qml/modules" common
    links "$qml/modules/common" "$cache/qml/modules/common"
    links "$qml/services" "$cache/qml/services"
    slim_folders
    put "$cache/qml/modules/common/qmldir" "$(forward "$apps/modules/common/qmldir" ../../apps/modules/common)"
    put "$cache/qml/services/qmldir" "$(forward "$apps/services/qmldir" ../apps/services)"
    put "$cache/qml/qmldir" "singleton GlobalStates 1.0 apps/GlobalStates.qml"
    ln -sfn "$qml/assets" "$cache/run/assets"
    ln -sfn "$qml/translations" "$cache/run/translations"
    ln -sfn "$item/data/scripts" "$cache/run/scripts"
    put "$runner" "$(sed -n '/^\/\/@ pragma /p' "$apps/$app.qml")
// Generated by $item_id's qml/apps/ryoku/launch.sh: the qs root of the $app app.
import QtQuick
import Quickshell

Scope {
    id: root
    Component.onCompleted: {
        const component = Qt.createComponent(\"file://$cache/qml/apps/$app.qml\");
        if (component.status !== Component.Ready) {
            console.error(component.errorString());
            Qt.quit();
            return;
        }
        component.createObject(root);
    }
}"
}

ipc() {
    target=$app
    [ "$app" = camera ] && target=iiCamera # Ryoku answers "camera" itself
    [ -f "$runner" ] && qs -p "$runner" ipc call "$target" "$@" >/dev/null 2>&1
}

# Float and centre the window of process $1 at $2x$3 (or its own size) on the
# focused output, through Ryoku's window-manager seam (Hyprland and niri alike).
place() {
    command -v ryoku >/dev/null 2>&1 || return 0
    python3 - "$@" <<'PY'
import json, subprocess, sys
pid, want_w, want_h = int(sys.argv[1]), sys.argv[2], sys.argv[3]
watch = subprocess.Popen(["ryoku", "wm", "watch", "outputs", "windows"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
timer = subprocess.Popen(["sleep", "10"])
outputs, focused = {}, ""
try:
    import threading
    threading.Thread(target=lambda: (timer.wait(), watch.kill()), daemon=True).start()
    for line in watch.stdout:
        try:
            frame = json.loads(line)
        except ValueError:
            continue
        for out in frame.get("outputs") or []:
            outputs[out.get("name", "")] = out
            if out.get("focused"):
                focused = out.get("name", "")
        focused = frame.get("focusedOutput") or focused
        window = next((w for w in frame.get("windows") or [] if w.get("pid") == pid), None)
        if window is None:
            continue
        name = window.get("output") or focused
        out = outputs.get(name)
        if out is None:
            state = json.loads(subprocess.run(["ryoku", "wm", "state"], capture_output=True, text=True).stdout or "{}")
            out = next((o for o in state.get("outputs") or [] if o.get("name") == name), None)
        if out is None:
            break
        ow, oh = int(out.get("width", 0)), int(out.get("height", 0))
        w = int(want_w) if want_w.isdigit() else int(window.get("width") or 0)
        h = int(want_h) if want_h.isdigit() else int(window.get("height") or 0)
        if not (ow and oh and w and h):
            break
        # window.place does not know the bar's reserved area: a window this much smaller than the output,
        # centred, leaves 64px on every side, so it clears a bar on any edge.
        w, h = min(w, ow - 128), min(h, oh - 128)
        subprocess.run(["ryoku", "wm", "act", "window.place", str(window["id"]),
                        str((ow - w) // 2), str((oh - h) // 2), str(w), str(h), name],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        break
finally:
    watch.kill()
    timer.kill()
PY
}

# Bring the running app's window forward. Its own raise() cannot on Wayland.
focus() {
    command -v ryoku >/dev/null 2>&1 || return 0
    pids=$(qs list -p "$runner" -j 2>/dev/null | sed -n 's/.*"pid": *\([0-9][0-9]*\).*/\1/p')
    [ -n "$pids" ] || return 0
    id=$(ryoku wm state | python3 -c 'import json, sys
pids = set(map(int, sys.argv[1:]))
print(next((w["id"] for w in json.load(sys.stdin).get("windows") or [] if w.get("pid") in pids), ""))' $pids) || return 0
    [ -n "$id" ] && ryoku wm act window.focus "$id" >/dev/null 2>&1
    return 0
}

start() {
    build
    setsid qs -p "$runner" >/dev/null 2>&1 </dev/null &
    pid=$!
    [ "$1" = 1 ] && place "$pid" "$2" "$3"
    return 0
}

case $mode in
runner)
    build
    printf '%s\n' "$runner"
    ;;
open)
    [ $# -ge 6 ] || exit 2
    float=$3 width=$4 height=$5
    shift 5
    if ipc "$@"; then
        focus
        exit 0
    fi
    start "$float" "$width" "$height"
    ;;
toggle)
    ipc quit && exit 0
    start "${3:-1}" "${4:--}" "${5:--}"
    ;;
focus)
    focus
    ;;
call)
    shift 2
    ipc "$@"
    ;;
*)
    echo "usage: launch.sh open|toggle|runner|focus|call <app> ..." >&2
    exit 2
    ;;
esac
