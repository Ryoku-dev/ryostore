pragma Singleton
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Ryoku adapter: the clipboard history is Ryoku's. The Ryoku daemon watches the
// selection and keeps the history (Ryoku.Clipboard), so this shell never starts a
// watcher of its own. `watching` is true while that history is reachable (the daemon's
// bus is connected).
Singleton {
    id: root

    readonly property bool available: Bus.connected
    readonly property bool watching: root.available
}
