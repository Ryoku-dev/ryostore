import QtQuick
import Quickshell
import Quickshell.Wayland

// Keeps an edge of the screen free of windows without drawing anything. Kept apart from what is drawn there,
// so the stage and the bar never push each other aside.
PanelWindow {
    id: root
    property bool top: false
    property real tall: 0
    visible: tall > 0
    color: "transparent"
    anchors { left: true; top: true; right: root.top; bottom: !root.top }
    implicitWidth: 1; implicitHeight: 1
    exclusiveZone: tall
    mask: Region {}
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "eridu-reserve"
}
