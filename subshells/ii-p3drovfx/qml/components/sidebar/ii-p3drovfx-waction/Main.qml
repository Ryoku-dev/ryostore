import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/waffle/actionCenter"

// Waffle's Action Center as Ryoku's control menu (Super+Escape): the media pane,
// the quick toggles with their Wi-Fi, Bluetooth, volume, night light, screen
// shader, EasyEffects and idle pages, the brightness and volume sliders and the
// battery footer. Ryoku's panel holds it at the top right; the content is
// upstream's own and slides in from the bar edge as upstream's window does.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    // ii's singletons build on an event-loop turn of their own (see PanelClaim)
    readonly property bool ready: PanelHost.booted
    readonly property string placement: "top-right"

    signal closeRequested()

    implicitWidth: content.item ? content.item.implicitWidth : 0
    implicitHeight: content.item ? Math.min(root.availableHeight, content.item.implicitHeight) : 0

    Component.onCompleted: {
        if (!root.ready)
            Qt.callLater(() => PanelHost.boot());
    }

    Loader {
        id: content
        anchors.fill: parent
        active: root.ready && root.active
        focus: root.active
        sourceComponent: ActionCenterContent {
            focus: true
            onClosed: root.closeRequested()
        }
    }
}
