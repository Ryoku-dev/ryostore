import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import shell.services as Ryoku
import "../../../Core"
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/Bar"
import "../../../Modules/Bar/Styles/Convex"
import "../../../Modules/Bar/Styles/Gaming"
import "../../../Modules/Settings"

// Ryoku bar entry for minflair, replacing upstream's shell.qml. It keeps the
// same bar surfaces: the metrics surface that reserves the bar's space, the
// gaming bar, the overlay window where Island and Convex unfold their panels,
// and Convex's desktop frame. Launcher, clipboard, wallpapers, power menu,
// control center, keybinds and lock screen are separate Ryoku contributions;
// while this bar is on screen they open inside it, as upstream does.
// Upstream's per-widget sockets and its `widgets`/`osd` IPC targets became the
// `minflair` target below; the OSD now follows Ryoku's OSD feed.
Scope {
    id: root

    required property var modelData
    readonly property bool isGaming: DisplayProfileService.gameModeActive
    readonly property bool isConvex: SettingsService.barStyle === "convex"

    Component.onCompleted: {
        SettingsService.registerBar();
        Ryoku.Shells.activeBarEdge = "top";
    }
    Component.onDestruction: {
        AppState.closeAllWidgets();
        SettingsService.unregisterBar();
    }

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSource, Pipewire.defaultAudioSink]
    }

    IpcHandler {
        function toggle(widgetId: string) {
            AppState.toggleWidget(widgetId);
        }

        function open(widgetId: string) {
            AppState.openWidget(widgetId);
        }

        function close(widgetId: string) {
            AppState.closeWidget(widgetId);
        }

        target: "minflair"
    }

    NotificationService {
        id: globalNotificationService
    }

    PanelWindow {
        id: barSurface

        readonly property int barHeight: BarStyleConfig.barHeight(SettingsService.barStyle)
        readonly property int barMarginTop: BarStyleConfig.barMarginTop(SettingsService.barStyle)
        readonly property int barMarginSide: BarStyleConfig.barMarginSide(SettingsService.barStyle)

        screen: root.modelData
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "minflair-bar"
        // Game Mode has its own bar and exclusive zone. This metrics-only
        // surface must not reserve space on top of the gaming bar.
        WlrLayershell.exclusionMode: root.isGaming ? ExclusionMode.Ignore : ExclusionMode.Auto
        color: "transparent"
        focusable: false
        implicitHeight: !SettingsService.settingsLoaded ? 0 : (barMarginTop + barHeight)
        visible: SettingsService.settingsLoaded

        anchors {
            top: true
            left: true
            right: true
        }

        mask: Region {
        }

    }

    PanelWindow {
        id: gamingBarSurface

        screen: root.modelData
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "minflair-gaming-bar"
        WlrLayershell.exclusiveZone: root.isGaming ? Constants.gamingBarHeight : 0
        color: root.isGaming ? Theme.bg : "transparent"
        focusable: false
        implicitHeight: Constants.gamingBarHeight
        visible: SettingsService.settingsLoaded

        anchors {
            top: true
            left: true
            right: true
        }

        GamingBar {
            anchors.fill: parent
            notificationService: globalNotificationService
            visible: root.isGaming
            enabled: root.isGaming
        }

        mask: Region {
            Region {
                x: 0
                y: 0
                width: root.isGaming ? gamingBarSurface.width : 0
                height: root.isGaming ? Constants.gamingBarHeight : 0
            }

        }

    }

    // Both bar windows stay mapped while the bar runs. WlrLayershell destroys
    // its backing window when it becomes invisible, and Quickshell/Qt can crash
    // while tearing that window down, so style switches must not hide them.
    // Each window deactivates itself through its mask/content instead.
    BarOverlayWindow {
        screen: root.modelData
        notificationService: globalNotificationService
        barSurface: barSurface
        visible: SettingsService.settingsLoaded
    }

    ConvexDesktop {
        screen: root.modelData
        notificationService: globalNotificationService
        visible: SettingsService.settingsLoaded
    }

    GamingOverlay {
        screen: root.modelData
        notificationService: globalNotificationService
    }

    WidgetLoader {
        widgetId: "minflair_settings"
        exclusive: false

        sourceComponent: Component {
            Settings {
            }

        }

    }

}
