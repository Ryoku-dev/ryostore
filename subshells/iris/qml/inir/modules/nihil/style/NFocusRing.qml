import QtQuick

// The ring round the control that holds the keys. A click never gives a NiHiL control the keys, so the ring shows only
// for the keyboard. It sits just outside its parent and follows its `radius`.
Rectangle {
    id: root

    property bool shown: parent?.activeFocus ?? false
    property real gap: NihilStyle.s(3)
    property real round: (parent?.radius ?? parent?.height / 2) ?? 0

    anchors.fill: parent
    anchors.margins: -root.gap
    radius: Math.max(0, Math.min(root.round + root.gap, width / 2, height / 2))
    color: "transparent"
    border.width: Math.max(1, NihilStyle.s(2))
    border.color: NihilStyle.accent
    opacity: root.shown ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: NihilStyle.durationShort } }
}
