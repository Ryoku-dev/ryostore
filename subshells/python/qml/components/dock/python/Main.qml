import QtQuick
import "../../.."
import "../../../dock"

Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: dock.surface

    Component.onCompleted: Runtime.dockUsers++
    Component.onDestruction: Qt.callLater(function() { Runtime.dockUsers--; })

    width: 0
    height: 0

    PythonDock {
        id: dock
        targetScreen: root.screen
        surfaceVisible: root.surfaceVisible
        stageEditing: root.stageEditing
    }
}
