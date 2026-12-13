pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../compat/wm"

// Ryoku adapter: what the on-screen display shows. The levels come from Ryoku.OsdFeed
// (the daemon reads the default speaker / microphone from PipeWire and watches the
// backlight, so nothing here asks PipeWire, brightnessctl or ddcutil), and the popup
// comes up when they move, the way Ryoku's own OSD does. Changes go through Ryoku's
// public commands: `ryoku-shell audio up|down|mute`, `ryoku-shell brightness up|down`
// (laptop backlight and DDC/CI monitors alike) and Ryoku.Audio for the microphone.
// Ryoku has no screen gamma, so `gamma` stays 100 and the gamma keys do nothing.
Singleton {
    id: root

    // ===== what's showing =====
    property bool open: false
    property string kind: "volume"   // "volume" | "mic" | "brightness" | "gamma"
    property int hideDelay: 1600

    // Which monitor OSDPopup.qml should show on, decided fresh every time show() is
    // called.
    property string targetMonitorName: ""

    function show(newKind) {
        kind = newKind
        targetMonitorName = root.focusedMonitorName()
        open = true
        hideTimer.restart()
    }

    function hide() {
        hideTimer.stop()
        open = false
    }

    function focusedMonitorName() {
        return Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
    }

    Timer {
        id: hideTimer
        interval: root.hideDelay
        onTriggered: root.open = false
    }

    // ===== the levels =====
    readonly property real speakerVolume: Ryoku.OsdFeed.volume * 100
    readonly property bool speakerMuted: Ryoku.OsdFeed.muted
    readonly property real micVolume: Ryoku.OsdFeed.micVolume * 100
    readonly property bool micMuted: Ryoku.OsdFeed.micMuted
    readonly property real brightness: Math.round(Ryoku.OsdFeed.brightness * 100)
    readonly property real gamma: 100

    // The first frames after start-up are the levels arriving, not someone changing them.
    property bool settledOnce: false
    Timer {
        interval: 700
        running: !root.settledOnce
        onTriggered: root.settledOnce = true
    }

    Connections {
        target: Ryoku.OsdFeed
        function onVolumeChanged() {
            if (root.settledOnce)
                root.show("volume")
        }
        function onMutedChanged() {
            if (root.settledOnce)
                root.show("volume")
        }
        function onMicMutedChanged() {
            if (root.settledOnce)
                root.show("mic")
        }
        function onBrightnessSeqChanged() {
            if (root.settledOnce)
                root.show("brightness")
        }
        function onPreviewSeqChanged() { root.show("volume") }
        function onVolumeRequested() { root.show("volume") }
        function onMicRequested() { root.show("mic") }
        function onBrightnessRequested() { root.show("brightness") }
        function onHideRequested() { root.hide() }
    }

    // ===== changing them =====
    function volumeUp() {
        Quickshell.execDetached(["ryoku-shell", "audio", "up"])
    }

    function volumeDown() {
        Quickshell.execDetached(["ryoku-shell", "audio", "down"])
    }

    function toggleMute() {
        Quickshell.execDetached(["ryoku-shell", "audio", "mute"])
    }

    function toggleMicMute() {
        const a = Ryoku.Audio.source ? Ryoku.Audio.source.audio : null
        if (a)
            a.muted = !a.muted
    }

    function brightnessUp() {
        Quickshell.execDetached(["ryoku-shell", "brightness", "up"])
    }

    function brightnessDown() {
        Quickshell.execDetached(["ryoku-shell", "brightness", "down"])
    }

    function setBrightness(percent) {
        const delta = Math.round(Math.max(0, Math.min(100, percent)) - root.brightness)
        if (delta === 0)
            return
        Quickshell.execDetached(["ryoku-cmd-brightness", (delta > 0 ? "+" : "-") + Math.abs(delta)])
    }

    function gammaUp() {
    }

    function gammaDown() {
    }

    function setGamma(percent) {
    }

    IpcHandler {
        target: "tansu-osd"

        function volumeUp(): void { root.volumeUp() }
        function volumeDown(): void { root.volumeDown() }
        function toggleMute(): void { root.toggleMute() }
        function toggleMicMute(): void { root.toggleMicMute() }
        function brightnessUp(): void { root.brightnessUp() }
        function brightnessDown(): void { root.brightnessDown() }
        function hide(): void { root.hide() }
    }
}
