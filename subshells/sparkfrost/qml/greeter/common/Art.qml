import QtQuick

// A picture, or a moving one (GIF, animated WebP).
AnimatedImage {
    id: root

    readonly property real ratio: root.implicitHeight > 0 ? root.implicitWidth / root.implicitHeight : 1
    property real loadHeight: 0
    property bool play: true

    playing: root.play
    asynchronous: true
    smooth: true
    mipmap: true
}
