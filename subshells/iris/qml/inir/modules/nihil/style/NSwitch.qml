import QtQuick

// On or off. Also the shell's own switch (part control.switch): `toggled` asks, `on` follows the value given.
// On, the whole pill is the light.
Item {
    id: root

    property bool on: false
    property string name: ""
    signal toggled()

    readonly property real inset: Math.min(NihilStyle.s(4), width / 4, height / 4)

    implicitWidth: NihilStyle.s(46)
    implicitHeight: NihilStyle.s(26)
    width: implicitWidth
    height: implicitHeight

    activeFocusOnTab: true
    Keys.onSpacePressed: root.toggled()
    Keys.onReturnPressed: root.toggled()
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.name
    Accessible.checked: root.on
    Accessible.onPressAction: root.toggled()

    Rectangle {
        anchors.fill: parent
        radius: Math.min(width, height) / 2
        color: root.on ? NihilStyle.accent : tap.containsMouse ? NihilStyle.fillPressed : NihilStyle.fillHover
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
    }
    Rectangle {
        readonly property real side: Math.max(0, Math.min(root.height, root.width) - root.inset * 2)
        x: Math.max(root.inset, Math.min(root.width - width - root.inset, position - (root.on ? width - side : 0)))
        property real position: root.on ? root.width - side - root.inset : root.inset
        y: root.inset
        width: Math.min(root.width - root.inset * 2, side * (tap.pressed ? 1.25 : 1))
        height: side
        radius: Math.min(width, height) / 2
        color: root.on ? NihilStyle.accentText : NihilStyle.textSecondary
        Behavior on position { NumberAnimation { duration: NihilStyle.durationMedium; easing.type: Easing.OutQuint } }
        Behavior on width { NumberAnimation { duration: NihilStyle.durationShort } }
        Behavior on color { ColorAnimation { duration: NihilStyle.durationShort } }
    }

    NFocusRing {}
    MouseArea {
        id: tap
        anchors.fill: parent
        hoverEnabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
