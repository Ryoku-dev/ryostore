import QtQuick
import Quickshell
import "../../../ryoku"

// Waffle's authentication prompt (Windows' credential dialog). Ryoku's daemon
// stays the polkit agent; the PolkitService adapter feeds upstream's prompt.
Scope {
    id: root

    PanelClaim {
        name: "wPolkit"
        path: "modules/waffle/polkit/WafflePolkit.qml"
    }
}
