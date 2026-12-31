import QtQuick

// Tactile fluid slider: thickens smoothly on hover with an emerging thumb,
// or turns into a calibrated tick-ruler in Lithic finish.
Item {
    id: sl
    required property var style
    property real value: 0.5
    property color fillColor: style.primary
    property bool muted: false
    readonly property bool dragging: dragArea.pressed
    readonly property bool hovered: dragArea.containsMouse || dragArea.pressed
    signal moved(real v)
    signal released()

    width: parent ? parent.width : 300
    height: style.rulerSliders ? 20 : 18

    // Lithic calibrated tick marks
    Row {
        visible: sl.style.rulerSliders
        anchors { left: parent.left; right: parent.right; top: parent.top }
        spacing: Math.max(4, Math.floor((parent.width - 17) / 16))
        Repeater {
            model: 17
            Rectangle {
                required property int index
                width: 1
                height: (index % 4 === 0) ? 7 : 4
                color: Qt.alpha(sl.style.fgMuted, (index % 4 === 0) ? 0.55 : 0.26)
            }
        }
    }

    Rectangle {
        id: track
        anchors {
            left: parent.left; right: parent.right
            verticalCenter: sl.style.rulerSliders ? undefined : parent.verticalCenter
            bottom: sl.style.rulerSliders ? parent.bottom : undefined
        }
        height: sl.style.rulerSliders ? 6 : (sl.hovered ? 8 : 5)
        radius: sl.style.rulerSliders ? 2 : height / 2
        color: sl.style.wash(0.12)
        Behavior on height { enabled: !sl.style.reduceMotion; NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

        Rectangle {
            width: Math.max(height, parent.width * Math.max(0, Math.min(1, sl.value)))
            height: parent.height
            radius: parent.radius
            opacity: sl.muted ? 0.40 : 1.0
            color: sl.fillColor
            Behavior on width { enabled: !dragArea.pressed && !sl.style.reduceMotion; NumberAnimation { duration: 85; easing.type: Easing.OutCubic } }
        }
    }

    // Smooth emerging handle thumb on hover/drag
    Rectangle {
        visible: !sl.style.rulerSliders
        anchors.verticalCenter: track.verticalCenter
        x: Math.max(0, Math.min(parent.width - width, parent.width * Math.max(0, Math.min(1, sl.value)) - width / 2))
        width: sl.hovered ? 14 : 0
        height: width
        radius: width / 2
        color: sl.style.fg
        border.width: 2
        border.color: sl.fillColor
        opacity: sl.hovered ? 1.0 : 0.0
        Behavior on width { enabled: !sl.style.reduceMotion; NumberAnimation { duration: 140; easing.type: Easing.OutBack } }
        Behavior on opacity { enabled: !sl.style.reduceMotion; NumberAnimation { duration: 120 } }
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        anchors.margins: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        function emitAt(x) {
            sl.moved(Math.max(0, Math.min(1, x / width)));
        }
        onPressed: event => emitAt(event.x)
        onPositionChanged: event => { if (dragArea.pressed) emitAt(event.x); }
        onReleased: sl.released()
    }
}
