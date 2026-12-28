import QtQuick

Item {
    id: root

    property bool checked: false
    property bool radio: false
    property string text: ""
    signal toggled()

    readonly property bool hovered: pointer.hovered
    readonly property bool held: pointer.held

    implicitWidth: box.width + (root.text.length > 0 ? Lattice.space3 + label.implicitWidth : 0)
    implicitHeight: Math.max(Lattice.controlHeight, label.implicitHeight)
    activeFocusOnTab: root.enabled
    Accessible.role: root.radio ? Accessible.RadioButton : Accessible.CheckBox
    Accessible.name: root.text
    Accessible.checked: root.checked
    Accessible.onPressAction: root.toggled()
    Keys.onSpacePressed: event => { root.toggled(); event.accepted = true }

    Rectangle {
        id: box
        anchors.verticalCenter: parent.verticalCenter
        width: Lattice.s(20)
        height: width
        radius: root.radio ? width / 2 : Lattice.radiusSmall
        color: !root.enabled ? (root.checked ? Lattice.track : "transparent")
            : root.checked ? (root.held ? Lattice.accentPressed : root.hovered ? Lattice.accentHover : Lattice.accent)
            : root.held ? Lattice.subtlePressed : root.hovered ? Lattice.subtleHover : Lattice.input
        border.width: root.checked && !root.radio ? 0 : 1
        border.color: root.checked && root.radio ? "transparent" : Lattice.strong

        LIcon {
            anchors.centerIn: parent
            visible: root.checked && !root.radio
            name: "checkmark"
            filled: true
            size: Lattice.s(14)
            color: Lattice.accentInk
        }
        Rectangle {
            anchors.centerIn: parent
            visible: root.radio && root.checked
            width: root.held ? Lattice.s(8) : root.hovered ? Lattice.s(12) : Lattice.s(10)
            height: width
            radius: width / 2
            color: Lattice.accentInk
            Behavior on width { NumberAnimation { duration: Lattice.quick } }
        }
        LFocusRing { round: box.radius; shown: root.activeFocus }
    }
    LText {
        id: label
        anchors.left: box.right
        anchors.leftMargin: Lattice.space3
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: root.text.length > 0
        text: root.text
        color: root.enabled ? Lattice.text : Lattice.textDisabled
    }
    LPointer {
        id: pointer
        anchors.fill: parent
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
