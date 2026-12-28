import QtQuick

// The wheel over the control it lies in, up for more, a step for each notch. A page that scrolls and brings the control
// under a pointer at rest goes on scrolling: only a pointer moved onto it turns it.
MouseArea {
    id: root
    signal turned(int by, bool fine)
    property real _turn: 0

    z: -1
    anchors.fill: parent
    acceptedButtons: Qt.NoButton
    function scrolling(): bool {
        for (let item = root.parent; item; item = item.parent) if (item.moving === true) return true
        return false
    }
    onWheel: wheel => {
        const by = wheel.angleDelta.y || wheel.angleDelta.x
        if (!hand.stirred || by === 0 || root.scrolling()) { wheel.accepted = false; return }
        root._turn += by
        const steps = Math.trunc(root._turn / 120)
        root._turn -= steps * 120
        if (steps !== 0) root.turned(steps, (wheel.modifiers & Qt.ControlModifier) !== 0)
    }
    HoverHandler {
        id: hand
        parent: root.parent
        enabled: root.enabled
        property bool stirred: false
        property point was: Qt.point(-1, -1)
        onHoveredChanged: { hand.stirred = false; hand.was = Qt.point(-1, -1); root._turn = 0 }
        onPointChanged: {
            const at = hand.point.scenePosition
            if (hand.was.x >= 0 && Math.abs(at.x - hand.was.x) + Math.abs(at.y - hand.was.y) > 1) hand.stirred = true
            hand.was = Qt.point(at.x, at.y)
        }
    }
}
