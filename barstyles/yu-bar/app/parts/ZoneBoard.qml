import QtQuick

// Where each item of the bar stands: three zones and the shelf of hidden ones.
// A chip is dragged to a zone (the order there is the order on the bar); a click
// picks it, so its options show below.
Item {
    id: board

    property var look
    property var layout     // { left, middle, right, hidden }
    property var names      // id to translated name
    property string selected: ""

    signal picked(string id)
    signal moved(string id, string zone, int index)

    // the chip being dragged, where the pointer is and where it would land
    property string dragging: ""
    property point at: Qt.point(0, 0)
    property point grip: Qt.point(0, 0)
    property string overZone: ""
    property int overIndex: -1

    readonly property var zones: [left, middle, right, shelf]
    implicitHeight: shelf.y + shelf.height

    // the chips of a zone, without the dragged one
    function others(box) {
        const list = [];
        for (let i = 0; i < box.chips.count; i++) {
            const chip = box.chips.itemAt(i);
            if (chip && chip.itemId !== board.dragging)
                list.push(chip);
        }
        return list;
    }
    function aim(p) {
        const box = board.zones.find(z => p.x >= z.x && p.x < z.x + z.width && p.y >= z.y && p.y < z.y + z.height);
        if (!box) {
            board.overZone = "";
            board.overIndex = -1;
            return;
        }
        const chips = board.others(box);
        let index = chips.length;
        for (let i = 0; i < chips.length; i++) {
            const c = chips[i].mapToItem(board, 0, 0);
            if (p.y < c.y + chips[i].height && (p.y < c.y || p.x < c.x + chips[i].width / 2)) {
                index = i;
                break;
            }
        }
        board.overZone = box.zone;
        board.overIndex = index;
    }
    function finish(drop) {
        const id = board.dragging, zone = board.overZone, index = board.overIndex;
        board.dragging = "";
        board.overZone = "";
        board.overIndex = -1;
        if (drop && id && zone)
            board.moved(id, zone, index);
    }

    component Face: Plate {
        id: face
        property string label: ""
        property bool lifted: false
        property bool off: false
        look: board.look
        corner: board.look.controlRadius(height)
        facet: 7
        implicitWidth: words.implicitWidth + 40
        implicitHeight: 28
        width: implicitWidth
        height: implicitHeight
        fill: face.lifted ? board.look.controlFill : face.off ? "transparent" : board.look.surface
        stroke: face.lifted ? board.look.text : board.look.lineStrong
        line: face.lifted ? 1.5 : 1
        readonly property color ink: face.lifted ? board.look.controlInk : face.off ? board.look.muted : board.look.text
        // the grip: six dots
        Grid {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            columns: 2
            spacing: 3
            Repeater {
                model: 6
                delegate: Rectangle {
                    width: 2; height: 2; radius: 1
                    color: board.look.alpha(face.ink, 0.7)
                }
            }
        }
        Label {
            id: words
            x: 26
            anchors.verticalCenter: parent.verticalCenter
            look: board.look
            text: face.label
            color: face.ink
            font.pixelSize: 12
        }
    }

    component Box: Item {
        id: box
        property string zone: ""
        property string title: ""
        property bool flat: false
        property alias chips: places
        readonly property bool aimed: board.dragging !== "" && board.overZone === box.zone
        implicitHeight: Math.max(box.flat ? 44 : 200, flow.y + flow.height + 8)

        Plate {
            anchors.fill: parent
            look: board.look
            corner: Math.min(8, board.look.cardRadius)
            facet: 10
            fill: box.aimed ? board.look.alpha(board.look.accent, 0.14) : box.flat ? "transparent" : board.look.card
            stroke: box.aimed ? board.look.accent : board.look.line
            line: box.aimed ? 2 : 1
        }
        Meta {
            x: 12
            y: box.flat ? 16 : 10
            look: board.look
            text: box.title
            color: box.aimed ? board.look.accentText : board.look.muted
        }
        Flow {
            id: flow
            x: box.flat ? 140 : 10
            y: box.flat ? 8 : 30
            width: box.width - x - 10
            spacing: 6
            Repeater {
                id: places
                model: board.layout ? board.layout[box.zone] : []
                delegate: Face {
                    id: chip
                    required property string modelData
                    readonly property string itemId: chip.modelData
                    objectName: "chip-" + chip.itemId
                    label: board.names[chip.itemId] || chip.itemId
                    off: box.flat
                    lifted: board.selected === chip.itemId && board.dragging === ""
                    opacity: board.dragging === chip.itemId ? 0.35 : 1
                    MouseArea {
                        property point start
                        anchors.fill: parent
                        // the page would take the drag for a scroll
                        preventStealing: true
                        cursorShape: board.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                        onPressed: mouse => start = Qt.point(mouse.x, mouse.y)
                        onPositionChanged: mouse => {
                            if (!board.dragging && Math.abs(mouse.x - start.x) + Math.abs(mouse.y - start.y) > 6) {
                                board.grip = start;
                                board.dragging = chip.itemId;
                            }
                            if (board.dragging) {
                                board.at = mapToItem(board, mouse.x, mouse.y);
                                board.aim(board.at);
                            }
                        }
                        onReleased: {
                            if (board.dragging)
                                board.finish(true);
                            else
                                board.picked(chip.itemId);
                        }
                        onCanceled: board.finish(false)
                    }
                }
            }
        }
    }

    readonly property real third: (width - 16) / 3
    readonly property real tall: Math.max(left.implicitHeight, middle.implicitHeight, right.implicitHeight)
    Box { id: left; objectName: "zone-left"; zone: "left"; title: board.look.t("Left side"); width: board.third; height: board.tall }
    Box {
        id: middle
        objectName: "zone-middle"
        zone: "middle"
        title: board.look.t("Middle · centred")
        x: board.third + 8
        width: board.third
        height: board.tall
    }
    Box {
        id: right
        objectName: "zone-right"
        zone: "right"
        title: board.look.t("Right side")
        x: 2 * (board.third + 8)
        width: board.third
        height: board.tall
    }
    Box {
        id: shelf
        objectName: "zone-hidden"
        zone: "hidden"
        title: board.look.t("Off the bar")
        flat: true
        y: board.tall + 8
        width: board.width
        height: implicitHeight
        Label {
            visible: shelf.chips.count === 0
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            look: board.look
            text: board.look.t("Drop here to hide")
            color: board.look.muted
            font.pixelSize: 12
        }
    }

    // where it would land
    Rectangle {
        id: mark
        readonly property var box: board.zones.find(z => z.zone === board.overZone) || null
        readonly property var spot: {
            if (!mark.box || board.dragging === "")
                return null;
            const chips = board.others(mark.box);
            if (chips.length === 0)
                return Qt.point(mark.box.x + (mark.box.flat ? 136 : 8), mark.box.y + (mark.box.flat ? 8 : 30));
            const after = board.overIndex >= chips.length;
            const chip = chips[after ? chips.length - 1 : Math.max(0, board.overIndex)];
            const p = chip.mapToItem(board, after ? chip.width + 2 : -5, 0);
            return p;
        }
        visible: mark.spot !== null
        x: mark.spot ? mark.spot.x : 0
        y: mark.spot ? mark.spot.y : 0
        width: 3
        height: 28
        color: board.look.accent
    }
    Face {
        visible: board.dragging !== ""
        label: board.names[board.dragging] || ""
        lifted: true
        x: board.at.x - board.grip.x
        y: board.at.y - board.grip.y
        z: 10
        rotation: board.look.brutal ? -3 : 0
        scale: board.look.ink ? 1.08 : 1
    }
}
