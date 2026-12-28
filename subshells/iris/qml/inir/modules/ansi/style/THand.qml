import QtQuick

// A place to press. `over` waits for the pointer to really move: one that only rests where something opens lights nothing.
MouseArea {
    id: root

    readonly property bool over: root.containsMouse && root._stirred
    property bool _stirred: false
    property point _was: Qt.point(-1, -1)
    signal moved()

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onPositionChanged: mouse => {
        const at = root.mapToGlobal(mouse.x, mouse.y)
        if (root._was.x >= 0 && Math.abs(at.x - root._was.x) + Math.abs(at.y - root._was.y) > 1) { root._stirred = true; root.moved() }
        root._was = Qt.point(at.x, at.y)
    }
    onExited: { root._was = Qt.point(-1, -1); root._stirred = false }
}
