import QtQuick
import Quickshell
import "../../../hakuspace/services"
import "../../../hakuspace/components" as Components
import "../../../hakuspace/components/base" as Base

// Ryoku wallpaperPicker controller for HakuSpace's wallpaper browser. Ryoku's route
// calls show/hide/toggle; the surfaces are upstream's, hosted per screen below.
Item {
    id: root
    readonly property bool shown: UiState.activePanel === "wallpaper"
    function show(mon) { UiState.openWallpaperQuick(root.screenName(mon)) }
    function hide() { UiState.closeWallpaper() }
    function toggle(mon) { if (root.shown) root.hide(); else root.show(mon) }
    function stateDump() { return JSON.stringify({shown: root.shown}) }
    function screenName(mon) { return mon || (Quickshell.screens.length ? Quickshell.screens[0].name : "") }
    Variants {
        model: Quickshell.screens
        Item {
            id: host
            required property var modelData
            Base.LifecycleLoader {
                requested: UiState.wallpaperQuickActive && UiState.wallpaperScreenName === host.modelData.name
                Components.WallpaperQuickOverlay { modelData: host.modelData }
            }
            Base.LifecycleLoader {
                requested: UiState.wallpaperWorkspaceActiveFor(host.modelData.name)
                Components.WallpaperWorkspace { modelData: host.modelData }
            }
        }
    }
}
