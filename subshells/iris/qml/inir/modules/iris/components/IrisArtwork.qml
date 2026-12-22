pragma ComponentBehavior: Bound
import QtQuick
import shell.barkit as PlatformShape
import Quickshell
import Quickshell.Widgets
import inir.modules.common.widgets
import inir.modules.iris.style

Item {
    id: root
    property string source: ""
    // With no cover: the icon of the app an empty player offers to open, instead of a generic note.
    property string appIcon: ""
    property bool circular: false
    property real radius: circular ? width / 2 : Math.min(IrisStyle.tileRadius(width), IrisStyle.radiusTile)
    property real decodeSize: 0
    implicitWidth: 64 * IrisStyle.density
    implicitHeight: implicitWidth
    PlatformShape.StyleRect {
        anchors.fill: parent
        radius: root.radius
        clipContent: cover.status === Image.Ready
        visible: cover.status === Image.Ready
        IrisImage {
            id: cover
            anchors.fill: parent
            source: root.source
            decodeWidth: root.decodeSize > 0 ? root.decodeSize : root.width
            decodeHeight: root.decodeSize > 0 ? root.decodeSize : root.height
            // The shaped layer samples this texture without mipmaps.
            mipmap: false
        }
    }
    // Anything but a cover ready to draw shows the stand-in: a cover loading (or never arriving) left an empty disc (11-02).
    readonly property bool bare: cover.status !== Image.Ready
    IconImage {
        anchors.centerIn: parent
        visible: root.bare && root.appIcon.length > 0
        implicitSize: Math.round(root.width * 0.62)
        source: root.appIcon.length > 0 ? Quickshell.iconPath(root.appIcon, "audio-x-generic") : ""
    }
    MaterialSymbol {
        anchors.centerIn: parent
        visible: root.bare && root.appIcon.length === 0
        text: "music_note"
        iconSize: root.width * 0.55
        color: IrisStyle.subtext
    }
}
