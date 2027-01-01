import QtQuick
import "../common"

// A frame of the frame workshop (Frames.qml) round a card of the desktop and
// the portrait on its edge, in one pass. Put it over the two: `room` px of it
// lie outside the card on every side.
ShaderEffect {
    id: root

    property var design: null
    // Of the card, and of the portrait's middle in it.
    property size card: Qt.size(520, 200)
    property point at: Qt.point(root.card.width / 2, 0)
    property real radius: 46
    property bool want: true
    // Round corners (22 px), for what goes round them; the card must have them too.
    property bool rounded: false

    readonly property var d: root.design ?? Frames.templates[0]
    readonly property var tones: Tags.colorsOf(root.d)
    readonly property real room: root.radius + 26

    visible: root.design !== null && (root.d.style === "burin" || root.art.status === Image.Ready)
    width: root.card.width + 2 * root.room
    height: root.card.height + 2 * root.room

    readonly property vector2d size: Qt.vector2d(width, height)
    readonly property vector4d box: Qt.vector4d(root.room, root.room, root.card.width, root.card.height)
    readonly property vector3d face: Qt.vector3d(root.room + root.at.x, root.room + root.at.y, root.radius)
    readonly property real cutBox: root.rounded ? 1 : 6
    readonly property real cutFace: Math.max(0, Frames.avatarShapes.indexOf(root.d.avatar))
    readonly property real style: Math.max(0, Frames.styles.indexOf(root.d.style))
    readonly property real t: turn.t * (root.d.speed ?? 100) / 100
    readonly property real wide: (root.d.width ?? 45) / 100
    // What lives on a frame has to be big enough to be known for what it is.
    readonly property real reach: Frames.living.includes(root.d.style) ? 12 + 14 * (root.d.size ?? 55) / 100 : 6 + 11 * (root.d.size ?? 55) / 100
    readonly property real glow: (root.d.glow ?? 45) / 100
    readonly property real gems: (root.d.gems ?? 100) / 100
    // Out here it does not listen to the sound: that has its price.
    readonly property real act: 0
    readonly property real bass: 0
    readonly property real beat: -1
    readonly property real seed: 0.37
    readonly property vector4d l0: Qt.vector4d(0, 0, 0, 0)
    readonly property vector4d l1: root.l0
    readonly property vector4d l2: root.l0
    readonly property vector4d l3: root.l0
    readonly property color deep: root.tones[0]
    readonly property color light: root.tones[1]
    readonly property Image art: Image {
        source: root.design ? Frames.sheet(root.d.style) : ""
        asynchronous: true
        mipmap: true
    }
    fragmentShader: Frames.shader(root.d.style)

    Pulse {
        id: turn
        anchors.fill: parent
        want: root.want && root.visible
    }
}
