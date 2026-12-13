import QtQuick
import Quickshell
import "../../../services"
import "../../../modules/tansu/launcher"

// Tansu's Wallpapers (upstream WallpaperFace on the landscape phone) on Ryoku's
// wallpaper route (Super+W). With the complete Tansu subshell running they open
// on its one phone, as upstream's shell.qml does; otherwise on upstream's
// corner phone, built only while it is up. Wallpapers are applied through
// Ryogami by WallpaperService.
Scope {
    id: root

    property bool wanted: false
    readonly property var phone: phoneLoader.item
    readonly property bool shown: PhoneLink.panel
        ? PhoneLink.panel.wallpapersOpen
        : !!root.phone && (root.phone.wallpapersOpen || root.phone.shown)

    function screenFor(mon) {
        for (const s of Quickshell.screens)
            if (s.name === mon) return s
        return Quickshell.screens[0] ?? null
    }
    function show(mon) {
        const screen = root.screenFor(mon)
        if (PhoneLink.panel) {
            PhoneLink.panel.openWallpapers(screen)
            return
        }
        root.wanted = true
        if (root.phone)
            root.phone.openWallpapersOn(screen)
        else
            phoneLoader.pending = screen
    }
    function hide() {
        if (PhoneLink.panel) {
            if (PhoneLink.panel.wallpapersOpen)
                PhoneLink.panel.close()
            return
        }
        if (root.phone)
            root.phone.close()
    }
    function toggle(mon) {
        if (root.shown)
            root.hide()
        else
            root.show(mon)
    }
    function stateDump() {
        return { shown: root.shown, onPhone: !!PhoneLink.panel,
                 monitor: root.phone && root.phone.targetScreen ? root.phone.targetScreen.name : "" }
    }

    AppSource {
        id: apps
    }

    Loader {
        id: phoneLoader
        property var pending: null
        active: !PhoneLink.panel && (root.wanted || (!!item && (item.shown || item.wallpapersOpen)))
        sourceComponent: LauncherPhone {
            source: apps
        }
        onLoaded: {
            if (phoneLoader.pending) {
                item.openWallpapersOn(phoneLoader.pending)
                phoneLoader.pending = null
            }
        }
    }

    Connections {
        target: root.phone
        ignoreUnknownSignals: true
        function onShownChanged() {
            if (root.phone && !root.phone.shown && !root.phone.wallpapersOpen)
                root.wanted = false
        }
    }
}
