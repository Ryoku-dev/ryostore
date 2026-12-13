pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter: the audio tap for the end4-style visualizers (the bar's media pill and
// the desktop visualizer's end4 styles) is Ryoku.AudioBars, the session's one shared
// audio analysis. This claims it with setActive() only while something here wants bars
// (the pill with a visualizer style while music plays, or a desktop widget that asked with
// `demand(+1)`) and releases it the moment nothing does, or when the service goes away.
// No cava runs here.
//
// Ryoku's bars (0..1) are spread over upstream's 50 bands and scaled to cava's 0..1000, so
// both readers see the numbers they were written for:
//   points  the frame scaled by the sensitivity (what the pill reads); only filled while
//           the pill itself wants the tap
//   raw     the frame unscaled (the widget applies the sensitivity itself); only filled
//           while a widget wants it
Singleton {
    id: root

    property var points: []
    property var raw: []

    readonly property int bandCount: 50

    // How many desktop visualizers want the tap right now (each one counts itself once,
    // see `tapDemand` in VisualizerWidget.qml).
    property int widgetDemand: 0

    function demand(delta) {
        root.widgetDemand = Math.max(0, root.widgetDemand + delta)
    }

    // The pill's own reason to listen: its visualizer is on and something is playing.
    readonly property bool pillWanted: VisualizerService.loaded && VisualizerService.pillStyle !== "none" && Ryoku.Media.playing

    // (Not in Game Mode: the media pill is not on the bar then. Not while the screen is
    // locked either, see LockState.desktopAsleep.)
    readonly property bool wanted: (root.pillWanted || root.widgetDemand > 0)
        && !GameModeService.enabled && !LockState.desktopAsleep

    readonly property string owner: "tansu-pccava"

    onWantedChanged: {
        Ryoku.AudioBars.setActive(root.owner, root.wanted)
        if (!root.wanted) {
            root.points = []
            root.raw = []
        }
    }

    onPillWantedChanged: {
        if (!root.pillWanted)
            root.points = []
    }

    onWidgetDemandChanged: {
        if (root.widgetDemand <= 0)
            root.raw = []
    }

    Component.onCompleted: {
        if (root.wanted)
            Ryoku.AudioBars.setActive(root.owner, true)
    }

    Component.onDestruction: Ryoku.AudioBars.setActive(root.owner, false)

    // Ryoku's levels (any count, 0..1) as upstream's 50 bands (0..1000).
    function spread(levels) {
        const n = levels.length
        const out = new Array(root.bandCount)
        for (let i = 0; i < root.bandCount; i++) {
            if (n === 0) {
                out[i] = 0
                continue
            }
            const pos = n === 1 ? 0 : i * (n - 1) / (root.bandCount - 1)
            const lo = Math.floor(pos)
            const hi = Math.min(n - 1, lo + 1)
            const t = pos - lo
            out[i] = ((levels[lo] || 0) * (1 - t) + (levels[hi] || 0) * t) * 1000
        }
        return out
    }

    Connections {
        target: root.wanted ? Ryoku.AudioBars : null

        function onLevelsChanged() {
            const bands = root.spread(Ryoku.AudioBars.levels)
            if (root.widgetDemand > 0)
                root.raw = bands
            if (!root.pillWanted)
                return
            // Visualizer sensitivity (0.5 .. 2.5) scales the bands; 1000 is the top.
            const s = VisualizerService.sensitivity
            const out = new Array(bands.length)
            for (let i = 0; i < bands.length; i++)
                out[i] = Math.min(1000, bands[i] * s)
            // A frame equal to the last one changes nothing on screen, but assigning it
            // still tells every media pill to repaint.
            const last = root.points
            let same = last.length === out.length
            for (let i = 0; same && i < out.length; i++) {
                if (last[i] !== out[i])
                    same = false
            }
            if (!same)
                root.points = out
        }
    }
}
