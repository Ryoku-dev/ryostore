import QtQuick
import QtQuick.Shapes
import Quickshell.Widgets
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The middle of the wheel: the agent, ringed by the volume. Scroll to change it, click to mute.
Item {
    id: root
    width: Look.px(150); height: width
    readonly property var au: Ryoku.Audio.sink?.audio ?? null
    readonly property real level: au ? Math.min(1, au.volume) : 0
    property real shown: level
    Behavior on shown { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } }
    function nudge(d) { if (au) Ryoku.Audio.setNodeVolume(Ryoku.Audio.sink, Math.max(0, Math.min(1, au.volume + d * Ryoku.Audio.volumeStep / 100))) }
    Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Mute")

    Rectangle { anchors.fill: parent; radius: width / 2; color: Look.void_; border.width: 2; border.color: Look.hair }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: Look.px(13); strokeColor: Look.rimHi; fillColor: "transparent"
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.width / 2 - Look.px(9); radiusY: radiusX; startAngle: -90; sweepAngle: 360 }
        }
        ShapePath {
            strokeWidth: Look.px(13); capStyle: ShapePath.RoundCap; fillColor: "transparent"
            strokeColor: !root.au || root.au.muted ? Look.mute : root.au.volume > 1.005 ? Look.orange : Look.voltA
            PathAngleArc { centerX: root.width / 2; centerY: root.height / 2; radiusX: root.width / 2 - Look.px(9); radiusY: radiusX; startAngle: -90; sweepAngle: 360 * root.shown }
        }
    }
    // words printed round the ring
    Repeater {
        model: (I18n.tr("Volume") + "  ").repeat(3).toUpperCase().split("")
        Item {
            required property string modelData
            required property int index
            anchors.fill: parent; rotation: 18 + index * 360 / ((I18n.tr("Volume") + "  ").length * 3)
            Say { anchors.horizontalCenter: parent.horizontalCenter; y: Look.px(3); voice: "micro"; size: 10; text: parent.modelData; color: "#0a0a0a" }
        }
    }
    ClippingRectangle {
        anchors.fill: parent; anchors.margins: Look.px(19); radius: width / 2; color: Agents.accent
        Pattern { anchors.fill: parent; kind: "hatch"; strength: 0.12 }
        Image {
            id: art
            // every face picture has its head at the same place
            width: parent.width / 0.68; height: width * 1.25
            x: parent.width / 2 - width * 0.56; y: parent.height / 2 - height * 0.42
            source: Agents.current.id ? Qt.resolvedUrl("../../../select/faces/" + Agents.current.id + ".webp") : ""
            asynchronous: true; mipmap: true
            scale: hov.containsMouse ? 1.07 : 1
            Behavior on scale { NumberAnimation { duration: Look.swift; easing.type: Easing.OutCubic } }
        }
        Icon { anchors.centerIn: parent; visible: art.status !== Image.Ready; name: "person"; size: 60; color: "#ffffff" }
        Rectangle { visible: !!root.au && root.au.muted; anchors.fill: parent; color: "#99000000"; Icon { anchors.centerIn: parent; name: "volume_off"; size: 44; color: "#ffffff" } }
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: -Look.px(6)
        width: pill.implicitWidth + Look.px(20); height: Look.px(24); radius: height / 2; color: Look.void_; border.width: Look.px(2); border.color: Look.rim
        Row {
            id: pill; anchors.centerIn: parent; spacing: Look.px(4)
            Icon { anchors.verticalCenter: parent.verticalCenter; name: !root.au || root.au.muted ? "volume_off" : "volume_up"; size: 14 }
            Say { anchors.verticalCenter: parent.verticalCenter; voice: "digits"; size: 15; text: Math.round((root.au?.volume ?? 0) * 100) }
        }
    }
    MouseArea {
        id: hov
        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onClicked: if (root.au) root.au.muted = !root.au.muted
        onWheel: w => root.nudge(w.angleDelta.y > 0 ? 1 : -1)
    }
}
