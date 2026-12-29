// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS wallpaper picker (modules/iris/wallpaper: Reel, Mosaic and Browser over the person's
// wallpapers) as Ryoku's wallpaper picker (Super+W). The library is Ryogami's and the choice is applied through
// Ryogami (WallpaperEngine's Ryoku seam); the picker never renders the wallpaper. While Shima's bar runs, the Island
// grows into the picker on its own chassis; otherwise this part shows it on its own layer of the chosen screen.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import inir
import inir.modules.common
import inir.modules.iris.frame
import inir.modules.iris.wallpaper
import shell.services as Ryoku

Scope {
    id: root

    readonly property bool shown: GlobalStates.wallpaperSelectorOpen
    readonly property bool barHosts: RyokuRuntime.fullActive || (RyokuRuntime.barActive && Config.ready)

    function show(mon) {
        GlobalStates.wallpaperSelectorTargetMonitor = String(mon ?? "")
        GlobalStates.wallpaperSelectorOpen = true
    }
    function hide() { GlobalStates.wallpaperSelectorOpen = false }
    function toggle(mon) {
        if (root.shown) root.hide()
        else root.show(mon)
    }
    function stateDump() {
        return JSON.stringify({ shown: root.shown, target: GlobalStates.wallpaperSelectorTargetMonitor,
            layout: String(Config.options?.iris?.wallpaper?.layout ?? "reel"), hosted: !root.barHosts })
    }

    Component.onCompleted: RyokuRuntime.acquire("wallpaperPicker")
    Component.onDestruction: {
        if (!root.barHosts) root.hide()
        RyokuRuntime.release("wallpaperPicker")
    }

    LazyLoader {
        activeAsync: !root.barHosts && Config.ready && Directories.ready && GlobalStates.deferredPanelsReady
        component: Variants {
            model: Ryoku.Screens.uniqueByName(Quickshell.screens)

            PanelWindow {
                id: win

                required property var modelData
                readonly property string target: String(GlobalStates.wallpaperSelectorTargetMonitor ?? "")
                readonly property bool here: String(modelData?.name ?? "") === (win.target.length > 0
                    ? win.target : String(GlobalStates.focusedScreen?.name ?? ""))

                screen: modelData
                visible: win.here && (GlobalStates.wallpaperSelectorOpen || (picker.item?.present ?? false))
                color: "transparent"
                surfaceFormat.opaque: false
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "wallpaper-picker"
                WlrLayershell.keyboardFocus: GlobalStates.wallpaperSelectorOpen && win.here
                    ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }

                Connections {
                    target: picker.item
                    ignoreUnknownSignals: true
                    function onPresentChanged(): void { picker.held = picker.item?.present ?? false }
                }

                Loader {
                    id: picker
                    anchors.fill: parent
                    anchors.margins: IrisFrame.band
                    // Held past the close until it has left; a binding on its own item would loop.
                    property bool held: false
                    active: win.here && (GlobalStates.wallpaperSelectorOpen || picker.held)
                    onLoaded: picker.held = picker.item?.present ?? false
                    sourceComponent: IrisWallpaperPicker { screen: win.modelData }
                }
            }
        }
    }
}
