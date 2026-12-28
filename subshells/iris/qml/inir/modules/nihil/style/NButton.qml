import QtQuick

// A press target: glass-quiet at rest, highlighted under the pointer. `icon` and `label` fill it; other content may sit inside.
MouseArea {
    id: root

    property string icon: ""
    property string label: ""
    property real iconSize: NihilStyle.s(18)
    property bool highlighted: false
    property color tone: NihilStyle.fill
    property real radius: height / 2
    property color ink: NihilStyle.text
    property color hoverFill: NihilStyle.fillHover
    property color hoverBorder: NihilStyle.border
    readonly property color foreground: root.highlighted ? NihilStyle.accentText : root.ink
    default property alias content: holder.data

    // Whole pixels: a key a fraction wide set every key after it, and the glyphs in them, off the pixel grid.
    implicitWidth: root.label.length > 0 ? Math.round(row.implicitWidth + NihilStyle.s(24)) : NihilStyle.s(36)
    implicitHeight: NihilStyle.s(36)
    opacity: root.enabled ? 1 : 0.46
    hoverEnabled: root.enabled
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    // A MouseArea's own `enabled` still lets the keys in: a key that is off neither stops Tab nor answers.
    activeFocusOnTab: activeFocus || root.enabled
    Keys.onSpacePressed: if (root.enabled) root.clicked(null)
    Keys.onReturnPressed: if (root.enabled) root.clicked(null)
    Accessible.role: Accessible.Button
    Accessible.name: root.label || root.icon

    Rectangle {
        anchors.fill: parent
        radius: Math.max(0, Math.min(root.radius, width / 2, height / 2))
        color: root.highlighted ? NihilStyle.accent : root.pressed ? root.hoverFill
            : root.containsMouse || root.activeFocus ? root.hoverFill : root.tone
        border.width: 1
        border.color: root.highlighted ? "transparent" : root.containsMouse ? root.hoverBorder : "transparent"
        scale: root.pressed ? 0.97 : 1
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
        Behavior on scale { NumberAnimation { duration: NihilStyle.durationShort } }
    }

    Row {
        id: row
        x: Math.round((root.width - row.width) / 2)
        y: Math.round((root.height - row.height) / 2)
        spacing: NihilStyle.s(7)
        NIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon.length > 0
            text: root.icon
            size: root.iconSize
            color: root.foreground
        }
        NText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label.length > 0
            text: root.label
            color: root.foreground
        }
    }

    Item { id: holder; anchors.fill: parent }
    NFocusRing { round: root.radius }
}
