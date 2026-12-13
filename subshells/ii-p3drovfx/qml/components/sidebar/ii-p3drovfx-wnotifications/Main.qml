import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/waffle/notificationCenter"

// Waffle's notification centre as Ryoku's control menu (Super+Escape): the
// notification list with focus assist above the calendar, full height at the
// right edge, sliding in from the side as upstream's window does. Ryoku keeps
// the notification server; the item's Notifications seam lists the same ones.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property bool ready: PanelHost.booted
    readonly property string placement: "right"

    signal closeRequested()

    implicitWidth: content.item ? content.item.implicitWidth : 0
    implicitHeight: root.availableHeight

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    Loader {
        id: content
        anchors.fill: parent
        active: root.ready && root.active
        focus: root.active
        sourceComponent: NotificationCenterContent {
            focus: true
            onClosed: root.closeRequested()
        }
    }
}
