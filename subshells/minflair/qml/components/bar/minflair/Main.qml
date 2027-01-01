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
import "../../../Modules/PackageManager"
import "../../../Modules/ScreenCapture"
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
    // Every screen keeps its surfaces mapped; panels open on the first one, and
    // the others drop their bar when "Secondary Screen Bar" is off.
    readonly property bool isPrimary: !!modelData && Quickshell.screens.length > 0 && modelData.name === Quickshell.screens[0].name
    readonly property bool barEnabled: isPrimary || SettingsService.barShowSecondary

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
        // Upstream folded its system usage panel into the dashboard; bound shortcuts keep working.
        function known(widgetId: string): string {
            return widgetId === "systemUsage" ? "dashboard" : widgetId;
        }

        // Without the AUR there is no package window: a typed command gets Ryoku's Updates page.
        function elsewhere(widgetId: string): bool {
            if (widgetId !== "packagemanager" || SettingsService.packageWindowHere)
                return false;
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"]);
            return true;
        }

        function toggle(widgetId: string) {
            if (!elsewhere(widgetId))
                AppState.toggleWidget(known(widgetId));
        }

        function open(widgetId: string) {
            if (!elsewhere(widgetId))
                AppState.openWidget(known(widgetId));
        }

        function close(widgetId: string) {
            AppState.closeWidget(known(widgetId));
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
        WlrLayershell.exclusionMode: (!root.barEnabled || root.isGaming) ? ExclusionMode.Ignore : ExclusionMode.Auto
        color: "transparent"
        focusable: false
        implicitHeight: (!SettingsService.settingsLoaded || !root.barEnabled) ? 0 : (barMarginTop + barHeight)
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
        WlrLayershell.exclusiveZone: (root.barEnabled && root.isGaming) ? Constants.gamingBarHeight : 0
        color: (root.barEnabled && root.isGaming) ? Theme.bg : "transparent"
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
            visible: root.barEnabled && root.isGaming
            enabled: root.barEnabled && root.isGaming
        }

        mask: Region {
            Region {
                x: 0
                y: 0
                width: (root.barEnabled && root.isGaming) ? gamingBarSurface.width : 0
                height: (root.barEnabled && root.isGaming) ? Constants.gamingBarHeight : 0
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
        barEnabled: root.barEnabled
        panelsEnabled: root.isPrimary
        slideProgress: AppState.barSlideProgress
        visible: SettingsService.settingsLoaded
    }

    ConvexDesktop {
        screen: root.modelData
        barEnabled: root.barEnabled
        panelsEnabled: root.isPrimary
        slideProgress: AppState.barSlideProgress
        notificationService: globalNotificationService
        visible: SettingsService.settingsLoaded
    }

    GamingOverlay {
        screen: root.modelData
        panelsEnabled: root.isPrimary
        notificationService: globalNotificationService
    }

    // Upstream's ShellModules.qml hosts screen capture in its own window, in every bar style.
    // One per desktop, not one per screen.
    WidgetLoader {
        widgetId: "screenshot"
        enabled: root.isPrimary
        keepLoaded: item !== null && item.pendingPhoto

        sourceComponent: Component {
            OverlayWindow {
                id: captureWindow

                readonly property bool pendingPhoto: toolbar.pendingPhoto

                widgetId: "screenshot"
                positionAtBottom: true
                visible: _windowVisible && !toolbar.hidden
                onWidgetClosed: {
                    if (!pendingPhoto)
                        toolbar.cancel();

                }
                bottomOffset: SettingsService.barConvexMode && !DisplayProfileService.gameModeActive ? Constants.sizeLg : Constants.sizeXs
                contentPadding: 0
                windowRadius: toolbar.outerRadius
                enableShadow: true
                initialFocusItem: toolbar.initialFocusItem
                preferredWidth: toolbar.implicitWidth
                preferredHeight: toolbar.implicitHeight

                ScreenCaptureContent {
                    id: toolbar

                    widget: captureWindow
                    anchors.fill: parent
                }

            }

        }

    }

    PackageWindow {
    }

    WidgetLoader {
        widgetId: "minflair_settings"
        exclusive: false
        enabled: root.isPrimary
        on_IsActiveChanged: AppState.settingsShown = _isActive
        Component.onDestruction: if (enabled) AppState.settingsShown = false

        sourceComponent: Component {
            Settings {
            }

        }

    }

}
