import QtQuick
import "../../Core"
import "../../Core/Services"
import "../../Core/Windows"

OverlayWindow {
    id: root

    widgetId: "wallpaper"
    enableShadow: true
    positionAtBottom: true
    preferredWidth: content.implicitWidth + (contentPadding * 2)
    preferredHeight: content.implicitHeight + (contentPadding * 2)
    initialFocusItem: content.initialFocusItem
    onWidgetOpened: {
        content.resetWallpaperSelector();
    }

    WallpaperSelectorContent {
        id: content

        widget: root
    }

}
