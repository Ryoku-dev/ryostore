import QtQuick
import "../common"

// The slider of a row of games (GameStrip.qml), with an arrow at each end:
// a hairline, and on it a handle as long as the part in sight.
Item {
    id: root

    property var strip: null
    readonly property bool useful: root.strip?.more ?? false
    readonly property real share: root.strip && root.strip.end > 0 ? Math.max(0, Math.min(1, root.strip.pos / root.strip.end)) : 0

    implicitWidth: 236
    implicitHeight: 26
    visible: root.useful

    component Arrow: Item {
        id: arrow
        property int way: 1
        // Still somewhere to go.
        readonly property bool open: root.strip ? (arrow.way < 0 ? root.strip.goal > 1 : root.strip.goal < root.strip.end - 1) : false
        width: 28
        height: root.height
        opacity: arrow.open ? 1 : 0.3
        Accessible.role: Accessible.Button
        Accessible.name: arrow.way < 0 ? "<" : ">"
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Icon {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: tip.containsMouse && arrow.open ? arrow.way * 2 : 0
            name: arrow.way < 0 ? "chevronLeft" : "chevronRight"
            size: 16
            color: tip.containsMouse && arrow.open ? Theme.select : Theme.text2
            Behavior on anchors.horizontalCenterOffset {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
        MouseArea {
            id: tip
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            // Almost a whole view: one cover stays, to know where you are.
            onClicked: root.strip.step(arrow.way * Math.max(1, root.strip.across - 1))
            onWheel: w => root.strip.wheel(w)
        }
    }
    Arrow {
        way: -1
    }
    Arrow {
        x: root.width - width
    }

    Item {
        id: track
        x: 32
        width: root.width - 64
        height: root.height
        readonly property bool lit: grip.containsMouse || grip.pressed

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 1
            color: Theme.hairlineStrong
        }
        Rectangle {
            id: handle
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(30, Math.min(track.width, track.width * (root.strip?.across ?? 1) / Math.max(1, root.strip?.count ?? 1)))
            height: track.lit ? 4 : 3
            radius: Theme.ryoku ? 0 : 2
            x: (track.width - width) * root.share
            color: track.lit ? Theme.select : Theme.accent
            Behavior on color {
                ColorAnimation {
                    duration: Theme.t200
                }
            }
            // Frost: a star on it. Ryoku: the sun.
            Star {
                visible: !Theme.ryoku
                anchors.centerIn: parent
                size: track.lit ? 18 : 14
                color: Theme.select
                glow: 0.5
                Behavior on size {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
            }
            Rectangle {
                visible: Theme.ryoku
                anchors.centerIn: parent
                width: 10
                height: 10
                radius: 5
                scale: track.lit ? 1.25 : 1
                color: Theme.accent
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
        MouseArea {
            id: grip
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            // Where on the handle it was taken; off it, by the middle.
            property real held: 0
            function pull(x) {
                const way = track.width - handle.width;
                if (way > 0)
                    root.strip.slide((x - grip.held) / way);
            }
            onPressed: mouse => {
                const on = mouse.x >= handle.x && mouse.x <= handle.x + handle.width;
                grip.held = on ? mouse.x - handle.x : handle.width / 2;
                grip.pull(mouse.x);
            }
            onPositionChanged: mouse => {
                if (grip.pressed)
                    grip.pull(mouse.x);
            }
            onReleased: root.strip.rest()
            onCanceled: root.strip.rest()
            onWheel: w => root.strip.wheel(w)
        }
    }
}
