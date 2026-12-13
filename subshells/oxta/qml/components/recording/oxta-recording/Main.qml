pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Ryoku.Ui.Singletons as RyokuUi
import "../../../modules/components"
import "../../../modules/theme"
import "../../../modules/services"
import "../../../config"

// 0xta's recording indicator, on the output Ryoku records. Ambxst shows a live
// capture as the tools menu's record button (ToolsMenu.qml: the stop icon, the
// running time beside it, the error colour) and starts one from its record
// tool (ScreenrecordTool.qml, opened by the 0xta bar). This is that button in
// the record tool's own controls bar, with a pause next to it for Ryoku's
// pausable capture. Everything goes through the ScreenRecorder adapter, so
// Ryoku's Recorder keeps the capture and runs `ryoku-shell record stop|pause`.
//
// It sits in the corner of the edge opposite 0xta's island, clear of 0xta's
// dock: the side away from a side dock, and above a bottom dock that does not
// reserve its own space (an unpinned dock rises over windows on hover).
Item {
    id: root

    property var screen: null

    readonly property bool shown: ScreenRecorder.isRecording || ScreenRecorder.countingDown
    property real reveal: root.shown ? 1 : 0
    Behavior on reveal {
        enabled: Config.animDuration > 0
        NumberAnimation {
            duration: Config.animDuration / 2
            easing.type: Easing.OutQuart
        }
    }

    // 0xta's dock on this output (UnifiedShellPanel or the 0xta dock part registers it).
    readonly property var dock: root.screen ? Visibilities.getDockForScreen(root.screen.name) : null
    readonly property string dockPosition: root.dock && root.dock.visible ? root.dock.position : ""
    readonly property bool atTop: (Config.notchPosition ?? "top") === "bottom"
    readonly property bool atLeft: root.dockPosition === "right"
    readonly property bool dockReserves: !!root.dock && root.dock.pinned && root.dock.barPinned && !root.dock.activeWindowFullscreen
    readonly property int dockClearance: root.dockPosition === (root.atTop ? "top" : "bottom") && !root.dockReserves
        ? root.dock.dockSize + root.dock.totalMargin + root.dock.frameOffset : 0
    readonly property int gap: 8
    readonly property bool tips: !root.atTop
    readonly property int tipRoom: 44

    // Upstream ToolsMenu's record action, live; pause is Ryoku's.
    QtObject {
        id: recordAction
        readonly property string name: "stop"
        readonly property string icon: Icons.stop
        readonly property string text: ScreenRecorder.countingDown ? String(ScreenRecorder.countdown) : (ScreenRecorder.duration || "0:00")
        readonly property string tooltip: root.tips ? I18n.t("tools.screenrecord_stop") : ""
        readonly property string variant: "error"
        readonly property string type: "button"
        readonly property bool enabled: !ScreenRecorder.stopping
    }
    QtObject {
        id: pauseAction
        readonly property string name: "pause"
        readonly property string icon: ScreenRecorder.paused ? Icons.play : Icons.pause
        readonly property string tooltip: !root.tips ? "" : ScreenRecorder.paused ? RyokuUi.I18n.tr("Resume recording") : RyokuUi.I18n.tr("Pause recording")
        readonly property string variant: "primary"
        readonly property string type: "button"
        readonly property bool enabled: ScreenRecorder.live && !ScreenRecorder.stopping
    }

    PanelWindow {
        id: win

        screen: root.screen
        visible: root.reveal > 0
        color: "transparent"

        anchors {
            top: root.atTop
            bottom: !root.atTop
            left: root.atLeft
            right: !root.atLeft
        }
        margins {
            top: root.gap + root.dockClearance
            bottom: root.gap + root.dockClearance
            left: root.gap
            right: root.gap
        }

        // Fixed width, so the running time never resizes the surface. ActionGrid's
        // tooltips open above their button; a tooltip pushed over the pill would
        // take its clicks, so the surface keeps room for them above the pill, and
        // a pill at the top edge (no room above) shows none.
        implicitWidth: 240
        implicitHeight: controlsBar.height + (root.tips ? root.tipRoom : 0)

        exclusiveZone: 0
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        // ActionGrid's buttons take focus on press; on a surface that can never
        // take keyboard focus the first press was dropped (lab: Stop needed two clicks).
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        WlrLayershell.namespace: "ryoku:oxta-recording"

        mask: Region {
            item: controlsBar
        }

        // The record tool's controls bar (ScreenrecordTool.qml), sized to the pill.
        Rectangle {
            id: controlsBar

            x: root.atLeft ? 0 : parent.width - width
            y: root.tips ? root.tipRoom : 0
            width: grid.width + 12
            height: grid.height + 12
            radius: Styling.radius(20)
            color: Colors.background
            border.color: Colors.surface
            border.width: 1

            opacity: root.reveal
            transform: Translate {
                y: (1 - root.reveal) * (root.atTop ? -12 : 12)
            }

            ActionGrid {
                id: grid
                anchors.centerIn: parent
                actions: []
                buttonSize: 40
                iconSize: 20
                spacing: 4

                onActionTriggered: action => {
                    if (action.name === "stop")
                        ScreenRecorder.stopRecording();
                    else if (action.name === "pause")
                        ScreenRecorder.togglePause();
                }
            }

            // ActionGrid reads its delegates on completion and when its index or
            // count moves, and the count moves before the delegates exist: hand it
            // the actions once it is complete, then point it at the stop button.
            Component.onCompleted: Qt.callLater(() => {
                grid.actions = [recordAction, pauseAction];
                grid.currentIndex = 1;
                grid.currentIndex = 0;
            })
        }
    }
}
