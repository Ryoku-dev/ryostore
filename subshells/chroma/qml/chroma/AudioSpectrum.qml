import QtQuick
import Quickshell
import shell.services as Ryoku

// CHROMA's spectrum feed. Upstream ran its own cava (chroma-cava with
// cava.conf) and parsed its frames; on Ryoku the frames come from the shared
// AudioBars analysis, claimed only while a CHROMA surface draws the spectrum.
// The resampling, sensitivity and smoothing are upstream's.
Scope {
    id: spectrum

    property int barCount: 28
    property bool enabled: true
    property real sensitivity: 1.0
    property real smoothing: 0.28
    property bool available: false
    property var values: [
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, 0, 0, 0
    ]

    function reset() {
        var next = []
        for (var index = 0; index < barCount; index++) {
            next.push(0)
        }
        values = next
        available = false
    }

    function consumeFrame(levels) {
        if (!levels || levels.length === 0) {
            return
        }

        var parsed = []
        for (var index = 0; index < levels.length; index++) {
            parsed.push(Math.max(0, Math.min(1, Number(levels[index]) * spectrum.sensitivity)))
        }

        var previous = values
        var next = []
        for (var bar = 0; bar < barCount; bar++) {
            var sourceIndex = Math.min(
                parsed.length - 1,
                Math.floor(bar * parsed.length / barCount)
            )
            var oldValue = previous.length > bar
                ? previous[bar]
                : 0
            var target = parsed[sourceIndex]
            var retention = Math.max(0.05, Math.min(0.85, spectrum.smoothing))
            next.push(oldValue * retention + target * (1 - retention))
        }
        values = next
        available = true
    }

    onBarCountChanged: reset()

    onEnabledChanged: {
        Ryoku.AudioBars.setActive(spectrum, enabled)
        if (!enabled) {
            reset()
        }
    }

    Component.onCompleted: {
        reset()
        if (enabled) {
            Ryoku.AudioBars.setActive(spectrum, true)
        }
    }

    Component.onDestruction: Ryoku.AudioBars.setActive(spectrum, false)

    Connections {
        target: spectrum.enabled ? Ryoku.AudioBars : null
        function onLevelsChanged() {
            spectrum.consumeFrame(Ryoku.AudioBars.levels)
        }
    }
}
