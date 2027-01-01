/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import shell.services as Ryoku
import "../../../ryoku"
import "../../../services"
import "../../../modules/dock"

// Ryoku modular dock controller (`pyromaniac-dock`).
// Loaded by UniversalDockHost when Dock.design === "pyromaniac-dock".
Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: panel

    width: 0
    height: 0

    Component.onCompleted: Runtime.dockHostedExternally = true
    Component.onDestruction: Runtime.dockHostedExternally = false

    RyokuAdapter {}

    DockPanel {
        id: panel
        targetScreen: root.screen
        surfaceVisible: root.surfaceVisible
        stageEditing: root.stageEditing
        hostDock: Ryoku.Dock
        autohide: !!(Ryoku.Dock && Ryoku.Dock.cfg("autohide", false))
        showLabels: !(Ryoku.Dock && Ryoku.Dock.cfg("labels", true) === false)
        offsetForCity: true
    }
}
