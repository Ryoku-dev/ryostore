import QtQuick
import Quickshell
import inir
import inir.modules.iris.critical
import shell.services as Ryoku

Item {
    required property var modelData
    readonly property bool primary: Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name === modelData?.name
    Component.onCompleted: if (primary) RyokuRuntime.acquire("bar")
    Component.onDestruction: if (primary) RyokuRuntime.release("bar")
    Loader {
        active: parent.primary && !RyokuRuntime.fullActive
        sourceComponent: ShellIrisCriticalPanels {}
    }
}
