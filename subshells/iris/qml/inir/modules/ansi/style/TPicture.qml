pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common

// A picture written in cells. It clears into the real one under the pointer, or while `clear` holds.
Item {
    id: root

    property url source: ""
    // Something already drawn (a video, a shape), instead of a file.
    property Item from: null
    property string kind: Tui.pictures
    property string colours: Tui.phosphor || Tui.palette === "mono" ? "ink" : Tui.pictureColours
    property bool clear: false
    property bool answers: true
    // A picture with nothing behind it (an icon) leaves the ground alone.
    property bool see: false
    // How fine the cells are, against the grid's own.
    property real grain: 1
    // A cell of half blocks as so many pixels across, for a picture too small for the grid's.
    property int pixel: 0
    // How many pixels across it is read at, at most.
    property int most: 1024
    // The pixels of a `from` on the screen, for one of its own.
    property real density: 1
    property color ground: Tui.bg
    property color ink: Tui.pen
    // The colours "sixteen" picks from: six hues, the ink and a quiet ink.
    property var hues: Tui.hues
    property color light: Tui.fg
    property color weak: Tui.dim
    readonly property bool ready: root.from !== null || picture.status === Image.Ready
    readonly property bool failed: picture.status === Image.Error
    readonly property alias cell: written.cell
    // What it is written from, for whoever clears a part of it.
    readonly property Item texture: root.from !== null ? drawn.item : picture
    property point eye: Qt.point(0.5, 0.5)
    property real resolve: root.clear || (root.answers && hover.hovered) ? 1 : 0
    Behavior on resolve { NumberAnimation { duration: Tui.ms(420); easing.type: Easing.InOutQuad } }

    HoverHandler {
        id: hover
        enabled: root.answers
        onHoveredChanged: root.eye = Qt.point(hover.point.position.x / Math.max(1, root.width), hover.point.position.y / Math.max(1, root.height))
    }
    Image {
        id: picture
        anchors.fill: parent
        visible: false
        source: root.source
        asynchronous: true
        retainWhileLoading: true
        fillMode: Image.Stretch
        // An icon is asked for whole: a theme gives back only a corner of one asked for by its width alone.
        sourceSize: root.see ? Qt.size(Math.round(root.width * 1.5), Math.round(root.width * 1.5)) : Qt.size(Math.min(root.most, Math.round(root.width * 1.5)), 0)
        mipmap: true
    }
    Loader {
        id: drawn
        anchors.fill: parent
        visible: false
        active: root.from !== null
        sourceComponent: ShaderEffectSource { sourceItem: root.from; hideSource: true; mipmap: true }
    }
    ShaderEffect {
        id: written
        anchors.fill: parent
        visible: root.ready
        property variant source: root.texture
        property real kind: ({ picture: 0, halves: 1, braille: 2, letters: 3, shades: 4 })[root.kind] ?? 1
        property real colours: ({ own: 0, sixteen: 1, ink: 2 })[root.colours] ?? 0
        property real resolve: root.resolve
        property vector2d box: Qt.vector2d(root.width, root.height)
        // Whole pixels, or the seams between cells show.
        // Letters are near square, two to a row of the grid as in a text mode of fifty lines, and never too small to read.
        property vector2d cell: {
            if (root.pixel > 0) return Qt.vector2d(root.pixel, root.pixel * 2)
            const wide = Math.max(1, Math.round(Tui.cw * root.grain))
            if (root.kind === "letters") return root.grain === 1 ? Qt.vector2d(Tui.cw, Tui.ch / 2) : Qt.vector2d(Math.max(6, wide), Math.max(7, Math.round(Tui.ch * root.grain / 2)))
            // Two dots across and four down, whole pixels each.
            if (root.kind === "braille" && root.grain !== 1) return Qt.vector2d(Math.max(6, Math.round(wide / 2) * 2), Math.max(12, Math.round(wide / 2) * 4))
            return root.grain === 1 ? Qt.vector2d(Tui.cw, Tui.ch) : Qt.vector2d(wide, Math.max(2, Math.round(Tui.ch * root.grain / 2) * 2))
        }
        property vector2d eye: Qt.vector2d(root.eye.x, root.eye.y)
        property vector2d crop: {
            if (root.from !== null) return Qt.vector2d(1, 1)
            const own = picture.implicitWidth > 0 ? picture.implicitWidth / Math.max(1, picture.implicitHeight) : 1
            const here = root.width / Math.max(1, root.height)
            return own > here ? Qt.vector2d(here / own, 1) : Qt.vector2d(1, own / here)
        }
        property color back: root.ground
        property color ink: root.ink
        property color c1: root.hues[0]
        property color c2: root.hues[1]
        property color c3: root.hues[2]
        property color c4: root.hues[3]
        property color c5: root.hues[4]
        property color c6: root.hues[5]
        property color c7: root.light
        property color c8: root.weak
        property real see: root.see ? 1 : 0
        property vector2d dense: root.from !== null ? Qt.vector2d(root.density, root.density)
            : Qt.vector2d(picture.implicitWidth / Math.max(1, root.width), picture.implicitHeight / Math.max(1, root.height))
        fragmentShader: Qt.resolvedUrl("cells.frag.qsb")
    }
}
