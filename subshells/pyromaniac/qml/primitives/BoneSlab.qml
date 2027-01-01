/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import "../theme"

// Things you touch: bone fill, ink stroke, chamfered corners, a hard ink
// shadow offset down-right. Hover lifts, press sinks, selected burns ember.
Item {
    id: slab

    property bool hovered: false
    property bool pressed: false
    property bool selected: false
    property bool small: false
    property bool interactive: true
    property color fill: selected ? Pyro.ember : Pyro.bone
    property color strokeColor: Pyro.ink
    property real cut: small ? Pyro.chamferSmall : Pyro.chamfer
    readonly property color textColor: selected ? Pyro.bone : Pyro.ink
    readonly property real offset: !interactive ? Pyro.shadow
        : pressed ? 0 : hovered ? Pyro.shadowLift : Pyro.shadow
    readonly property real lift: !interactive ? 0 : pressed ? Pyro.shadow : hovered ? -2 : 0

    default property alias content: face.data
    property alias face: face

    Chamfer {
        id: shadowShape
        x: slab.offset + face.x
        y: slab.offset + face.y
        width: slab.width
        height: slab.height
        cut: slab.cut
        fill: Pyro.ink
        strokeW: 0
        visible: slab.offset > 0
    }

    Item {
        id: face
        width: slab.width
        height: slab.height
        x: slab.lift
        y: slab.lift
        Behavior on x { NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot } }
        Behavior on y { NumberAnimation { duration: Pyro.snap; easing.type: Easing.OutBack; easing.overshoot: Pyro.overshoot } }

        Chamfer {
            anchors.fill: parent
            cut: slab.cut
            fill: slab.fill
            strokeColor: slab.strokeColor
            z: -1
        }
    }
}
