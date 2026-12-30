import QtQuick

// Every press flashes yellow at once, then acts. flash runs 1 to 0; bind a colour or a scale to it.
MouseArea {
    id: root
    property real flash: 0
    property bool hot: containsMouse || activeFocus
    signal acted(var mouse)
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    function fire() { back.restart(); root.acted(null) }
    onPressed: { back.stop(); root.flash = 1 }
    onCanceled: back.restart()
    onReleased: m => { back.restart(); if (containsMouse) root.acted(m) }
    Keys.onReturnPressed: root.fire()
    Keys.onSpacePressed: root.fire()
    NumberAnimation { id: back; target: root; property: "flash"; from: 1; to: 0; duration: Look.ms(220); easing.type: Easing.OutQuad }
}
