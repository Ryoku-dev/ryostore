import QtQuick

MouseArea {
    id: root

    property bool moved: false
    readonly property bool hovered: root.containsMouse && root.moved && root.enabled
    readonly property bool held: root.pressed && root.containsMouse

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onPositionChanged: root.moved = true
    onExited: root.moved = false
    onEnabledChanged: if (!root.enabled) root.moved = false
}
