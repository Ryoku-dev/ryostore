import QtQuick
import "../common"
import "../services"
import "../launcher"

// One program or game in the dock. It grows towards the pointer, hops while
// it starts, and has a light for each open window, a line under the one in
// front.
Item {
    id: root

    required property string key
    property var plate: null
    property int place: 0
    property bool over: false

    readonly property var item: Docked.itemOf(root.key)
    readonly property var wins: Docked.open[root.key] ?? []
    readonly property bool front: Docked.frontKey === root.key
    readonly property bool game: root.item.kind === "game"
    readonly property string state_: root.game ? Hikari.stateOf(root.key.slice(5)) : ""
    readonly property bool upright: root.plate.upright
    readonly property string edge: root.plate.edge
    readonly property real seat: root.plate.first + root.place * root.plate.cell
    readonly property bool lifted: root.plate.dragged === root.key

    property real along: root.seat
    Behavior on along {
        enabled: root.plate.settled && Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    readonly property real now: root.lifted ? root.plate.carried - root.plate.cell / 2 : root.along
    x: root.upright ? 0 : root.now
    y: root.upright ? root.now : 0
    z: root.lifted ? 2 : 0
    width: root.upright ? root.plate.depth : root.plate.cell
    height: root.upright ? root.plate.cell : root.plate.depth

    Accessible.role: Accessible.Button
    Accessible.name: root.item.title
    Accessible.onPressAction: root.press()

    // Born after the dock itself, it comes up out of the plate.
    property real born: 1
    Component.onCompleted: if (root.plate.settled && Theme.k > 0)
        arrive.start()
    NumberAnimation {
        id: arrive
        target: root
        property: "born"
        from: 0
        to: 1
        duration: Theme.t300
        easing.type: Easing.OutBack
    }

    // ── Starting: a few hops, or until its window is there.
    property real hop: 0
    onWinsChanged: if (root.wins.length > 0)
        hops.stop()
    SequentialAnimation {
        id: hops
        loops: 4
        onStopped: land.restart()
        NumberAnimation {
            target: root
            property: "hop"
            to: 1
            duration: 230
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root
            property: "hop"
            to: 0
            duration: 230
            easing.type: Easing.InQuad
        }
        PauseAnimation {
            duration: 260
        }
    }
    NumberAnimation {
        id: land
        target: root
        property: "hop"
        to: 0
        duration: Theme.quick
    }
    function press() {
        if (Docked.press(root.key) === "start") {
            sheen.play();
            if (Theme.k > 0)
                hops.restart();
        }
    }

    readonly property real swell: root.lifted ? 0.7 : root.plate.swell(root.now + root.plate.cell / 2)
    readonly property real rise: root.swell * root.plate.size * 0.10 + root.hop * 9

    Item {
        id: icon
        width: root.plate.size
        height: width
        x: (root.width - width) / 2 + (root.edge === "left" ? root.rise + 3 : root.edge === "right" ? -root.rise - 3 : 0)
        y: (root.height - height) / 2 + (root.edge === "bottom" ? -root.rise - 3 : root.edge === "top" ? root.rise + 3 : 0)
        scale: (1 + 0.30 * root.swell) * root.born * (tap.pressed && !root.lifted ? 0.94 : 1)
        transformOrigin: root.edge === "bottom" ? Item.Bottom : root.edge === "top" ? Item.Top : root.edge === "left" ? Item.Left : Item.Right
        opacity: root.state_ === "launching" ? 0.72 + 0.28 * Math.sin(pulse.t * 4) : 1

        Pulse {
            id: pulse
            anchors.fill: parent
            want: root.state_ === "launching"
        }
        AppIcon {
            anchors.fill: parent
            anchors.margins: root.game ? 3 : 1
            size: width
            item: root.item
            lit: root.over
        }
        // A game's cover has a frame of its own.
        Repeater {
            model: root.game ? 8 : 0
            Rectangle {
                required property int index
                readonly property bool across: index < 4
                width: across ? 9 : 2
                height: across ? 2 : 9
                x: index % 2 === 0 ? 0 : icon.width - width
                y: index % 4 < 2 ? 0 : icon.height - height
                color: root.state_ !== "" || root.front ? Theme.accent : Theme.khaki
            }
        }
        Item {
            anchors.fill: parent
            clip: true
            Sheen {
                id: sheen
                color: Qt.rgba(1, 0.98, 0.9, 0.3)
            }
        }
    }

    // ── Its windows
    Item {
        id: lights
        readonly property real foot: 6
        x: root.edge === "left" ? lights.foot : root.edge === "right" ? root.width - lights.foot : root.width / 2
        y: root.edge === "top" ? lights.foot : root.edge === "bottom" ? root.height - lights.foot : root.height / 2
        rotation: root.upright ? 90 : 0

        Rectangle {
            anchors.centerIn: parent
            width: root.front ? 22 : 0
            height: 4
            visible: width > 2
            antialiasing: true
            // Dark about it: it may lie on snow or on the sun.
            border.width: 1
            border.color: Theme.deepest
            color: Theme.ryoku || root.over ? Theme.select : Theme.accent
            Behavior on width {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
        }
        Row {
            anchors.centerIn: parent
            spacing: 3
            visible: !root.front
            Repeater {
                model: Math.min(3, root.wins.length)
                Rectangle {
                    width: 6
                    height: 6
                    rotation: 45
                    antialiasing: true
                    border.width: 1
                    border.color: Theme.deepest
                    color: root.over ? Theme.select : Theme.accent
                }
            }
        }
    }

    MouseArea {
        id: tap
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        property real from: 0
        property bool moved: false
        function along(e) {
            const p = tap.mapToItem(root.plate, e.x, e.y);
            return root.upright ? p.y : p.x;
        }
        onPressed: e => {
            tap.from = tap.along(e);
            tap.moved = false;
        }
        onPositionChanged: e => {
            if (!(tap.pressedButtons & Qt.LeftButton) || !Docked.pinned(root.key))
                return;
            const at = tap.along(e);
            if (tap.moved || Math.abs(at - tap.from) > 9) {
                tap.moved = true;
                root.plate.carry(root.key, at);
            }
        }
        onReleased: root.plate.dragged = ""
        onCanceled: root.plate.dragged = ""
        onClicked: e => {
            if (tap.moved)
                return;
            if (e.button === Qt.RightButton)
                root.plate.asked("menu", root.key, root.seat + root.plate.cell / 2);
            else if (e.button === Qt.MiddleButton)
                Docked.again(root.key);
            else
                root.press();
        }
        onWheel: w => {
            const n = notches.take(w);
            if (n !== 0)
                Docked.turnWindow(root.key, n > 0 ? -1 : 1);
        }
        Notches {
            id: notches
        }
    }
}
