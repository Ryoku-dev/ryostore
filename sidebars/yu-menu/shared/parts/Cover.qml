import QtQuick

// The track's cover, or a note on the style's plate.
Item {
    id: root

    property var look
    property string art: ""
    property real corner: 4

    Plate {
        anchors.fill: parent
        radius: root.look.ink ? Math.min(width / 2, root.corner * 2) : root.look.radius
        chamfer: root.look.galdr ? root.corner : 0
        fill: root.look.ink && root.width < 60 ? root.look.faint : root.look.alpha(root.look.raised, 0.8)
    }
    Icon {
        anchors.centerIn: parent
        visible: picture.status !== Image.Ready
        name: "note"
        size: Math.min(root.width, root.height) * 0.5
        tone: root.look.muted
    }
    Image {
        id: picture
        anchors.fill: parent
        anchors.margins: root.look.brutal ? 0 : root.look.ink ? Math.min(8, root.width * 0.12) : root.corner * 0.6
        source: root.art
        sourceSize: Qt.size(root.width * 2, root.height * 2)
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        clip: true
    }
}
