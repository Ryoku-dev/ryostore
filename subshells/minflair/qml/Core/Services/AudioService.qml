import QtQuick
import Quickshell
import shell.services as Ryoku
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's AudioService. Outputs, inputs and streams are
// Ryoku.Audio's. Upstream tracked the default
// PipeWire source itself and replayed a saved mic volume/mute at startup. In
// Ryoku the default source comes from Ryoku.Audio (which tracks it), the
// levels fall back to the daemon `audio` topic (Ryoku.OsdFeed) until the node
// reports, and WirePlumber persists the mic state, so there is no restore.
Item {
    id: audioService

    readonly property var source: Ryoku.Audio.source
    readonly property var sink: Ryoku.Audio.sink
    readonly property bool hasOutput: !!(sink && sink.audio)
    readonly property int outputVolume: hasOutput ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool outputMuted: !hasOutput || sink.audio.muted
    // Ryoku.Audio's settled lists: no filters or monitors, no churn on removal.
    readonly property var outputs: Ryoku.Audio.outputs
    readonly property var inputs: Ryoku.Audio.inputs
    readonly property var streams: Ryoku.Audio.streams

    function selectDevice(input, device) {
        if (input)
            Ryoku.Audio.setInput(device);
        else
            Ryoku.Audio.setOutput(device);
    }

    function setOutputVolume(value) {
        if (hasOutput)
            Ryoku.Audio.setNodeVolume(sink, Math.max(0, Math.min(100, value)) / 100);
    }

    function setOutputMuted(muted) {
        if (hasOutput)
            sink.audio.muted = muted;
    }

    readonly property bool hasPhysicalMic: source !== null && source !== undefined && source.audio !== null && (source.name ? !source.name.endsWith(".monitor") : true)
    readonly property int micVolume: (source && source.audio) ? Math.round(source.audio.volume * 100) : Math.round(Ryoku.OsdFeed.micVolume * 100)
    readonly property bool micMuted: (source && source.audio) ? source.audio.muted : (Ryoku.OsdFeed.sourceName !== "" ? Ryoku.OsdFeed.micMuted : true)

    function setMicVolume(val) {
        if (!hasPhysicalMic || !source || !source.audio)
            return ;

        let normalized = Math.max(0, Math.min(100, val)) / 100;
        // Tell Ryoku's OSD feed this change is a user action, as Ryoku's own
        // input menu does.
        Ryoku.OsdFeed.expectMicVolume(normalized);
        source.audio.volume = normalized;
    }

    function setMicMuted(state) {
        if (!hasPhysicalMic || !source || !source.audio)
            return ;

        source.audio.muted = state;
    }

}
