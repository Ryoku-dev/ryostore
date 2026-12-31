pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.services

// A screen to open something over: clear, dimmed by `veil`, with the keys while it is open. A press on nothing and
// Escape both say `dismissed`. Its holder keeps it until `shown` ends.
PanelWindow {
    id: root

    required property bool open
    property string namespace: "ansi"
    property bool keys: true
    property real veil: 0
    property bool shown: root.open
    property list<Region> blurs
    default property alias content: room.data
    readonly property alias room: room
    signal dismissed()

    visible: root.shown || dim.opacity > 0.01
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:" + root.namespace
    WlrLayershell.keyboardFocus: root.open && root.keys && !PolkitService.active && !GlobalStates.filePickerOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur ? zone : null
    Region { id: zone; regions: root.blurs }

    Rectangle {
        id: dim
        anchors.fill: parent
        color: Tui.bg
        opacity: root.open ? root.veil : 0
        Behavior on opacity { NumberAnimation { duration: Tui.ms(200) } }
    }
    MouseArea {
        anchors.fill: parent
        enabled: root.open
        acceptedButtons: Qt.AllButtons
        onPressed: root.dismissed()
    }
    FocusScope {
        id: room
        anchors.fill: parent
        focus: true
        enabled: root.open
    }
}
