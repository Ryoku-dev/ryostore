import QtQuick

// Any picture as print. It crops to fill unless whole is set.
Item {
    id: root
    property alias source: img.source
    property alias status: img.status
    readonly property real aspect: img.implicitHeight > 0 ? img.implicitWidth / img.implicitHeight : 1
    property string how: "photo"             // photo, grain, lines, dots
    property int mode: ({ photo: 0, grain: 1, lines: 2, dots: 3, colour: 0 })[how] ?? 0
    property bool whole: false
    property real smear: 0
    property real tear: 0
    property real shown: 1
    property real part: 1
    property real colour: 0
    property color light: Look.stone
    property color dark: Look.shade
    property real cx: 0.5                    // which part stays in view when cropping
    property real cy: 0.5
    property int wide: 0                     // decode no larger than this
    Image {
        id: img
        visible: false; asynchronous: true; mipmap: true
        sourceSize: root.wide > 0 ? Qt.size(root.wide, 0) : Qt.size(0, 0)
    }
    ShaderEffect {
        visible: img.status === Image.Ready
        readonly property real fit: root.whole ? 0 : root.width / Math.max(1, root.height)
        readonly property real cw: fit > 0 && fit < root.aspect ? fit / root.aspect : 1
        readonly property real ch: fit > 0 && fit > root.aspect ? root.aspect / fit : 1
        width: root.whole ? Math.min(root.width, root.height * root.aspect) : root.width
        height: root.whole ? Math.min(root.height, root.width / root.aspect) : root.height
        anchors.centerIn: parent
        blending: true
        property var source: img
        property var wear: Image { source: Look.art("wear"); visible: false; cache: true }
        property real mode: root.mode
        property real smear: root.smear
        property real tear: Look.still ? 0 : root.tear
        property real seed: tear > 0 ? 1 + Look.beat % 64 : 1
        property real shown: root.shown
        property real part: root.part
        property real colour: root.colour
        property size size: Qt.size(width, height)
        property vector4d crop: Qt.vector4d((1 - cw) * root.cx, (1 - ch) * root.cy, cw, ch)
        property color light: root.light
        property color dark: root.dark
        fragmentShader: "print.frag.qsb"
    }
}
