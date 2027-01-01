/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../theme"
import "../../primitives"
import "../../services"

// top-center recording indicator wired to Ryoku.Recorder.
PanelWindow {
    id: win

    property var targetScreen: null
    property var recorder: null

    readonly property bool live: recorder ? !!recorder.anyActive : false
    readonly property bool counting: recorder ? (!!recorder.countingDown && !recorder.anyActive) : false
    readonly property bool paused: recorder ? !!recorder.paused : false
    readonly property bool stopping: recorder ? !!recorder.stopping : false
    readonly property bool shown: live || counting
    readonly property string elapsedText: recorder ? String(recorder.elapsedText || "00:00") : "00:00"
    readonly property int countdownSec: recorder ? Number(recorder.countdownSec || 0) : 0
    readonly property string audioTag: {
        if (!recorder) return "MUTE";
        const m = String(recorder.activeAudioMode || "none");
        if (m === "both") return "SYS+MIC";
        if (m === "system") return "SYS";
        if (m === "microphone") return "MIC";
        return "SILENT";
    }

    property bool blinkOn: true

    screen: targetScreen
    visible: shown
    color: "transparent"

    anchors { top: true }
    margins.top: 12
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "pyromaniac-recording"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    implicitWidth: chipRow.implicitWidth + 36
    implicitHeight: 44

    Timer {
        interval: 620
        repeat: true
        running: win.visible && win.live && !win.paused && !Settings.motionReduced
        onTriggered: win.blinkOn = !win.blinkOn
    }

    // Hard 4 px ink shadow
    Chamfer {
        x: 4; y: 4
        width: parent.width - 4; height: parent.height - 4
        cut: 6; fill: Pyro.ink; strokeW: 0
    }

    // Solid dark flat-shaded CharMesh body
    Item {
        width: parent.width - 4; height: parent.height - 4
        clip: true
        CharMesh {
            anchors.fill: parent
            cellSize: 28
            seed: 42.1
            lightAt: Qt.point(24, height * 0.5)
            lightReach: 180
            heat: win.paused ? 0.14 : (win.counting ? 0.72 : 0.58)
        }
    }

    Chamfer {
        width: parent.width - 4; height: parent.height - 4
        cut: 6; fill: "transparent"
        strokeColor: win.paused ? Pyro.smoke : (win.counting ? Pyro.core : Pyro.ember)
        strokeW: Pyro.stroke
    }

    Row {
        id: chipRow
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter; verticalCenterOffset: -2 }
        spacing: 10

        // REC ember tally dot (pulses sharply while recording, smoke when paused)
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 12; height: 12
            border.width: 2; border.color: Pyro.ink
            color: win.paused ? Pyro.smoke
                : (win.counting ? Pyro.core
                : (win.blinkOn ? Pyro.ember : Pyro.blood))
        }

        // Elapsed timer or countdown
        Label {
            anchors.verticalCenter: parent.verticalCenter
            voice: "mono"; size: 13
            color: win.paused ? Pyro.ash : (win.counting ? Pyro.core : Pyro.bone)
            text: win.counting ? ("REC IN " + win.countdownSec)
                : (win.stopping ? "SAVING..." : win.elapsedText)
        }

        // Audio source tag
        Rectangle {
            visible: !win.counting
            anchors.verticalCenter: parent.verticalCenter
            width: audLbl.implicitWidth + 8
            height: 18
            color: Pyro.ink
            border.width: 1; border.color: Pyro.char3
            Label {
                id: audLbl
                anchors.centerIn: parent
                voice: "mono"; size: 8
                color: Pyro.flame
                text: win.audioTag
            }
        }

        // Pause / Resume button
        Item {
            visible: win.live && !win.stopping
            width: 24; height: 24
            anchors.verticalCenter: parent.verticalCenter
            BoneSlab {
                anchors.fill: parent; small: true
                hovered: psHov.hovered; pressed: psTap.pressed
                fill: win.paused ? Pyro.core : (psHov.hovered ? Pyro.char3 : Pyro.char1)
                Label {
                    anchors.centerIn: parent
                    voice: "mono"; size: 9
                    color: win.paused ? Pyro.ink : Pyro.bone
                    text: win.paused ? "\u25B6" : "||"
                }
            }
            HoverHandler { id: psHov; cursorShape: Qt.PointingHandCursor }
            TapHandler { id: psTap; onTapped: if (win.recorder && typeof win.recorder.togglePause === "function") win.recorder.togglePause() }
        }

        // Stop / Cancel button
        Item {
            visible: !win.stopping
            width: 24; height: 24
            anchors.verticalCenter: parent.verticalCenter
            BoneSlab {
                anchors.fill: parent; small: true
                hovered: stHov.hovered; pressed: stTap.pressed
                fill: stHov.hovered ? Pyro.ember : Pyro.blood
                Rectangle {
                    anchors.centerIn: parent
                    width: 8; height: 8
                    color: Pyro.hot
                }
            }
            HoverHandler { id: stHov; cursorShape: Qt.PointingHandCursor }
            TapHandler {
                id: stTap
                onTapped: {
                    if (!win.recorder) return;
                    if (win.counting && typeof win.recorder.cancelCountdown === "function")
                        win.recorder.cancelCountdown();
                    else if (typeof win.recorder.stop === "function")
                        win.recorder.stop();
                }
            }
        }
    }
}
