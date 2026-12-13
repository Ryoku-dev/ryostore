import QtQuick
import Quickshell
import "../../../dock" as Design
import "../../../shared" as Lifecycle

Scope {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: dock.surface

    Component.onCompleted: {
        Lifecycle.Runtime.dockUsers++;
        Design.Runtime.users++;
    }
    Component.onDestruction: Qt.callLater(() => {
        Lifecycle.Runtime.dockUsers--;
        Design.Runtime.users--;
    })

    Design.Dock {
        id: dock
        targetScreen: root.screen
        surfaceVisible: root.surfaceVisible
        stageEditing: root.stageEditing
    }
}
