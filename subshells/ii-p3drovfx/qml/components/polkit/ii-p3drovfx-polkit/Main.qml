import QtQuick
import Quickshell
import "../../../ryoku"

// ii's authentication prompt. Ryoku's daemon stays the polkit agent; the
// PolkitService adapter feeds upstream's prompt from it.
Scope {
    id: root

    PanelClaim {
        name: "polkit"
        path: "modules/ii/polkit/Polkit.qml"
    }
}
