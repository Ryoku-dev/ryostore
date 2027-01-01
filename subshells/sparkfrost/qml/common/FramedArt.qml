import QtQuick

// A picture framed as you arranged it: it covers its box, enlarged by
// `frame.zoom` (1 = just covering), with the point `frame.x, frame.y` of the
// picture (0..1 each way) at the middle of the box, as far as it can be
// without showing an edge; turned by `frame.turn` degrees and mirrored with
// `frame.flip`. GIFs and animated WebPs move (see Art).
Item {
    id: root

    property url source
    property var frame: ({
            x: 0.5,
            y: 0.5,
            zoom: 1
        })
    property bool play: true

    readonly property real zoom: Math.max(1, Number(root.frame?.zoom ?? 1) || 1)
    readonly property real turn: Number(root.frame?.turn ?? 0) || 0
    readonly property real ratio: art.ratio
    readonly property alias ready: art.ready
    readonly property bool failed: art.status === Image.Error
    // A turned picture has to cover a larger box: this one, turned with it.
    readonly property real cos: Math.abs(Math.cos(root.turn * Math.PI / 180))
    readonly property real sin: Math.abs(Math.sin(root.turn * Math.PI / 180))
    readonly property real needW: root.width * root.cos + root.height * root.sin
    readonly property real needH: root.width * root.sin + root.height * root.cos
    readonly property bool wider: root.ratio > root.needW / Math.max(1, root.needH)
    // The picture's size: covering the box, times the zoom.
    readonly property real pictureWidth: (root.wider ? root.needH * root.ratio : root.needW) * root.zoom
    readonly property real pictureHeight: (root.wider ? root.needH : root.needW / Math.max(0.001, root.ratio)) * root.zoom

    function place(focus, box, size) {
        return Math.max(box - size, Math.min(0, box / 2 - focus * size));
    }

    Item {
        anchors.centerIn: parent
        width: root.needW
        height: root.needH
        rotation: root.turn

        Art {
            id: art
            x: root.place(Number(root.frame?.x ?? 0.5), root.needW, root.pictureWidth)
            y: root.place(Number(root.frame?.y ?? 0.5), root.needH, root.pictureHeight)
            width: root.pictureWidth
            height: root.pictureHeight
            source: root.source
            fillMode: Image.Stretch
            loadHeight: Math.min(2048, 2 * root.pictureHeight)
            play: root.play
            antialiasing: root.turn !== 0
            // Mirrored about its own middle.
            transform: Scale {
                origin.x: art.width / 2
                xScale: root.frame?.flip ? -1 : 1
            }
        }
    }
}
