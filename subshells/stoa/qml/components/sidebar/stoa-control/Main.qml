import QtQuick
import Ryoku.Ui.Singletons
import "../../../kit"

// The control sheet. Ryoku owns the window on the right edge; this draws the printed sheet inside it.
Item {
    id: root
    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    signal closeRequested()
    implicitWidth: Math.min(Look.px(470), availableWidth || Look.px(470))
    implicitHeight: availableHeight || Look.px(900)
    property bool shown: false                  // the sheet exists from opening until it has slid out
    onActiveChanged: if (active) { shown = true; drop.stop() } else drop.restart()
    Component.onCompleted: if (active) shown = true
    Timer { id: drop; interval: 300; onTriggered: root.shown = false }
    Loader {
        anchors.fill: parent; active: root.shown; focus: true
        sourceComponent: Sheet { open: root.active; onCloseRequested: root.closeRequested() }
        onLoaded: item.forceActiveFocus()
    }
}
