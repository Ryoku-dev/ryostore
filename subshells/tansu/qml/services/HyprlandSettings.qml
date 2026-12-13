pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: Ryoku owns the window manager's options on every window manager
// (Ryoku Settings -> Windows), so this shell neither reads nor writes them. The bar, the
// dock and the overview still ask for a few by upstream's names (the outer gap they keep
// clear of, the overview's layout); each answers with the value upstream's own config
// ships (hypr/hyprland/general.lua), or the caller's fallback for a key it never set.
// set() / reset() change nothing. `linked` and `isLua` are false: no override file exists.
Singleton {
    id: root

    // Upstream's shipped values for the options its files read.
    readonly property var values: ({
        "general.gaps_in": "4",
        "general.gaps_out": "5",
        "general.border_size": "1",
        "general.resize_on_border": "1",
        "general.allow_tearing": "1",
        "decoration.rounding": "22",
        "decoration.blur.enabled": "1",
        "decoration.blur.size": "1",
        "decoration.blur.passes": "3",
        "decoration.shadow.enabled": "1",
        "decoration.dim_inactive": "1",
        "animations.enabled": "1",
        "dwindle.preserve_split": "1"
    })

    readonly property bool loaded: true
    readonly property bool isLua: false
    readonly property bool linked: false

    signal applied(string path)

    function raw(path) {
        return root.values[path]
    }

    function num(path, fallback) {
        const n = Number(root.values[path])
        return isFinite(n) && root.values[path] !== undefined ? n : (fallback === undefined ? 0 : fallback)
    }

    function bool(path) {
        const v = root.values[path]
        return v === "1" || v === "true"
    }

    function str(path, fallback) {
        const v = root.values[path]
        return v === undefined ? (fallback || "") : v
    }

    function refresh() {
    }

    function set(path, type, value) {
    }

    function reset(path) {
    }

    function resetAll() {
    }
}
