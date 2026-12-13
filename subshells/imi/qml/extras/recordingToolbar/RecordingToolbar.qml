pragma ComponentBehavior: Bound
import "../.."
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons as RyokuUi
import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/services"

Scope {
    id: rootScope

    RecordingCountdownOverlay {
        id: countdownOverlay
    }

    PanelWindow {
        id: root
        visible: GlobalStates.recordingToolbarOpen
        color: "transparent"

        screen: Quickshell.screens.find(s => s.name === RyokuUi.Wm.focusedOutput) ?? Quickshell.screens[0]

        WlrLayershell.namespace: "quickshell:recordingToolbar"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        exclusionMode: ExclusionMode.Ignore
        exclusiveZone: 0

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        // Only the toolbar itself accepts input; the rest of the screen is click-through
        mask: Region {
            item: toolbarContent
        }

        function hide() {
            GlobalStates.closeRecordingToolbar();
        }

        Timer {
            id: registerGrabTimer
            interval: 0
            onTriggered: GlobalFocusGrab.addDismissable(root)
        }

        onVisibleChanged: {
            if (visible) {
                RecordingSettings.refresh();
                registerGrabTimer.restart();
            } else {
                GlobalFocusGrab.removeDismissable(root);
            }
        }

        Component.onDestruction: GlobalFocusGrab.removeDismissable(root)

        // ── Keyboard Shortcuts ────────────────────────────────────────────────
        Shortcut {
            sequence: "Escape"
            enabled: GlobalStates.recordingToolbarOpen
            onActivated: {
                if (toolbarContent.activeSection !== "") {
                    toolbarContent.collapseSection();
                } else {
                    GlobalStates.closeRecordingToolbar();
                }
            }
        }

        Shortcut {
            sequence: "Return"
            enabled: GlobalStates.recordingToolbarOpen
            onActivated: root.triggerRecord()
        }

        // ── Main Content with Entry / Exit Animation ──────────────────────────
        RecordingToolbarContent {
            id: toolbarContent

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round((root.screen?.height ?? 1080) * 0.10)

            expandedSection: GlobalStates.recordingToolbarSection
            onExpandedSectionChanged: {
                if (GlobalStates.recordingToolbarSection !== expandedSection) {
                    GlobalStates.recordingToolbarSection = expandedSection;
                }
            }

            opacity: GlobalStates.recordingToolbarOpen ? 1.0 : 0.0
            scale: GlobalStates.recordingToolbarOpen ? 1.0 : 0.94
            transformOrigin: Item.Bottom

            Behavior on opacity {
                NumberAnimation {
                    duration: Appearance.animation.elementMoveFast.duration
                    easing.type: Appearance.animation.elementMoveFast.type
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: Appearance.animation.elementMoveFast.duration
                    easing.type: Appearance.animation.elementMoveFast.type
                }
            }

            onCloseRequested: GlobalStates.closeRecordingToolbar()
            onRecordRequested: root.triggerRecord()
        }

        // ── Recording Trigger Functions ──────────────────────────────────────
        function triggerRecord() {
            const countdown = Config.options.screenRecord.countdown ?? 0;
            if (countdown > 0) {
                GlobalStates.recordingCountdownActive = true;
                GlobalStates.closeRecordingToolbar();
                countdownOverlay.start(countdown, () => {
                    root.executeRecording();
                    GlobalStates.recordingCountdownActive = false;
                });
            } else {
                root.executeRecording();
                GlobalStates.closeRecordingToolbar();
            }
        }

        function executeRecording() {
            const mode = toolbarContent.selectedMode || Config.options.screenRecord.mode || "fullscreen";
            if (mode !== "fullscreen" && mode !== "region" && mode !== "window")
                return;
            const args = [Directories.recordScriptPath, "--force-record", `--${mode}`];
            if (Config.options.screenRecord.recordAudio) args.push("--sound");
            if (Config.options.screenRecord.recordMic) args.push("--mic");
            Quickshell.execDetached(args);
        }
    }
}
