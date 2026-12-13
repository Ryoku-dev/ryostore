import QtQuick
import Quickshell
import inir
import shell.services as Ryoku

Item {
    required property var modelData
    readonly property bool primary: Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name === modelData?.name
    Component.onCompleted: if (primary) RyokuRuntime.acquire("full")
    Component.onDestruction: if (primary) RyokuRuntime.release("full")
}
