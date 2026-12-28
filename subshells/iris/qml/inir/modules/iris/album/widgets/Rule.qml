import QtQuick
import inir.modules.iris.style

// A share of something as a hairline, walked so far in ink. `from` starts it further along (a day's low to its high).
Item {
    id: root
    required property var leaf
    property real from: 0
    property real value: 0
    property color tint: root.leaf.ink
    property real shown: Math.max(0, Math.min(1, root.value))
    Behavior on shown { enabled: IrisStyle.motionEnabled; NumberAnimation { duration: IrisStyle.duration(620); easing.type: Easing.OutCubic } }
    implicitHeight: root.leaf.face.dp(3)
    height: implicitHeight
    Rectangle { anchors.fill: parent; radius: height / 2; color: root.leaf.key }
    Rectangle { x: Math.round(parent.width * root.from); width: Math.max(root.shown > root.from ? height : 0, Math.round(parent.width * root.shown) - x); height: parent.height; radius: height / 2; color: root.tint }
}
