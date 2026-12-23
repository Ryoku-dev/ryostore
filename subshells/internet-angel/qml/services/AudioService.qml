/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: audio

    property real volume: 0.5
    property bool muted: false
    property real brightness: 0.8
    property bool hasBrightness: false

    signal osdTriggered(string kind, real value, bool isMuted, string label)

    function refresh() {
        if (!_volProc.running) _volProc.running = true;
        if (!_briProc.running) _briProc.running = true;
    }

    function setVolume(v) {
        var clamped = Math.max(0, Math.min(1.5, v));
        volume = clamped;
        muted = false;
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "0"]);
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", clamped.toFixed(2)]);
        osdTriggered("volume", Math.min(1, clamped), false, Math.round(clamped * 100) + "%");
    }

    function toggleMute() {
        muted = !muted;
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        osdTriggered("volume", Math.min(1, volume), muted, muted ? "MUTED" : (Math.round(volume * 100) + "%"));
    }

    function stepVolume(delta) {
        setVolume(Math.max(0, Math.min(1.0, volume + delta)));
    }

    function setBrightness(v) {
        var clamped = Math.max(0.05, Math.min(1, v));
        brightness = clamped;
        Quickshell.execDetached(["brightnessctl", "set", Math.round(clamped * 100) + "%"]);
        osdTriggered("brightness", clamped, false, Math.round(clamped * 100) + "%");
    }

    Component.onCompleted: refresh()

    readonly property Timer _poll: Timer {
        interval: 2500
        repeat: true
        running: Runtime.controlCenterOpen
        triggeredOnStart: true
        onTriggered: audio.refresh()
    }

    readonly property Process _volProc: Process {
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                var txt = (this.text || "").trim();
                var m = txt.match(/Volume:\s*([0-9.]+)/);
                if (m) audio.volume = Number(m[1]) || 0;
                audio.muted = txt.indexOf("[MUTED]") !== -1;
            }
        }
    }

    readonly property Process _briProc: Process {
        command: ["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -c backlight -m 2>/dev/null | head -n1 | cut -d, -f4 | tr -d '%'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var txt = (this.text || "").trim();
                if (/^[0-9]+$/.test(txt)) {
                    audio.hasBrightness = true;
                    audio.brightness = Math.max(0, Math.min(1, Number(txt) / 100));
                } else {
                    audio.hasBrightness = false;
                }
            }
        }
    }
}
