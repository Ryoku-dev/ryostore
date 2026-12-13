import QtQuick
Item {
    id: root
    implicitWidth: 24
    implicitHeight: 24
    property color color: "#1689db"
    readonly property real pane: (width-2)/2
    Rectangle { x: 0; y: 0; width: root.pane; height: root.pane; radius: 1.4; color: root.color }
    Rectangle { x: root.pane+2; y: 0; width: root.pane; height: root.pane; radius: 1.4; color: Qt.lighter(root.color,1.12) }
    Rectangle { x: 0; y: root.pane+2; width: root.pane; height: root.pane; radius: 1.4; color: Qt.lighter(root.color,1.12) }
    Rectangle { x: root.pane+2; y: root.pane+2; width: root.pane; height: root.pane; radius: 1.4; color: root.color }
}
