import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The control menu. Ryoku owns the window on the right edge; this draws the drawer inside it.
Item {
    id: root
    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    signal closeRequested()

    implicitWidth: Math.min(Look.px(560), availableWidth || Look.px(560))
    implicitHeight: availableHeight || Look.px(900)

    property bool shown: false       // content exists from opening until the close animation ends
    onActiveChanged: if (active) { shown = true; drop.stop() } else drop.restart()
    Component.onCompleted: if (active) shown = true
    Timer { id: drop; interval: 260; onTriggered: root.shown = false }

    Loader {
        anchors.fill: parent
        active: root.shown
        focus: true
        sourceComponent: Drawer {
            screen: root.screen
            open: root.active
            onCloseRequested: root.closeRequested()
        }
        onLoaded: item.forceActiveFocus()
    }
}
