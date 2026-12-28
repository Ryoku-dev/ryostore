pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.iris.style
import inir.modules.iris.components

// The second line of the reel and the mosaic: where the list stands on the left, what to do with it on the right. The
// line above keeps only the source, the search and the layout.
RowLayout {
    id: root

    required property var engine
    // The reel folds its web filters behind a key; the mosaic always shows them.
    property bool foldsFilters: false
    property bool filtersOpen: false
    signal filtersToggled()
    readonly property real d: IrisStyle.density

    spacing: Math.round(8 * root.d)

    Item {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        implicitHeight: Math.max(Math.round(36 * root.d), context.visible ? context.implicitHeight : 0)
        WallpaperContext {
            id: context
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: implicitHeight
            visible: context.filled && (root.engine.query.length === 0 || root.engine.online)
            engine: root.engine
            layer.enabled: contextEdge.active
            layer.effect: MultiEffect { maskEnabled: true; maskSource: contextEdge.mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        }
        IrisScrollEdge {
            id: contextEdge
            flick: context
            anchors.fill: context
            visible: context.visible
            horizontal: true
            reach: Math.round(24 * root.d)
            blurs: false
        }
    }
    WallpaperOrder { engine: root.engine }
    WallpaperGlyphButton {
        visible: root.engine.onlineEnabled
        glyph: "travel_explore"
        implicitWidth: Math.round(36 * root.d)
        Accessible.name: Translation.tr("Online wallpapers")
        onClicked: Wallhaven.openBrowser(root.engine.online ? root.engine.provider : "wallhaven",
            root.engine.online ? root.engine.query : "", root.engine.targetMonitor, root.engine.selectionTarget)
    }
    WallpaperGlyphButton {
        visible: root.foldsFilters && root.engine.online && (root.engine.filtersShaped || root.engine.ranged)
        glyph: "tune"
        implicitWidth: Math.round(36 * root.d)
        selected: root.filtersOpen || root.engine.filtersOn > 0
        Accessible.name: Translation.tr("Filters")
        onClicked: root.filtersToggled()
    }
    WallpaperGlyphButton {
        glyph: root.engine.online ? "refresh" : "shuffle"
        implicitWidth: Math.round(36 * root.d)
        enabled: root.engine.online || root.engine.count > 0
        Accessible.name: root.engine.online ? Translation.tr("Refresh") : Translation.tr("Random wallpaper")
        onClicked: root.engine.online ? root.engine.searchOnline(1, true) : root.engine.shuffle()
    }
    WallpaperGlyphButton {
        glyph: "grid_on"
        implicitWidth: Math.round(36 * root.d)
        selected: Wallpapers.glyphs
        Accessible.name: Translation.tr("Draw the wallpaper as glyphs")
        onClicked: Config.setNestedValue("background.effects.glyphs.enable", !Wallpapers.glyphs)
    }
}
