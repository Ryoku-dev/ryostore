import QtQuick
import Quickshell
import nomarchy
import shell.services as Ryoku

Item {
    required property var modelData
    readonly property bool primary: Ryoku.Screens.uniqueByName(Quickshell.screens)[0]?.name === modelData?.name
    Component.onCompleted: if (primary) Runtime.acquire("full")
    Component.onDestruction: if (primary) Runtime.release("full")
}
