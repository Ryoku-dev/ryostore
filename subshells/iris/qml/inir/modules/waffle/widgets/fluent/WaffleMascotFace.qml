import QtQuick

// The cutout stays native and interactive. Only its optional backing and editing affordance are Fluent.
WaffleWidgetFace {
    id: root
    padding: root.dp(10)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: root.dp(24)
        height: Math.max(1, root.dp(2))
        radius: height / 2
        visible: root.plated && !root.clear
        color: Qt.alpha(root.accent, 0.7)
    }
}
