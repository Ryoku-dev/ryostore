import QtQuick
import inir
import shell.services as Ryoku

Item {
    id: root

    required property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: host.item?.surface ?? null

    width: 0
    height: 0

    // The complete subshell draws the dock of the family that is on, inside its panels; a second one here would double it.
    Loader {
        id: host
        active: !RyokuRuntime.fullActive
        sourceComponent: Surface {
            screen: root.screen
            surfaceVisible: root.surfaceVisible
            frameReserves: Ryoku.Config.barStyle === "iris"
        }
    }
    Component.onCompleted: RyokuRuntime.acquire("dock")
    Component.onDestruction: RyokuRuntime.release("dock")
}
