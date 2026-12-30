import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The roster strip: one leaning tile per workspace, the current one in volt, empty ones hatched.
Item {
    id: root
    property string output: ""
    readonly property var spaces: Stagehand.spacesOn(output)
    readonly property int spot: spaces.findIndex(w => w.active)
    readonly property real cell: Look.px(46)
    readonly property real gap: Look.px(5)
    implicitWidth: spaces.length * (cell + gap) - gap + Look.px(34); implicitHeight: Look.px(40)
    Behavior on implicitWidth { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    Capsule { anchors.fill: parent; rim: Look.px(3); fill: Look.void_ }
    WheelHandler { onWheel: e => Wm.cycleWorkspace(e.angleDelta.y > 0 ? -1 : 1) }
    Item {
        id: tray
        x: Look.px(17); width: parent.width - x * 2; height: Look.px(28); anchors.verticalCenter: parent.verticalCenter
        Repeater {
            model: root.spaces
            Item {
                id: cell
                required property var modelData
                required property int index
                x: index * (root.cell + root.gap); width: root.cell; height: parent.height
                readonly property bool used: modelData.occupied
                Slab { anchors.fill: parent; lean: 0.34; radius: Look.px(5); color: hov.containsMouse ? Look.rim : cell.used ? Look.shell : Look.panel }
                Pattern { visible: !cell.used; kind: "hatch"; anchors.fill: parent; anchors.leftMargin: Look.px(7); anchors.rightMargin: Look.px(7); strength: 0.10 }
                MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Wm.focusWorkspace(cell.modelData.id) }
                Slab { visible: cell.modelData.urgent; width: Look.px(9); height: width; color: Look.danger; x: parent.width - width; y: -Look.px(2) }
            }
        }
        Slab {
            id: here
            visible: root.spot >= 0
            property real to: Math.max(0, root.spot) * (root.cell + root.gap)
            x: to; width: root.cell; height: parent.height + Look.px(6); y: -Look.px(3)
            lean: 0.34; radius: Look.px(6); color: Look.voltA
            Behavior on x { NumberAnimation { duration: Look.swift; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.3, 1.3, 0.4, 1, 1, 1] } }
        }
        Repeater {
            model: root.spaces
            Say {
                required property var modelData
                required property int index
                x: index * (root.cell + root.gap); width: root.cell; height: tray.height
                horizontalAlignment: Text.AlignHCenter
                voice: "act"; size: 15; text: modelData.index ?? modelData.name
                color: index === root.spot ? Look.onVolt : modelData.occupied ? Look.paper : Look.mute
                Behavior on color { ColorAnimation { duration: Look.snap } }
            }
        }
    }
}
