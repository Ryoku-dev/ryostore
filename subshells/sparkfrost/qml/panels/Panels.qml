pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// Hosts the dropdown panels. One transparent layer per screen; only the panel
// itself takes input. A click anywhere else closes it.
Scope {
    id: root

    Variants {
        model: Quickshell.screens

        PanelHost {
            required property var modelData
            targetScreen: modelData
        }
    }
}
