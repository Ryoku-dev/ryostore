pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/Audio.qml. Upstream polls `wpctl` every two
// seconds while a control is visible and runs queued `wpctl` command lines. Here
// the level comes from Ryoku's daemon audio topic (OsdFeed) and changes go to
// the default sink Ryoku tracks (Audio.sink). `change()` still accepts upstream's
// `wpctl set-volume|set-mute @DEFAULT_AUDIO_SINK@ ...` lines, so its callers are
// unchanged; it runs nothing.
QtObject {
    id: root
    property int subscribers: 0
    readonly property int volume: Ryoku.OsdFeed.sinkName !== "" || Ryoku.Audio.sink ? Math.round(Ryoku.OsdFeed.volume * 100) : -1
    readonly property bool muted: Ryoku.OsdFeed.muted
    readonly property bool refreshPending: false
    readonly property bool pendingFeedback: false
    readonly property var queuedCommands: []
    readonly property bool actionBusy: false
    readonly property string error: ""
    signal userInteracted()
    signal userChanged()

    function acquire() { ++subscribers }
    function release() { subscribers = Math.max(0, subscribers - 1) }
    // The daemon topic is live; there is nothing to poll.
    function refresh() {}

    // Set the default sink to `percent` (0-100, or above when the limit allows).
    function setVolume(percent, limit) {
        var sink = Ryoku.Audio.sink
        if (!sink || !sink.audio) return false
        var ceiling = limit === undefined ? 1.0 : limit
        sink.audio.volume = Math.max(0, Math.min(ceiling, percent / 100))
        return true
    }
    function toggleMute() {
        var sink = Ryoku.Audio.sink
        if (!sink || !sink.audio) return false
        sink.audio.muted = !sink.audio.muted
        return true
    }

    // Upstream's wpctl lines: `set-mute <sink> toggle` and
    // `set-volume [-l <limit>] <sink> <n>%[+|-]`.
    function change(command) {
        var words = String(command).trim().split(/\s+/)
        var done = false
        if (words[1] === "set-mute" && words[words.length - 1] === "toggle") {
            done = toggleMute()
        } else if (words[1] === "set-volume") {
            var limitAt = words.indexOf("-l")
            var limit = limitAt > 0 ? Number(words[limitAt + 1]) : 1.5
            var step = /^(\d+(?:\.\d+)?)%([+-]?)$/.exec(words[words.length - 1])
            if (step) {
                var amount = Number(step[1])
                var current = Math.max(0, volume)
                done = setVolume(step[2] === "+" ? current + amount : step[2] === "-" ? current - amount : amount, limit)
            }
        }
        userInteracted()
        // Notify after the sink has taken the change.
        if (done) Qt.callLater(function() {
            SoundEffects.play(root.muted ? "osd.mute" : "osd.volume")
            root.userChanged()
        })
    }
}
