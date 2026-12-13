pragma ComponentBehavior: Bound

import stage.modules.common as PlatformTime
import stage as Stage
import QtQuick
import Quickshell
import shell.services as HostServices
import "shared/common"
import "bar/island/core"
import "extras/mediaControls"
import "extras/bluetoothConnectionPopup"
import "extras/bluetoothPairing"
import "extras/modeFlashPopup"
import "extras/alarmRingingPopup"
import "extras/timerAlertPopup"
import "extras/screenCorners"
import "extras/wrappedFrame"
import "shared/common/panels/windowSwitcher"
import "shared/services"
import "shared"

Scope {
    id: scene

    property var modelData: null

    readonly property bool usingWrappedFrame: Config.options.appearance.fakeScreenRounding === 3

    Component.onCompleted: {
        Runtime.subshellUsers++;
        Qt.callLater(scene.syncWallpaperPath);
    }
    Component.onDestruction: Qt.callLater(() => Runtime.subshellUsers--)

    // The two sidebars, the modes overlay and the window switcher draw nothing
    // until asked, and their trees take seconds to compile. They load by URL in
    // the background once the Scene is up, so the desktop's first frame and
    // Ryoku's own surfaces never wait for them; their shortcuts and IPC targets
    // register as soon as each finishes.
    Loader {
        asynchronous: true
        source: "extras/sidebarPolicies/SidebarPolicies.qml"
    }
    Loader {
        asynchronous: true
        source: "extras/sidebarDashboard/SidebarDashboard.qml"
    }

    // The session screen and the password prompt are separate parts
    // (components/powerMenu/imi-session, components/polkit/imi-polkit), which
    // imi-default selects with this bundle.
    MediaControls {}

    Loader {
        active: !IslandPolicy.ownsBluetoothPopup
        sourceComponent: BluetoothConnectionPopup {}
    }
    BluetoothPairing {}
    Loader {
        active: !IslandPolicy.ownsModeFlash && Config.options.modes.overlayEnabled
        sourceComponent: ModeFlashPopup {}
    }
    Loader {
        active: AlarmService.ringingAlarmIndex !== -1 && PlatformTime.Config.options.time.alarms.useFullscreenPopup
        sourceComponent: AlarmRingingPopup {}
    }
    Loader {
        active: TimerAlerts.alert !== null
        sourceComponent: TimerAlertPopup {}
    }
    ScreenCorners {}

    Loader {
        active: scene.usingWrappedFrame
        sourceComponent: WrappedFrame {}
    }
    Loader {
        active: Config.options.modes.overlayEnabled
        asynchronous: true
        source: "extras/modes/ModesApp.qml"
    }
    Loader {
        asynchronous: true
        source: "shared/common/panels/windowSwitcher/WindowSwitcherPanel.qml"
    }
    WindowSwitcherPeek {}

    LazyLoader {
        active: GlobalStates.recordingToolbarOpen || GlobalStates.recordingCountdownActive
        source: active ? "extras/recordingToolbar/RecordingToolbar.qml" : ""
    }

    // Edit Mode's chrome (shared/editor), which ii's family mounts beside the
    // background. Loaded by URL only while the mode is on or on its way out:
    // `editMode open` (or the editModeToggle shortcut) creates it with its
    // surface, and it is destroyed once the exit has finished.
    LazyLoader {
        active: GlobalStates.editMode || GlobalStates.editProgress > 0
        source: Qt.resolvedUrl("shared/editor/EditModeChrome.qml")
    }
    // Imi's Edit Mode and Ryoku's Stage Editor are two chromes framing the same
    // desktop: the one asked for last takes the screen and the other closes.
    Connections {
        target: GlobalStates
        function onEditModeChanged() {
            if (GlobalStates.editMode && Stage.GlobalStates.editMode)
                Stage.GlobalStates.closeEditMode();
        }
    }
    Connections {
        target: Stage.GlobalStates
        function onEditModeChanged() {
            if (Stage.GlobalStates.editMode && GlobalStates.editMode)
                GlobalStates.closeEditMode();
        }
    }

    // background.wallpaperPath follows the host Session wallpaper (used by
    // the sidebar banner and search previews).
    function syncWallpaperPath() {
        const live = HostServices.Session.wallpaper || "";
        if (live !== "" && Config.ready && Config.options.background.wallpaperPath !== live)
            Config.options.background.wallpaperPath = live;
    }
    Connections {
        target: HostServices.Session
        function onWallpaperChanged() { scene.syncWallpaperPath(); }
    }

}
