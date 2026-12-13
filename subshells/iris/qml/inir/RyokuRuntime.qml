pragma Singleton
import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.iris
import inir.modules.iris.onScreenDisplay
import shell.services as Ryoku

Singleton {
    id: runtime
    property int barUsers: 0
    property int fullUsers: 0
    // Parts selected on their own in Hub (qml/components/<kind>/iris-*). They
    // boot the runtime's state but never the panel set, which only the bar and
    // the complete subshell bring; each part hosts its own panel.
    property int componentUsers: 0
    property int osdUsers: 0
    // The wallpaper-picker part is the picker selected in Ryoku, so "Picker: Material" (hand the open to Ryoku's
    // selected picker) opens Shima's own instead of handing it back and forth.
    property int pickerUsers: 0
    readonly property bool ownPicker: pickerUsers > 0
    // Spotlight is the launcher selected in Ryoku: Shima's bar hosts it in its chassis (it grows out of the Island)
    // and the standalone launcher surface stands down while the bar runs.
    property int launcherUsers: 0
    readonly property bool ownLauncher: launcherUsers > 0
    readonly property bool barActive: barUsers > 0
    readonly property bool fullActive: fullUsers > 0
    readonly property bool active: barActive || fullActive
    readonly property bool componentActive: componentUsers > 0
    readonly property bool booted: active || componentActive

    function acquire(part) {
        if (part === "bar") barUsers++
        else if (part === "full") fullUsers++
        else {
            componentUsers++
            if (part === "osd") osdUsers++
            else if (part === "wallpaperPicker") pickerUsers++
            else if (part === "launcher") launcherUsers++
        }
    }
    function release(part) {
        if (part === "bar") barUsers = Math.max(0, barUsers - 1)
        else if (part === "full") fullUsers = Math.max(0, fullUsers - 1)
        else {
            componentUsers = Math.max(0, componentUsers - 1)
            if (part === "osd") osdUsers = Math.max(0, osdUsers - 1)
            else if (part === "wallpaperPicker") pickerUsers = Math.max(0, pickerUsers - 1)
            else if (part === "launcher") launcherUsers = Math.max(0, launcherUsers - 1)
        }
    }
    onBootedChanged: {
        if (booted && Config.ready) boot.restart()
        else if (!booted) {
            boot.stop()
            GlobalStates.shellEntryReady = false
            GlobalStates.deferredPanelsReady = false
        }
    }
    Connections {
        target: Config
        function onReadyChanged() { if (Config.ready && runtime.booted) boot.restart() }
    }
    Timer {
        id: boot
        interval: 200
        onTriggered: {
            GlobalStates.shellEntryReady = true
            GlobalStates.deferredPanelsReady = true
        }
    }
    Binding {
        when: runtime.active
        target: Ryoku.Shells
        property: "notificationMs"
        value: Math.round(Math.max(2000, Math.min(12000, Number(Ryoku.Config.inir?.iris?.notifications?.duration ?? 4000))))
    }
    Loader {
        active: runtime.active && Config.ready && Directories.ready
        sourceComponent: ShellIrisPanelsImpl {
            barPanels: runtime.barActive
            extraPanels: runtime.fullActive
        }
    }
    Loader {
        active: runtime.fullActive && Config.ready && Directories.ready
        source: Qt.resolvedUrl("FullPanels.qml")
    }
    // The OSD selected on its own. The bar and the complete subshell show
    // their OSD through the panel set (or the Island) instead.
    LazyLoader {
        active: runtime.osdUsers > 0 && !runtime.active && Config.ready && Directories.ready
        component: IrisOSD {}
    }
}
