import QtQuick
import Quickshell.Widgets
import inir.modules.common

Item {
    id: root

    property real size: Lattice.s(32)
    property string accountName: ""
    property int index: 0
    readonly property bool hasPicture: picture.status === Image.Ready
    readonly property string primary: Directories.userAvatarSourcePrimary
    onPrimaryChanged: root.index = 0

    implicitWidth: root.size
    implicitHeight: root.size

    ClippingRectangle {
        anchors.fill: parent
        radius: width / 2
        color: root.accountName && !root.hasPicture ? Lattice.accent : Lattice.layer
        border.width: 1
        border.color: Lattice.strokeCard

        Image {
            id: picture
            anchors.fill: parent
            source: Directories.avatarSourceAt(root.index)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            mipmap: true
            sourceSize.width: root.size * 2
            sourceSize.height: root.size * 2
            visible: root.hasPicture
            onStatusChanged: {
                if (picture.status === Image.Error && root.index + 1 < Directories.userAvatarPaths.length)
                    root.index += 1
            }
        }
        LText {
            anchors.centerIn: parent
            visible: !root.hasPicture && root.accountName.length > 0
            text: root.accountName.charAt(0).toUpperCase()
            color: Lattice.accentInk
            font.pixelSize: Math.round(root.size * 26 / 64)
            strong: true
        }
        LIcon {
            anchors.centerIn: parent
            visible: !root.hasPicture && !root.accountName
            name: "person"
            filled: true
            size: Math.round(root.size * 0.5)
            color: Lattice.textSecondary
        }
    }
}
