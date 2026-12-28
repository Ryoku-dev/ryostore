import QtQuick
import inir.services
import inir.modules.iris.style

// A plate on the page: one step over its ground, flat. Lit, it takes the page's own hue; pointed, the next step.
Rectangle {
    id: root
    property color face: IrisTone.card
    property color faceOver: IrisTone.key
    property bool lit: false
    // The hand on it: the card answers only where the holder says it acts.
    property bool pointed: false
    property bool pressed: false
    property bool keyed: false
    property color tint: IrisTone.spark
    property real seed: 0
    property int ring: 2

    radius: IrisStyle.radiusCard
    color: root.lit ? (root.pointed ? IrisTone.hover : IrisTone.key) : root.pressed ? IrisTone.hover : root.pointed ? root.faceOver : root.face
    Behavior on color { enabled: !Recolour.moving && (IrisStyle.motionEnabled); ColorAnimation { duration: IrisStyle.duration(140); easing.type: IrisStyle.feedbackEasing } }

    Rectangle {
        visible: root.keyed
        z: 1
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: root.ring
        border.color: root.tint
    }
}
