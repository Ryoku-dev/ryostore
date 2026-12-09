import QtQuick

// On or off. It shows `checked` and only asks for the change.
Pressable {
    id: root

    property bool checked: false

    signal toggled(bool value)

    implicitWidth: 44
    implicitHeight: 24
    ringRadius: look.controlRadius(height)
    ringCut: 6
    onAct: root.toggled(!root.checked)

    // 0 off, 1 on: Brutalismo snaps across, Galdr slides, Shizuka's knob
    // stretches like a drop of ink pulled along
    property real t: root.checked ? 1 : 0
    Behavior on t { NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease } }
    property color base: root.checked ? root.look.controlFill : root.look.tile
    Behavior on base {
        enabled: !root.look.brutal
        ColorAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }

    Plate {
        anchors.fill: parent
        look: root.look
        corner: root.look.controlRadius(height)
        facet: 6
        fill: root.base
    }
    Plate {
        id: knob
        readonly property real stretch: root.look.ink ? 8 * Math.sin(Math.PI * root.t) : 0
        readonly property real size: root.down && !root.look.ink ? 16 : 18
        x: 3 + (18 - knob.size) / 2 + root.t * (root.width - 24) - knob.stretch / 2
        anchors.verticalCenter: parent.verticalCenter
        width: knob.size + knob.stretch; height: knob.size
        look: root.look
        corner: root.look.controlRadius(height)
        facet: 5
        fill: root.checked ? root.look.controlInk
            : root.look.mix(root.look.muted, root.look.text, (root.look.ink ? 0.2 : 0.35) + (root.hovered ? 0.25 : 0))
    }
}
