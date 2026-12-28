pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import inir
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.modules.ansi.bar

// While the screen is recorded: the time, the way to stop and what is heard. Folded it is one lit word, and with
// `recordingOsd.autoHide` it leaves the picture until the pointer comes for it.
Scope {
    id: root
    property bool folded: false
    property bool shown: true
    readonly property bool hides: Config.options?.screenRecord?.recordingOsd?.autoHide ?? false
    readonly property string mode: RecorderStatus.effectiveAudioMode
    readonly property bool hears: root.mode === "system" || root.mode === "both"
    readonly property bool listens: root.mode === "microphone" || root.mode === "both"
    readonly property string time: {
        const s = RecorderStatus.elapsedSeconds, two = n => String(n).padStart(2, "0")
        return (s >= 3600 ? two(Math.floor(s / 3600)) + ":" : "") + two(Math.floor(s % 3600 / 60)) + ":" + two(s % 60)
    }
    function stop(): void {
        Quickshell.execDetached(Directories.recordCommand.concat(["--stop"]))
        RecorderStatus.scheduleQuickCheck()
    }
    Timer { id: leave; interval: 2000; running: root.hides; onTriggered: root.shown = false }
    onHidesChanged: if (!root.hides) root.shown = true

    Variants {
        model: RecorderStatus.replay ? [] : Quickshell.screens
        PanelWindow {
            id: window
            required property var modelData
            screen: window.modelData
            visible: !GlobalStates.screenLocked
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            mask: Region { item: strip }
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:recordingOsd"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            BackgroundEffect.blurRegion: CompositorService.blurRegions && Tui.nativeBlur && !root.folded && strip.opacity > 0 ? under : null
            Region { id: under; item: strip }
            readonly property string output: window.modelData?.name ?? ""
            readonly property int highest: AnsiBars.kept("top", window.output) + Tui.ch
            readonly property int lowest: window.height - AnsiBars.foot(window.output) - strip.height
            property string side: "center"
            property bool low: false
            function settle(): void {
                const middle = strip.x + strip.width / 2
                window.side = middle < window.width / 3 ? "left" : middle > window.width * 2 / 3 ? "right" : "center"
                window.low = strip.y + strip.height / 2 > window.height / 2
                strip.place()
            }

            Item {
                id: strip
                width: root.folded ? word.width : frame.wish
                height: root.folded ? Tui.ch : Tui.ch * 3
                opacity: root.shown ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Tui.ms(160) } }
                function place(): void {
                    strip.x = window.side === "left" ? Tui.cw * 2 : window.side === "right" ? window.width - strip.width - Tui.cw * 2 : Math.round((window.width - strip.width) / 2)
                    strip.y = window.low ? window.lowest : window.highest
                }
                // The hand has it while it is dragged; the rest of the time it stands where it was left.
                readonly property var ties: [window.width, window.height, strip.width, strip.height, window.highest]
                onTiesChanged: if (!grip.drag.active) strip.place()
                HoverHandler { onHoveredChanged: if (hovered) { leave.stop(); root.shown = true } else if (root.hides) leave.restart() }

                TFrame {
                    id: frame
                    readonly property int wish: Math.ceil(line.implicitWidth / Tui.cw + 4) * Tui.cw
                    visible: !root.folded
                    anchors.fill: parent
                    ground: true
                    title: Translation.tr("Recording")
                    titleTone: Tui.red
                    Row {
                        id: line
                        TText { say: "● "; color: Tui.red; elide: Text.ElideNone }
                        TText { say: root.time + " "; font.bold: true; elide: Text.ElideNone }
                        TButton { focusable: false; danger: true; label: Translation.tr("Stop"); name: Translation.tr("Stop recording"); onClicked: root.stop() }
                        TButton { visible: root.hears; focusable: false; on: !(Audio.sink?.audio?.muted ?? false); label: Translation.tr("Sound"); name: on ? Translation.tr("Mute system audio") : Translation.tr("Unmute system audio"); onClicked: Audio.toggleMute() }
                        TButton { visible: root.listens; focusable: false; on: !Audio.micMuted; label: Translation.tr("Mic"); name: on ? Translation.tr("Mute mic") : Translation.tr("Unmute mic"); onClicked: Audio.toggleMicMute() }
                        TButton { focusable: false; raw: true; label: "–"; name: Translation.tr("Minimize"); onClicked: root.folded = true }
                    }
                }
                THand {
                    id: grip
                    width: parent.width
                    height: Tui.ch
                    cursorShape: Qt.SizeAllCursor
                    drag.target: strip
                    drag.minimumX: 0
                    drag.maximumX: window.width - strip.width
                    drag.minimumY: 0
                    drag.maximumY: window.height - strip.height
                    drag.onActiveChanged: if (!grip.drag.active) window.settle()
                    Accessible.role: Accessible.Button
                    Accessible.name: root.folded ? Translation.tr("Expand controls") : Translation.tr("Recording")
                    Accessible.onPressAction: root.folded = false
                    onClicked: root.folded = false
                }
                Rectangle {
                    visible: root.folded
                    anchors.fill: parent
                    color: Tui.red
                    TText { id: word; say: " ● " + root.time + " "; color: Tui.inkOn(Tui.red); font.bold: true; elide: Text.ElideNone }
                }
            }
        }
    }

    /// Screen recording floating pill OSD. Shows elapsed time and stop button during active recording.
    IpcHandler {
        target: "recordingOsd"
        /// Stop the current recording (if active)
        function toggle(): void { if (RecorderStatus.isRecording) root.stop() }
        /// Reveal the recording OSD pill
        function show(): void { root.folded = false; root.shown = true }
        /// Collapse/hide the recording OSD pill
        function hide(): void { root.folded = true; if (root.hides) root.shown = false }
    }
}
