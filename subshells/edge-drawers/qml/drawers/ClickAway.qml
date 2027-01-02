import QtQuick
import Quickshell
import Quickshell.Wayland
import "layout.js" as Layout

// An unseen window around an open drawer, which takes a click anywhere else.
// (Hyprland's own focus grab ends whenever it looks at the focus again, as when
// a notification comes, and the drawer would close with it.) The strips stay
// free, so that another drawer can be looked at meanwhile.
PanelWindow {
    id: away

    required property var drawer     // the drawer's window
    required property Item area      // its open drawer, in that window
    required property var svc
    readonly property alias hole: hole
    signal clicked()

    screen: away.drawer.screen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "edge-drawers-away"
    mask: Region {
        item: all
        Region { item: hole; intersection: Intersection.Subtract }
        Region { regions: strips.instances; intersection: Intersection.Subtract }
    }
    Variants {
        id: strips
        model: !away.visible ? [] : away.svc.drawers.filter(d => d.isOn)
        Region {
            required property var modelData
            readonly property string edge: modelData.edge
            readonly property var zone: away.svc.segmentsOn(edge, Layout.vertical(edge) ? away.height : away.width)[modelData.drawerId] || { pos: 0, len: 0 }
            readonly property var r: Layout.box(edge, zone.pos, zone.len, 0, modelData.zoneDepth, away.width, away.height)
            x: r.x; y: r.y; width: r.w; height: r.h
        }
    }

    MouseArea {
        id: all
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onReleased: away.clicked()
    }
    // Where the drawer is. Its window lies along its edge, past this one by the
    // frame's rim.
    Item {
        id: hole
        readonly property real rim: away.drawer.rim
        readonly property string edge: away.drawer.edge
        x: away.area.x + (hole.edge === "right" ? away.width - away.drawer.width + hole.rim : hole.edge === "left" ? -hole.rim : 0)
        y: away.area.y + (hole.edge === "bottom" ? away.height - away.drawer.height + hole.rim : hole.edge === "top" ? -hole.rim : 0)
        width: away.area.width
        height: away.area.height
    }
}
