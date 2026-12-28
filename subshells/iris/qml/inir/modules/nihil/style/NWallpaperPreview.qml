pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common.widgets
import inir.modules.common.glyph

// The picture a settings preview actually represents. Glyph previews borrow the window's
// effective wallpaper texture, and crop it to their own frame without a separate renderer.
Item {
    id: root
    clip: true
    // Which part a wide crop keeps: 0 the top, 0.5 the middle.
    property real keep: 0.5
    readonly property var screen: root.QsWindow.window?.screen ?? Quickshell.screens[0] ?? null
    // The glyphs over the wallpaper move by themselves; a still picture does not.
    readonly property bool moving: picture.ready
    readonly property real aspect: (root.screen?.width ?? 1920) / Math.max(1, root.screen?.height ?? 1080)

    Image {
        id: still
        anchors.fill: parent
        visible: !Wallpapers.glyphs
        source: root.visible && visible ? Wallpapers.effectiveWallpaperUrl : ""
        asynchronous: true
        retainWhileLoading: true
        sourceSize.width: Math.max(1, Math.ceil(root.width))
        fillMode: Image.PreserveAspectCrop
        verticalAlignment: root.keep < 0.4 ? Image.AlignTop : Image.AlignVCenter
    }
    GlyphField {
        surface: "settings"
        anchors.fill: parent
        source: still
        active: still.visible
        tint: NihilStyle.accent
    }
    WallpaperMaterialSource {
        id: picture
        screen: root.screen
        active: root.visible && Wallpapers.glyphs && root.width > 0 && root.height > 0
    }
    ShaderEffect {
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) * root.keep)
        width: Math.max(root.width, root.height * root.aspect)
        height: width / root.aspect
        visible: picture.ready
        property variant source: picture.texture
    }
}
