pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "layout.js" as Layout
import "drag.js" as Drag

// One drawer in the Arrange view, on its edge or in the card: dragged as a whole, or
// by its two ends.
Rectangle {
    id: block
    required property var view
    required property var settle         // the one that glides to its place (ArrangeView.qml)
    required property var modelData
    readonly property string drawerId: block.modelData.drawerId
    readonly property string key: "d:" + block.drawerId
    readonly property string edge: Layout.EDGES.find(e => block.drawerId in block.view.segs[e]) || ""
    readonly property bool dragged: block.view.drag !== null && block.view.drag.id === block.drawerId
    objectName: "drawer:" + block.drawerId
    // its place, and the way there while others are dragged past it
    readonly property var rect: {
        const s = block.edge === "" ? null : block.view.segs[block.edge][block.drawerId];
        return s ? block.view.box(block.edge, s.pos, s.len, Drag.DEPTH) : block.view.trayRect(block.drawerId);
    }
    property real px: block.rect.x
    property real py: block.rect.y
    readonly property bool slides: block.view.moving && !block.dragged && block.settle.id !== block.drawerId
    Behavior on px { enabled: block.slides; Slide {} }
    Behavior on py { enabled: block.slides; Slide {} }
    // from the hand to its place
    readonly property real away: block.settle.id === block.drawerId ? block.settle.away : 0
    function between(to, from) { return block.away > 0 ? to + (block.settle.from[from] - to) * block.away : to; }
    x: block.dragged ? block.view.dragRect.x : block.between(block.px, "x")
    y: block.dragged ? block.view.dragRect.y : block.between(block.py, "y")
    width: block.dragged ? block.view.dragRect.width : block.between(block.rect.w, "width")
    height: block.dragged ? block.view.dragRect.height : block.between(block.rect.h, "height")
    z: block.dragged ? 3 : block.away > 0 ? 2 : 0
    scale: block.dragged ? 1.02 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    opacity: block.dragged ? 0.9 : 1
    // a soft shadow while it is up
    Repeater {
        model: block.dragged ? 4 : 0
        Rectangle {
            required property int index
            z: -1
            anchors.fill: parent
            anchors.margins: -3 * (index + 1)
            anchors.topMargin: -3 * index
            radius: block.view.corner + 3 * (index + 1)
            color: Qt.rgba(0, 0, 0, 0.09)
        }
    }
    radius: block.view.corner
    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, block.view.selected.key === block.key ? 0.9 : 0.55)
    border.width: block.view.selected.key === block.key ? 2 : 0
    border.color: Theme.bright
    Text {
        anchors.centerIn: parent
        readonly property string side: block.dragged ? block.view.drag.shape : block.edge
        rotation: side !== "" && Layout.vertical(side) ? -90 : 0
        Behavior on rotation { enabled: block.view.moving; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        text: block.modelData.label
        color: Theme.cardTop
        font { family: Theme.font; pixelSize: 12; weight: Font.Bold }
    }
    // not a DragHandler: that lets go when a second button is pressed
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        preventStealing: true
        cursorShape: block.view.drag ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property point from
        property int button: Qt.NoButton    // the one that began it, and ends it
        property bool dragging: false
        onPressed: mouse => {
            if (button !== Qt.NoButton) return;
            button = mouse.button;
            from = mapToItem(null, mouse.x, mouse.y);
            block.view.selKey = block.key;
        }
        onPositionChanged: mouse => {
            if (button === Qt.NoButton) return;
            const p = mapToItem(null, mouse.x, mouse.y);
            if (!dragging) {
                if (Math.hypot(p.x - from.x, p.y - from.y) < 4) return;
                dragging = true;
                // the right one takes it off its edge at once
                block.view.beginDrag(block.drawerId, from, { x: block.x, y: block.y, width: block.width, height: block.height }, button === Qt.RightButton);
            }
            block.view.dragTo(p);
        }
        onReleased: mouse => {
            if (mouse.button !== button) return;
            if (dragging) block.view.endDrag();
            else if (button === Qt.RightButton) block.view.askDrawer();
            button = Qt.NoButton;
            dragging = false;
        }
        onCanceled: {
            if (dragging) block.view.cancelDrag();
            button = Qt.NoButton;
            dragging = false;
        }
    }
    // its two ends
    Repeater {
        model: 2
        delegate: MouseArea {
            id: end
            required property int index
            readonly property int side: end.index === 0 ? -1 : 1
            objectName: end.index === 0 ? "strip-start" : "strip-end"
            visible: block.edge !== "" && !block.view.moving
            readonly property bool upright: Layout.vertical(block.edge)
            readonly property var r: Layout.box(block.edge, end.side < 0 ? 0 : (end.upright ? block.height : block.width) - 12, 12, 0, Drag.DEPTH, block.width, block.height)
            x: end.r.x; y: end.r.y; width: end.r.w; height: end.r.h
            preventStealing: true
            cursorShape: end.upright ? Qt.SizeVerCursor : Qt.SizeHorCursor
            property var from: null     // where it was taken, and how things were then
            function along(mouse) { const p = end.mapToItem(null, mouse.x, mouse.y); return end.upright ? p.y : p.x; }
            onPressed: mouse => { block.view.selKey = block.key; block.view.keep(""); end.from = { at: end.along(mouse), layout: block.view.layout, fit: block.view.fit }; }
            onPositionChanged: mouse => { if (end.from) block.view.stretch(block.drawerId, end.side, (end.along(mouse) - end.from.at) * end.side, end.from); }
            onReleased: end.from = null
            onCanceled: end.from = null
            Rectangle {
                anchors.centerIn: parent
                width: end.upright ? 20 : 3
                height: end.upright ? 3 : 20
                radius: 1.5
                color: Theme.cardTop
            }
        }
    }

    component Slide: NumberAnimation {
        duration: 200
        easing.type: Easing.BezierSpline
        easing.bezierCurve: [0.2, 0, 0, 1, 1, 1]
    }
}
