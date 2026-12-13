import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.iris.closeConfirm
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Confirms a window close before it happens, when `closeConfirm.enabled` is set.
// The trigger arrives over the `closeConfirm` IPC target — the compositor's
// close-window keybind calls it while the iRiS bar style is active — and the
// window is closed through the window-manager seam, never a compositor command.
Scope {
    id: root

    // Window captured at the moment of trigger (prevents a race with focus).
    property var targetWindow: null
    property var dialogScreen: null
    property bool dialogVisible: false

    // Debounce to prevent a double-trigger.
    property bool _busy: false
    Timer {
        id: debounce
        interval: 200
        onTriggered: root._busy = false
    }

    readonly property bool confirmEnabled: Config.options?.closeConfirm?.enabled ?? false

    function processWindow(win): void {
        if (root.confirmEnabled) {
            root.targetWindow = win
            root.dialogScreen = GlobalStates.focusedScreen
            root.dialogVisible = true
        } else {
            root.closeWindowFast(win)
        }
    }

    function _acceptTrigger(): bool {
        if (root._busy)
            return false
        root._busy = true
        debounce.restart()
        return true
    }

    /// Close window confirmation dialog. Shows a prompt before closing the focused window.
    /// By default, confirmation is disabled (closes immediately). Enable it with `closeConfirm.enabled`.
    IpcHandler {
        target: "closeConfirm"

        /// Show close confirmation for the focused window (read from the window-manager seam).
        function trigger(): void {
            if (!root._acceptTrigger())
                return
            const win = CompositorService.activeWindow
            if (win?.id)
                root.processWindow(win)
        }

        /// Close or confirm the exact window the keybind captured
        function triggerWindow(windowId: int, appId: string): void {
            if (windowId <= 0 || !root._acceptTrigger())
                return
            root.processWindow({
                id: windowId,
                app_id: appId
            })
        }

        /// Dismiss the dialog without closing
        function close(): void {
            root.dialogVisible = false
            root.targetWindow = null
            root.dialogScreen = null
        }
    }

    function closeWindowFast(win): void {
        if (!win?.id)
            return
        const appId = String(win?.app_id ?? "").toLowerCase()
        if (appId === "spotify") {
            MinimizedWindows.minimize(win.id)
            return
        }
        CompositorService.closeWindow(win.id)
    }

    function confirmClose(): void {
        if (targetWindow)
            closeWindowFast(targetWindow)
        dialogVisible = false
        targetWindow = null
        dialogScreen = null
    }

    function cancel(): void {
        dialogVisible = false
        targetWindow = null
        dialogScreen = null
    }

    Loader {
        active: root.dialogVisible

        sourceComponent: PanelWindow {
            screen: root.dialogScreen ?? GlobalStates.focusedScreen

            anchors {
                top: true
                left: true
                right: true
                bottom: true
            }

            color: "transparent"
            WlrLayershell.namespace: "quickshell:closeConfirm"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.layer: WlrLayer.Overlay
            exclusionMode: ExclusionMode.Ignore

            Loader {
                id: contentLoader
                anchors.fill: parent
                focus: true
                // A family draws its own confirmation (Plugins part "closeConfirm"). Ryoku: Shima only ever wears
                // iRiS, so the fallback is iRiS's confirmation too, not iNiR's Material one (not vendored). Every content declares targetWindow as required: a family's file loads through
                // setSource with it as an initial property, since a bare source URL fails to Loader.Error and would
                // leave this keyboard-exclusive fullscreen window with no way out.
                readonly property string familySource: Plugins.part(Plugins.active, "closeConfirm")
                function pick(): void {
                    if (familySource.length > 0) setSource(familySource, { targetWindow: root.targetWindow })
                    else sourceComponent = irisContent
                }
                Component.onCompleted: pick()
                onFamilySourceChanged: pick()
                onLoaded: if (item) item.forceActiveFocus()

                Binding {
                    target: contentLoader.item
                    when: contentLoader.item !== null
                    property: "targetWindow"
                    value: root.targetWindow
                }
                Connections {
                    target: contentLoader.item
                    ignoreUnknownSignals: true
                    function onConfirm(): void { root.confirmClose() }
                    function onCancel(): void { root.cancel() }
                }

                Component {
                    id: irisContent
                    IrisCloseConfirmContent {
                        targetWindow: root.targetWindow
                    }
                }
            }
        }
    }
}
