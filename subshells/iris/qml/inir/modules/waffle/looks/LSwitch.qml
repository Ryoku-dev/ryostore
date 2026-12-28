import QtQuick

Item {
    id: root

    property bool on: false
    property string name: ""
    signal toggled()

    readonly property bool hovered: pointer.hovered
    readonly property bool held: pointer.pressed
    readonly property real knob: root.held ? Lattice.s(14) : root.hovered ? Lattice.s(14) : Lattice.s(12)

    implicitWidth: Lattice.s(40)
    implicitHeight: Lattice.s(20)
    activeFocusOnTab: root.enabled
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.name
    Accessible.checked: root.on
    Accessible.onPressAction: root.toggled()
    Keys.onSpacePressed: event => { root.toggled(); event.accepted = true }
    Keys.onReturnPressed: event => { root.toggled(); event.accepted = true }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: !root.enabled ? (root.on ? Lattice.track : "transparent")
            : root.on ? (root.held ? Lattice.accentPressed : root.hovered ? Lattice.accentHover : Lattice.accent)
            : root.held ? Lattice.fillPressed : root.hovered ? Lattice.fillHover : Lattice.switchOff
        border.width: root.on && root.enabled ? 0 : 1
        border.color: root.enabled ? Lattice.strong : Lattice.textDisabled
        Behavior on color { ColorAnimation { duration: Lattice.quick } }
        LDepth {
            visible: opacity > 0
            opacity: root.on && root.enabled ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Lattice.quick } }
        }
    }

    Rectangle {
        width: root.held ? root.knob + Lattice.s(3) : root.knob
        height: root.knob
        radius: height / 2
        y: Math.round((root.height - height) / 2)
        x: root.on ? root.width - width - Lattice.space2 : Lattice.space2
        color: !root.enabled ? Lattice.textDisabled : root.on ? Lattice.accentInk : Lattice.textSecondary
        Behavior on x { NumberAnimation { duration: Lattice.brisk; easing.type: Easing.BezierSpline; easing.bezierCurve: Lattice.glide } }
        Behavior on width { NumberAnimation { duration: Lattice.quick } }
        Behavior on height { NumberAnimation { duration: Lattice.quick } }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        anchors.margins: -Lattice.space2
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    LFocusRing { round: root.height / 2 }
}
