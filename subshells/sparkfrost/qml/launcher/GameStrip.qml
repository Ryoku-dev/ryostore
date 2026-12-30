pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// All the games side by side, by their covers. The wheel, a drag, the arrows
// and the slider (StripBar.qml) all pull the same weight on a spring, so it
// never starts or stops short and always comes to rest on a whole cover.
// Used by the launcher and by the dock.
Item {
    id: root

    property var games: []
    property real cell: 118
    // The picked one; its frame shows when `framed`.
    property int at: 0
    property bool framed: true
    property bool dim: false
    property int epoch: 0
    // Say which of them run.
    property bool badges: false
    // The pointer moved over one; it rests on one after the row has moved.
    signal hovered(int index, point where)
    signal settled(int index)
    signal chosen(int index, int button)

    readonly property int count: root.games?.length ?? 0
    readonly property int across: Math.max(1, Math.round(root.width / Math.max(1, root.cell)))
    readonly property real end: Math.max(0, root.count * root.cell - root.width)
    readonly property bool more: root.end > 1
    // The first cover in sight, where the row is going.
    readonly property int first: Math.round(root.goal / root.cell)

    // ── The weight
    property real pos: 0
    property real goal: 0
    property real speed: 0
    // Held by the pointer: the row, or the slider's handle.
    property bool held: false
    property bool slid: false
    readonly property bool moving: mover.running || root.held

    function within(x) {
        return Math.max(0, Math.min(root.end, x));
    }
    function snap(x) {
        const to = Math.round(root.within(x) / root.cell) * root.cell;
        return Math.round(root.within(to));
    }
    function go(x) {
        root.goal = x;
        if (Theme.k <= 0) {
            root.pos = x;
            root.speed = 0;
        }
    }
    // By whole covers.
    function step(by) {
        const to = root.snap(root.goal + by * root.cell);
        // Against an end it gives a little and comes back.
        if (to === root.goal && root.more && Theme.k > 0 && Math.abs(root.pos - to) < 1)
            root.speed = Math.sign(by) * root.cell * 2.5;
        root.go(to);
    }
    // Brings a cover into sight, no further than needed.
    function show(i) {
        const x = i * root.cell;
        if (x < root.goal - 1)
            root.go(root.snap(x));
        else if (x + root.cell > root.goal + root.width + 1)
            root.go(root.snap(x + root.cell - root.width));
    }
    function reset() {
        root.held = root.slid = false;
        root.speed = 0;
        root.pos = root.goal = 0;
    }
    // To a share of the whole way, for the slider.
    function slide(share) {
        root.slid = true;
        root.go(Math.max(0, Math.min(1, share)) * root.end);
    }
    function rest() {
        root.slid = false;
        root.go(root.snap(root.goal));
    }
    function wheel(w) {
        w.accepted = true;
        const fine = Math.abs(w.pixelDelta.x) > Math.abs(w.pixelDelta.y) ? w.pixelDelta.x : w.pixelDelta.y;
        const d = Math.abs(w.angleDelta.x) > Math.abs(w.angleDelta.y) ? w.angleDelta.x : w.angleDelta.y;
        // Whole notches are a wheel's, though some systems add pixels to them.
        if (d !== 0 && d % 120 === 0) {
            root.step(-Math.round(d / 120) * 2);
            return;
        }
        // A touchpad or a fine wheel: as far as it says, then a whole cover.
        root.go(root.within(root.goal - (fine !== 0 ? fine * 1.4 : d / 120 * 2 * root.cell)));
        lull.restart();
    }
    Timer {
        id: lull
        interval: 140
        onTriggered: if (!root.held && !root.slid)
            root.rest()
    }

    // Games came or went, or another width.
    onEndChanged: Qt.callLater(root.fit)
    function fit() {
        if (root.held)
            return;
        root.goal = root.snap(root.goal);
        if (!mover.running)
            root.pos = root.goal;
    }

    FrameAnimation {
        id: mover
        running: root.visible && !root.held && (Math.abs(root.goal - root.pos) > 0.2 || Math.abs(root.speed) > 4)
        onTriggered: {
            if (Theme.k <= 0) {
                root.pos = root.goal;
                root.speed = 0;
                return;
            }
            // Solved, not stepped: the same way at 60, at 240 and after a
            // late frame.
            const dt = Math.min(0.04, frameTime), w = 13 / Theme.k;
            const off = root.pos - root.goal, b = root.speed + w * off, fade = Math.exp(-w * dt);
            root.speed = (b - w * (off + b * dt)) * fade;
            root.pos = root.goal + (off + b * dt) * fade;
        }
        onRunningChanged: if (!mover.running)
            Qt.callLater(root.land)
    }
    function land() {
        if (mover.running || root.held)
            return;
        root.speed = 0;
        root.pos = root.goal;
        const i = hand.under();
        if (i >= 0 && (hand.strayed || root.at < root.first || root.at >= root.first + root.across))
            root.settled(i);
        hand.strayed = false;
    }

    // ── The covers
    // A few more than fit, each taking the next place when it leaves at the
    // other end. Every place is counted from the start of the row, so a cover
    // and its frame cannot part (a ListView moves its own origin).
    readonly property int pool: Math.min(root.count, root.across + 5)
    readonly property int base: Math.max(0, Math.floor(root.pos / Math.max(1, root.cell)) - 2)

    Item {
        id: box
        anchors.fill: parent
        clip: true

        Item {
            id: row
            x: -root.pos
            height: box.height

            Repeater {
                model: root.pool
                delegate: Item {
                    id: slot
                    required property int index
                    readonly property int place: root.base + (((slot.index - root.base) % root.pool) + root.pool) % root.pool
                    readonly property var item: root.games[slot.place] ?? null
                    readonly property string state_: root.badges && slot.item ? Hikari.stateOf(slot.item.game.key) : ""
                    readonly property bool open: root.badges && (slot.state_ !== "" || Apps.windowsOf(slot.item).length > 0)
                    // How much of it is in sight: it comes out of the dark at the ends.
                    readonly property real seen: Math.max(0, Math.min(1, (slot.x + slot.width - root.pos) / slot.width, (root.pos + root.width - slot.x) / slot.width))
                    visible: slot.item !== null
                    x: slot.place * root.cell
                    width: Math.max(1, root.cell)
                    height: box.height
                    Accessible.role: Accessible.Button
                    Accessible.name: slot.item?.title ?? ""

                    GameCover {
                        anchors.fill: parent
                        item: slot.item
                        picked: root.framed && root.at === slot.place
                        opacity: 0.15 + 0.85 * slot.seen
                        scale: 0.94 + 0.06 * slot.seen
                    }
                    // It runs.
                    Rectangle {
                        visible: slot.open
                        x: 11
                        y: 11
                        width: word.width + 14
                        height: 18
                        color: Theme.alpha(Theme.deepest, 0.88)
                        border.width: 1
                        border.color: Theme.accent
                        Txt {
                            id: word
                            anchors.centerIn: parent
                            text: I18n.t(slot.state_ === "launching" ? "hkStarts" : "hkPlaying")
                            font.pixelSize: 10
                            color: Theme.select
                        }
                    }
                }
            }

            PickFrame {
                visible: root.framed && root.count > 0
                tight: true
                epoch: root.epoch
                opacity: root.dim ? 0.45 : 1
                z: 2
                x: spot.at * root.cell + 5
                y: 5
                width: root.cell - 10
                height: box.height - 10
                // Picked anew, it is simply there; it glides from cover to cover.
                QtObject {
                    id: spot
                    property int at: 0
                    property bool gliding: false
                    readonly property int next: root.framed ? root.at : -1
                    onNextChanged: {
                        if (spot.next >= 0)
                            spot.at = spot.next;
                        spot.gliding = spot.next >= 0;
                    }
                    Component.onCompleted: spot.at = Math.max(0, spot.next)
                }
                Behavior on x {
                    enabled: spot.gliding
                    NumberAnimation {
                        duration: Math.max(1, Math.round(120 * Theme.k))
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    MouseArea {
        id: hand
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        preventStealing: true
        cursorShape: root.held ? Qt.ClosedHandCursor : Qt.PointingHandCursor

        // The pointer moved while the row did.
        property bool strayed: false
        // Pressed to stop the row, not to choose.
        property bool caught: false
        property real fromX: 0
        property real fromPos: 0
        property real lastX: 0
        property real lastAt: 0

        function under() {
            if (!hand.containsMouse || hand.mouseX < 0 || hand.mouseX >= hand.width)
                return -1;
            const i = Math.floor((hand.mouseX + root.pos) / root.cell);
            return i >= 0 && i < root.count ? i : -1;
        }
        function drop() {
            if (!root.held)
                return;
            root.held = false;
            // Held still before letting go: no throw.
            if (Date.now() - hand.lastAt > 70)
                root.speed = 0;
            root.speed = Math.max(-5000, Math.min(5000, root.speed));
            root.go(root.snap(root.pos + root.speed * 0.22));
        }
        onPressed: mouse => {
            hand.caught = Math.abs(root.speed) > 250;
            hand.fromX = hand.lastX = mouse.x;
            hand.fromPos = root.pos;
            hand.lastAt = Date.now();
            if (hand.caught && mouse.button === Qt.LeftButton) {
                root.held = true;
                root.speed = 0;
            }
        }
        onPositionChanged: mouse => {
            if (!(hand.pressedButtons & Qt.LeftButton)) {
                const i = hand.under();
                if (mover.running)
                    hand.strayed = true;
                else if (i >= 0)
                    root.hovered(i, hand.mapToItem(null, mouse.x, mouse.y));
                return;
            }
            if (!root.held) {
                if (Math.abs(mouse.x - hand.fromX) < 8)
                    return;
                // Dragged: letting go chooses nothing, even with nowhere to go.
                hand.caught = true;
                if (!root.more)
                    return;
                // From here, so it does not jump the 8 pixels.
                hand.fromX = hand.lastX = mouse.x;
                hand.fromPos = root.pos;
                root.held = true;
                root.speed = 0;
            }
            const now = Date.now(), gone = now - hand.lastAt;
            if (gone > 0) {
                const v = (hand.lastX - mouse.x) / gone * 1000, part = Math.min(1, gone / 40);
                root.speed += (v - root.speed) * part;
                hand.lastX = mouse.x;
                hand.lastAt = now;
            }
            // Past an end it follows less and less.
            const x = hand.fromPos + hand.fromX - mouse.x, in_ = root.within(x), over = x - in_;
            root.pos = in_ + Math.sign(over) * root.cell * 0.5 * (1 - Math.exp(-Math.abs(over) / root.cell));
        }
        onReleased: hand.drop()
        onCanceled: hand.drop()
        onClicked: mouse => {
            const i = hand.under();
            if (!hand.caught && i >= 0)
                root.chosen(i, mouse.button);
        }
        onWheel: w => root.wheel(w)
    }
}
