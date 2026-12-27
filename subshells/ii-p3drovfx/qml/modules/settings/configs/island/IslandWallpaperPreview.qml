import QtQuick
import QtQuick.Window
import "../../../ii/wallpaperSelector"

WallpaperSelectorContent {
    compact: true
    screenAspect: Screen.height > 0 ? Screen.width / Screen.height : 16 / 10
}
