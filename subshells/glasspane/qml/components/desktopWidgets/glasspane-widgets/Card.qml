import QtQuick
Rectangle {
    id: root
    required property var colors
    property real cornerRadius: 12
    radius: cornerRadius
    color: colors.dark ? "#262626" : "#f5f5f5"
    border.color: colors.dark ? "#454545" : "#d4d4d4"
    border.width: 1
    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0,root.cornerRadius-1)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(root.colors.dark ? "#ffffff" : "#ffffff",root.colors.dark ? 0.025 : 0.32) }
            GradientStop { position: 1; color: "transparent" }
        }
    }
}
