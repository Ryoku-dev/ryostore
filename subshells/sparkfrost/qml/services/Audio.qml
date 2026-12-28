pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../common"

// Default output and input through PipeWire.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    // Quickshell reads a node's volume from its "Props". A Props that
    // carries no volume (the equalizer's controls on its sink) leaves it with
    // no channels, read as 0, while the sound plays on at the same volume:
    // the last volume read with its channels stands in until a real one
    // comes again.
    readonly property bool volumeKnown: (root.sink?.audio?.volumes?.length ?? 0) > 0
    property real lastVolume: 1
    readonly property real volume: root.volumeKnown ? root.sink.audio.volume : (root.sink ? root.lastVolume : 0)
    onVolumeChanged: {
        if (root.volumeKnown)
            root.lastVolume = root.volume;
    }
    readonly property bool muted: root.sink?.audio?.muted ?? false
    readonly property real micVolume: root.source?.audio?.volume ?? 0
    readonly property bool micMuted: root.source?.audio?.muted ?? false
    readonly property string sinkName: root.sink?.name ?? ""

    // Never above the highest volume set in Settings → Sound (Hearing.qml).
    readonly property real maxVolume: Settings.o.volCap < 1 ? Math.max(0.1, Settings.o.volCap) : 1.5
    function setVolume(v) {
        const to = Math.max(0, Math.min(root.maxVolume, v));
        if (root.sink?.audio && root.volumeKnown) {
            root.sink.audio.muted = false;
            root.sink.audio.volume = to;
        } else if (root.sink) {
            // No channels to set through Quickshell right now: PulseAudio's
            // percent is the same cubic scale.
            root.lastVolume = to;
            Quickshell.execDetached(["pactl", "set-sink-volume", root.sink.name, Math.round(to * 100) + "%"]);
            Quickshell.execDetached(["pactl", "set-sink-mute", root.sink.name, "0"]);
        }
    }
    function toggleMute() {
        if (root.sink?.audio)
            root.sink.audio.muted = !root.sink.audio.muted;
    }
    function setMicVolume(v) {
        if (root.source?.audio) {
            root.source.audio.muted = false;
            root.source.audio.volume = Math.max(0, Math.min(1.5, v));
        }
    }
    function toggleMic() {
        if (root.source?.audio)
            root.source.audio.muted = !root.source.audio.muted;
    }

    SafeTracker {
        objects: [root.sink, root.source]
    }
}
