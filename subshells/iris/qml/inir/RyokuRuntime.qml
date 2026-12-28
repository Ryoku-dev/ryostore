pragma Singleton
import QtQuick
import Quickshell
import inir.modules.common
import inir.services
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
    // iRiS's frame is up and paints the bodies handed to it.
    readonly property bool irisFrame: barActive || fullActive && Plugins.active === "iris"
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
    // A part chosen on its own runs no ShimaShell, which is what fills the panel list for a family.
    readonly property bool lacksPanels: booted && !fullActive && Config.ready && Plugins.ready
        && (barActive ? !(Config.options?.enabledPanels ?? []).includes("irisBar")
            : !Plugins.panels("iris").some(panel => (Config.options?.enabledPanels ?? []).includes(panel)))
    onLacksPanelsChanged: if (lacksPanels) Qt.callLater(() => Config.setNestedValue("enabledPanels",
        Array.from(new Set([...(Config.options?.enabledPanels ?? []), ...Plugins.panels("iris")]))))
    onBootedChanged: {
        if (booted && Config.ready) boot.restart()
        else if (!booted) {
            boot.stop()
            GlobalStates.shellEntryReady = false
            GlobalStates.deferredPanelsReady = false
        }
    }
    // A level asked for while the old family could not show it (quick settings open) would stay up in the new one for good.
    Connections {
        target: Plugins
        function onActiveChanged() {
            GlobalStates.osdVolumeOpen = GlobalStates.osdBrightnessOpen = GlobalStates.osdMicOpen = false
            GlobalStates.osdMediaOpen = GlobalStates.osdKeyboardLayoutOpen = GlobalStates.osdConnectionOpen = false
            GlobalStates.pillSurface = ""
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
    // iRiS's own panel set, for the bar selected on its own. The complete subshell gets the panel set of
    // whichever family is on from ShimaShell's family loaders instead, so this stands down then.
    Loader {
        active: runtime.barActive && !runtime.fullActive && Config.ready && Directories.ready
        sourceComponent: ShellIrisPanelsImpl {}
    }
    Loader {
        active: runtime.fullActive && Config.ready && Directories.ready
        source: Qt.resolvedUrl("ShimaShell.qml")
    }
    Loader {
        active: runtime.fullActive && Config.ready && Directories.ready
        source: Qt.resolvedUrl("FullPanels.qml")
    }
    Loader {
        active: runtime.fullActive && Config.ready && Directories.ready
        source: Qt.resolvedUrl("services/ryoku/AppsPalette.qml")
    }
    // The OSD selected on its own. The bar and the complete subshell show
    // their OSD through the panel set (or the Island) instead.
    LazyLoader {
        active: runtime.osdUsers > 0 && !runtime.active && Config.ready && Directories.ready
        component: IrisOSD {}
    }
}
