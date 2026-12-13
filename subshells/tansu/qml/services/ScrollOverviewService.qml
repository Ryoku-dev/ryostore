pragma Singleton
import QtQuick
import Quickshell

// Ryoku adapter: upstream's "Scroll" overview style drives a compositor plugin this shell
// would have to install and load itself. A RyoStore item does neither, so the plugin is
// never available: run() always takes its fallback (the shell's own overview board),
// dispatch() and applyConfig() do nothing.
Singleton {
    id: root

    readonly property bool available: false
    readonly property bool checked: true
    readonly property bool loading: false
    readonly property string loadLog: ""

    function dispatch(action) {
    }

    function run(action, fallback) {
        if (fallback)
            fallback()
    }

    function refresh() {
    }

    function recheck() {
    }

    function applyConfig() {
    }
}
