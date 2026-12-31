pragma Singleton
import QtQuick
import Quickshell
import "."

// Ryoku adapter for upstream services/AppState.qml. Upstream watches state files
// its scripts write (/tmp and ~/.local/state/hakuspace) for the active backend,
// the Taskbar/Dockbar requests, Keep Awake and the Cava underbar.
// Inside Ryoku:
// - the backend is always Hikai (the Classic variant is not ported);
// - the Taskbar layout is the item's own setting (ShellSettingsStore);
// - the Dockbar is requested while a hakuspace-dock entry is loaded (each one
//   counts itself in `dockbarHosts`, one per screen), and the Taskbar layout
//   applies while this item's bar is loaded (BarTransitionState.hostActive).
QtObject {
    id: root

    readonly property string shellBackend: "hikai"
    // The Cava underbar is the item's own setting; following the bar's edge is not ported.
    readonly property bool cavaLayerState: ShellSettingsStore.underbar
    readonly property string cavaColorMode: ShellSettingsStore.underbarColor
    readonly property string cavaPosition: ShellSettingsStore.underbarPosition
    readonly property bool cavaDynamicPosition: false
    // Ryogami owns wallpaper rotation; HakuSpace's random-wallpaper timer is not ported.
    readonly property bool wallpaperRotationActive: false

    readonly property bool taskbarManualState: BarTransitionState.hostActive && ShellSettingsStore.taskbar
    property int dockbarHosts: 0
    readonly property bool dockbarManualState: root.dockbarHosts > 0
    readonly property bool idleInhibited: RyokuBridge.quickActionStates.idleInhibit.enabled
    readonly property int cavaHeight: ShellSettingsStore.underbarHeight
}
