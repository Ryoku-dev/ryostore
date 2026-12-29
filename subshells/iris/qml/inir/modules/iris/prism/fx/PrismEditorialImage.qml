pragma ComponentBehavior: Bound
import QtQuick
import inir.modules.common.glyph
import inir.services
import inir.modules.iris.components
import inir.modules.iris.style
import inir.modules.iris.prism.core

// A picture in the settings that comes apart where the pointer goes.
Item {
    id: root
    property string wallpaperPath: ""
    property url source: ""
    property real decodeWidth: Math.max(1, width * 1.5)
    /// The button or card over it, whose hover it follows.
    property Item tracker: root.parent
    objectName: "prism-editorial-artwork"

    IrisImage {
        id: sourceImage
        anchors.fill: parent
        source: root.wallpaperPath.length > 0 ? Wallpapers.stillUrlFor(root.wallpaperPath) : root.source
        decodeWidth: root.decodeWidth
        decodeHeight: Math.max(1, root.height * 1.5)
        onStatusChanged: {
            if (status === Image.Error && root.wallpaperPath.length > 0)
                Wallpapers.pictureUnreadable(Wallpapers.stillPathFor(root.wallpaperPath))
        }
    }
    GlyphField {
        surface: "settings"
        anchors.fill: parent
        source: sourceImage
        tracker: root.tracker
        active: PrismTheme.motion && sourceImage.painted
        tint: PrismTheme.accent
        warmth: IrisStyle.secondaryAccent
        paper: PrismTheme.light
    }
}
