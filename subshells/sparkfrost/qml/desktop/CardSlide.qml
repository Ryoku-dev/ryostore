import QtQuick
import "../common"

// The slider of a drawer's list, standing: a thread, on it a stretch as long
// as the part in sight with a star or the sun in its middle, an arrow at each
// end. The list glides after the wheel, the arrows and the slider alike.
Item {
    id: root

    required property Flickable list
    property real row: 52

    readonly property real end: Math.max(0, root.list.contentHeight - root.list.height)
    readonly property bool useful: root.end > 1
    readonly property real share: root.end > 0 ? Math.max(0, Math.min(1, root.list.contentY / root.end)) : 0
    // Where it is going to be.
    property real goal: 0
    property real speed: 0
    implicitWidth: 22
    visible: root.useful

    function within(y) {
        return Math.max(0, Math.min(root.end, y));
    }
    function go(y) {
        root.goal = root.within(y);
    }
    function wheel(w) {
        w.accepted = true;
        const fine = w.pixelDelta.y, d = w.angleDelta.y;
        // A wheel's whole notch is two lines; a touchpad says how far.
        root.go(root.goal - (d !== 0 && d % 120 === 0 ? d / 120 * 2 * root.row : fine !== 0 ? fine * 1.3 : d / 120 * 2 * root.row));
    }
    // Moved by a finger, or read again: it is where it is.
    function settle() {
        root.speed = 0;
        root.goal = root.within(root.list.contentY);
    }
    onEndChanged: Qt.callLater(() => root.goal = root.within(root.goal))
    Connections {
        target: root.list
        function onMovementEnded() {
            root.settle();
        }
    }
    FrameAnimation {
        running: root.visible && !root.list.moving && (Math.abs(root.goal - root.list.contentY) > 0.2 || Math.abs(root.speed) > 4)
        onTriggered: {
            if (Theme.k <= 0) {
                root.list.contentY = root.goal;
                root.speed = 0;
                return;
            }
            // Solved, not stepped: the same way at 60 and at 240.
            const dt = Math.min(0.04, frameTime), w = 16 / Theme.k;
            const off = root.list.contentY - root.goal, b = root.speed + w * off, fade = Math.exp(-w * dt);
            root.speed = (b - w * (off + b * dt)) * fade;
            root.list.contentY = root.goal + (off + b * dt) * fade;
        }
    }

    component Arrow: Item {
        id: arrow
        property int way: 1
        readonly property bool more: arrow.way < 0 ? root.goal > 1 : root.goal < root.end - 1
        width: root.width
        height: 22
        opacity: arrow.more ? 1 : 0.3
        Accessible.role: Accessible.Button
        Accessible.name: arrow.way < 0 ? "↑" : "↓"
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Icon {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: tip.containsMouse && arrow.more ? arrow.way * 2 : 0
            rotation: arrow.way < 0 ? 180 : 0
            name: "chevronDown"
            size: 14
            color: tip.containsMouse && arrow.more ? Theme.select : Theme.text2
            Behavior on anchors.verticalCenterOffset {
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
            // Almost a whole view: one line stays, to know where you are.
            onClicked: root.go(root.goal + arrow.way * Math.max(root.row, root.list.height - root.row))
        }
    }
    Arrow {
        way: -1
    }
    Arrow {
        y: root.height - height
    }

    Item {
        id: track
        y: 26
        width: root.width
        height: root.height - 52
        readonly property bool lit: grip.containsMouse || grip.pressed

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 1
            height: parent.height
            color: Theme.hairlineStrong
        }
        Rectangle {
            id: handle
            anchors.horizontalCenter: parent.horizontalCenter
            width: track.lit ? 4 : 3
            height: Math.max(34, Math.min(track.height, track.height * root.list.visibleArea.heightRatio))
            radius: Theme.ryoku ? 0 : 2
            y: (track.height - height) * root.share
            color: track.lit ? Theme.select : Theme.accent
            Behavior on color {
                ColorAnimation {
                    duration: Theme.t200
                }
            }
            CardBead {
                anchors.centerIn: parent
                lit: track.lit
            }
        }
        MouseArea {
            id: grip
            anchors.fill: parent
            hoverEnabled: true
            // Held, it is the list that moves, not the card.
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            property real held: 0
            function pull(y) {
                const way = track.height - handle.height;
                if (way <= 0)
                    return;
                root.speed = 0;
                root.go((y - grip.held) / way * root.end);
                root.list.contentY = root.goal;
            }
            onPressed: m => {
                const on = m.y >= handle.y && m.y <= handle.y + handle.height;
                grip.held = on ? m.y - handle.y : handle.height / 2;
                if (on)
                    grip.pull(m.y);
                else
                    root.go((m.y - grip.held) / Math.max(1, track.height - handle.height) * root.end);
            }
            onPositionChanged: m => {
                if (grip.pressed)
                    grip.pull(m.y);
            }
        }
    }
}
