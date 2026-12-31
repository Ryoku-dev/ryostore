// qsbar bar root: bind one bar to each real Wayland output, skip transient
// nameless/0x0 placeholder screens, and recreate a BarSlot when that output
// disappears and returns. If a screen remains valid but the layer window loses
// resources or closes, recreate only that window instead of reloading the
// complete Quickshell configuration. This is the single qsbar; the bar form
// (islands · full · fit · dock · notch) is selected via Theme.barShellStyle.

import Quickshell
import Quickshell.Wayland
import QtQuick
import Ryoku.Ui.Singletons
import "panels"
import "controlcenter"
import "core"
import shell.services as Ryoku

Item {
    id: root

    readonly property bool ready: theme.variantSwitching || lifecycleReady()

    width: 0
    height: 0

    Theme {
        id: theme
    }

    property string previousVariant: ""
    property string targetVariant: ""
    property string queuedVariant: ""
    property bool rollingBack: false
    property int variantTicks: 0
    property int stableVariantTicks: 0

    function requestVariant(value) {
        if (value !== "v1" && value !== "v2") return
        if (theme.variantSwitching) {
            queuedVariant = value
            return
        }
        if (value === theme.barVariant) return
        previousVariant = theme.barVariant
        targetVariant = value
        rollingBack = false
        theme.variantError = ""
        theme.variantSwitching = true
        theme.closePopups()
        theme.barUnlocked = false
        theme.barVariant = value
        variantTicks = 0
        stableVariantTicks = 0
        variantCheck.start()
    }

    function completeVariant() {
        theme.variantSwitching = false
        var next = queuedVariant
        queuedVariant = ""
        if (next !== "" && next !== theme.barVariant)
            Qt.callLater(function() { root.requestVariant(next) })
    }
    function restoreVariant(reason) {
        theme.variantError = reason
        rollingBack = true
        theme.barVariant = previousVariant
        variantTicks = 0
        stableVariantTicks = 0
        variantCheck.start()
    }
    function finishVariant() {
        variantCheck.stop()
        if (rollingBack) {
            completeVariant()
            return
        }
        theme.commitBarVariant(targetVariant, function(ok, error) {
            if (ok) root.completeVariant()
            else root.restoreVariant("Could not save " + root.targetVariant + ": " + error)
        })
    }

    Connections {
        target: theme
        function onVariantRequested(value) { root.requestVariant(value) }
    }
    Timer {
        id: variantCheck
        interval: 200
        repeat: true
        onTriggered: {
            if (root.barScreens.length === 0) return
            root.variantTicks++
            root.stableVariantTicks = root.lifecycleReady() ? root.stableVariantTicks + 1 : 0
            if (root.stableVariantTicks >= 10) {
                root.finishVariant()
            } else if (root.variantTicks >= 50) {
                if (!root.rollingBack) {
                    root.restoreVariant("Could not load " + root.targetVariant + "; restored " + root.previousVariant)
                } else {
                    theme.variantError = "Could not restore " + root.previousVariant
                    root.finishVariant()
                }
            }
        }
    }

    function closePopups() { theme.closePopups() }
    function layoutLock() { theme.barUnlocked = false }
    function layoutUnlock() { theme.barUnlocked = true }
    function systemUpdateRefresh() { theme.updateRefreshTick++ }
    function runReactor(kind, arg) { theme.reactorTest(kind, arg) }
    function applyTheme(payload) { theme.ipcApplyTheme(payload) }
    function applyLauncher(payload) { theme.ipcApplyLauncher(payload) }
    function reloadTheme() { theme.ipcReloadTheme() }
    function openPicker(mode) { theme.ipcOpenPicker(mode) }

    // One bar per physical output. The platform list drops transient nameless
    // placeholders and duplicate announcements, so a monitor re-add cannot
    // stack another BarSlot on the same output. A new ShellScreen still replaces
    // the delegate.
    readonly property var barScreens: Ryoku.Screens.uniqueByName(Quickshell.screens)
        .filter(screen => Tokens.barEnabledFor(screen.name))

    function lifecycleReady() {
        if (!theme._widgetsLoaded || barScreens.length === 0) return false

        var controllers = theme.barLayoutControllerKeys()
        if (controllers.length !== barScreens.length) return false

        for (var i = 0; i < barScreens.length; i++) {
            var controller = theme.barLayoutControllers[barScreens[i].name]
            if (!controller || !controller.ready || !controller.ready()) return false
        }
        return true
    }

    function activeScreenStillValid() {
        if (!theme.activePopupScreenName) return false

        for (var i = 0; i < barScreens.length; i++) {
            if (barScreens[i].name === theme.activePopupScreenName) return true
        }

        return false
    }

    function ensureActivePopupScreen() {
        if (barScreens.length === 0) {
            theme.closePopups()
            theme.activePopupScreen = null
            theme.activePopupScreenName = ""
        } else if (!activeScreenStillValid()) {
            if (theme.anyPopupVisible) theme.closePopups()
            theme.activatePopupScreen(barScreens[0])
        }
    }

    onBarScreensChanged: ensureActivePopupScreen()
    Component.onCompleted: ensureActivePopupScreen()

    // Secondary guard for failures that do not replace the ShellScreen object.
    // resourcesLost is followed by closed, so one pending flag handles the pair
    // once. A closed PanelWindow drops its backing layer-shell window; setting
    // visible=true creates a fresh one without resetting the rest of the shell.
    //
    // There is deliberately no give-up. A bar left closed is dead for the rest of
    // the session and only a hand-typed `ryoku reload` brings it back, so the
    // retry backs off instead of stopping. Variants destroys this Scope when it
    // replaces the delegate, which is what bounds the waiting.
    component BarWindowRecovery: Scope {
        id: recovery

        required property var targetWindow
        required property var targetScreen

        property bool pending: false
        property int attempt: 0
        property string reason: ""

        function screenReady() {
            return targetScreen !== null
                && targetScreen.name !== ""
                && targetScreen.width > 0
                && targetScreen.height > 0
        }

        function schedule(reason_) {
            if (pending) return

            pending = true
            attempt = 0
            reason = reason_
            console.warn("[BarWindowRecovery] window lost: " + reason)
            retryTimer.restart()
        }

        Connections {
            target: recovery.targetWindow

            function onResourcesLost() { recovery.schedule("resourcesLost") }
            function onClosed() { recovery.schedule("closed") }
        }

        // Grows with each failed attempt and caps, so a window that needs a moment
        // comes straight back while one that cannot map costs almost nothing.
        readonly property int retryDelay: Math.min(750 * Math.max(1, recovery.attempt), 15000)

        Timer {
            id: retryTimer
            interval: recovery.retryDelay
            repeat: false
            onTriggered: {
                // Mid-teardown the screen has no geometry yet. Wait for it rather
                // than abandoning the window: if Variants is replacing the
                // delegate this Scope goes with it, so waiting cannot outlive the
                // surface it belongs to.
                if (!recovery.screenReady()) {
                    retryTimer.restart()
                    return
                }

                recovery.attempt++
                console.warn("[BarWindowRecovery] recreating bar window (attempt "
                             + recovery.attempt + ")")
                recovery.targetWindow.visible = true
                verifyTimer.restart()
            }
        }

        Timer {
            id: verifyTimer
            interval: 1200
            repeat: false
            onTriggered: {
                if (recovery.targetWindow.backingWindowVisible) {
                    console.log("[BarWindowRecovery] bar window recovered after "
                                + recovery.attempt + " attempt(s)")
                    recovery.pending = false
                    recovery.attempt = 0
                    return
                }
                retryTimer.restart()
            }
        }
    }

    component PopupDismissLayer: PanelWindow {
        id: dismissLayer

        required property var root
        required property var targetScreen

        screen: targetScreen
        color: Qt.rgba(0, 0, 0, 0.001)
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.focusable: dismissLayer.visible
        WlrLayershell.keyboardFocus: dismissLayer.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        WlrLayershell.namespace: "quickshell-popup-dismiss"
        mask: Region { item: hitArea }

        Rectangle {
            id: hitArea
            x: 0
            y: 0
            width: dismissLayer.width
            height: dismissLayer.height
            color: Qt.rgba(0, 0, 0, 0.001)

            MouseArea {
                anchors.fill: parent
                enabled: dismissLayer.visible
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: dismissLayer.root.closePopups()
            }
        }
        visible: root.anyPopupVisible
            && !root.keyboardPopupVisible
            && targetScreen
            && targetScreen.name !== ""
            && !root.isActivePopupScreenName(targetScreen.name)
    }

    Variants {
        model: theme.barVariant === "v2" ? root.barScreens : []

        delegate: Component {
            BarSlot {
                id: barWindow
                required property var modelData

                root: theme
                screen: modelData

                BarWindowRecovery {
                    targetWindow: barWindow
                    targetScreen: barWindow.modelData
                }
            }
        }
    }
    Variants {
        model: theme.barVariant === "v1" ? root.barScreens : []
        delegate: Component {
            V1BarSlot {
                id: v1Window
                required property var modelData
                root: theme
                screen: modelData
                BarWindowRecovery {
                    targetWindow: v1Window
                    targetScreen: v1Window.modelData
                }
            }
        }
    }


    Variants {
        model: root.barScreens

        delegate: Component {
            PopupDismissLayer {
                required property var modelData

                root: theme
                targetScreen: modelData
            }
        }
    }

    TooltipOverlay { root: theme }
    DashboardPopup { root: theme }
    PowerProfilePanel { root: theme }
    MemoryPanel { root: theme }
    CpuPanel { root: theme }
    GpuPanel { root: theme }
    ThermalsPanel { root: theme }
    StoragePanel { root: theme }
    AiUsagePanel { root: theme }
    VolumePanel { root: theme }
    TrayPanel { root: theme }
    NotificationPanel { root: theme }
    NetworkPanel { root: theme }
    BluetoothPanel { root: theme }
    BatteryPanel { root: theme }
    PluginPanel { root: theme }
    BrightnessPanel { root: theme }
    MprisPanel { root: theme }
    WorkspacePanel { root: theme }
    ControlCenter { id: controlCenter; root: theme }
    TrayMenu { root: theme }

    // The image picker (tanzaku, hearthstone, carousel) is the wallpaper
    // picker part `qsbar-picker` (qml/components/wallpaperPicker/); the bar
    // reaches it through Ryoku's wallpaper-picker route. The media browsers
    // stay bar popups, in the pickerStyle look.
    LazyLoader { active: theme.mediaBrowserVisible && (theme.pickerStyle === "tanzaku" || theme.pickerStyle === "");  MediaBrowserPanel        { root: theme } }
    LazyLoader { active: theme.mediaBrowserVisible && theme.pickerStyle === "hearthstone";                             MediaBrowserHearthstone  { root: theme } }
    LazyLoader { active: theme.mediaBrowserVisible && theme.pickerStyle === "carousel";                                MediaBrowserCarousel     { root: theme } }

    Binding {
        target: QsbarSettings
        property: "center"
        value: controlCenter
    }

    SettingsIpc {
        theme: theme
        controlCenter: controlCenter
    }

    // Theme.openBarSettings() (the contract-4 root API) requests the panel; the
    // panel lives here, so wire the request to the ControlCenter instance.
    Connections {
        target: theme
        function onBarSettingsOpenRequested(route) { controlCenter.open(route) }
    }
}
