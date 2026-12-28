import QtQuick
import inir.modules.waffle.looks

// Keep the original vertical typesetting, including fonts, direction, columns and stamps.
WaffleWidgetFace {
    id: root
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        width: root.dp(30)
        height: Math.max(1, root.dp(2))
        visible: root.plated && !root.clear
        radius: height / 2
        color: Qt.alpha(root.accent, 0.85)
    }
}
