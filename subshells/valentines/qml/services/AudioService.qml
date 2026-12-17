/* SPDX-License-Identifier: GPL-3.0-only */
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: audio

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    readonly property PwObjectTracker _tracker: PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    readonly property real volume: (sink && sink.audio) ? Math.max(0, Math.min(1.5, sink.audio.volume)) : 0
    readonly property bool muted: (sink && sink.audio) ? !!sink.audio.muted : false
    readonly property string sinkName: sink ? String(sink.description || sink.name || "Output") : "No output"
    readonly property bool micMuted: (source && source.audio) ? !!source.audio.muted : false
    readonly property real micVolume: (source && source.audio) ? Math.max(0, Math.min(1, source.audio.volume)) : 0

    readonly property string volumeIcon: {
        if (muted || volume <= 0.001) return "volume_off";
        if (volume < 0.35) return "volume_down";
        return "volume_up";
    }

    function setVolume(frac, showOsd) {
        if (!sink || !sink.audio) return;
        var v = Math.max(0, Math.min(1.0, frac));
        sink.audio.volume = v;
        if (sink.audio.muted && v > 0) sink.audio.muted = false;
        if (showOsd !== false) {
            Runtime.showOsd("volume", v, false, Math.round(v * 100) + "%");
        }
    }

    function stepVolume(delta) {
        setVolume(volume + delta, true);
    }

    function toggleMute() {
        if (!sink || !sink.audio) return;
        sink.audio.muted = !sink.audio.muted;
        Runtime.showOsd("volume", volume, sink.audio.muted, sink.audio.muted ? "Muted" : Math.round(volume * 100) + "%");
    }

    function toggleMicMute() {
        if (!source || !source.audio) return;
        source.audio.muted = !source.audio.muted;
        Runtime.showOsd("mic", micVolume, source.audio.muted, source.audio.muted ? "Mic muted" : "Mic live");
    }
}
