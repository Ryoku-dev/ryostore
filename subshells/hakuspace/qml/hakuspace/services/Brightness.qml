pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/Brightness.qml. Upstream reads
// /sys/class/backlight through bash every two seconds and runs brightnessctl.
// Here the level is Ryoku daemon's backlight topic (Devices.backlightPct) and a
// change goes through Devices.setBacklight, the path Ryoku's own keys use.
// `change()` still accepts upstream's `brightnessctl ... set <n>%[+|-]` lines.
QtObject {
    id: root
    property int subscribers: 0
    readonly property int level: Ryoku.Devices.backlightAvailable ? Ryoku.Devices.backlightPct : -1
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

    function setLevel(percent) {
        if (!Ryoku.Devices.backlightAvailable) return false
        Ryoku.Devices.setBacklight(percent)
        return true
    }

    function change(command) {
        var words = String(command).trim().split(/\s+/)
        var step = /^(\d+(?:\.\d+)?)%([+-]?)$/.exec(words[words.length - 1])
        var done = false
        if (step && words.indexOf("set") >= 0) {
            var amount = Number(step[1])
            var current = Math.max(0, level)
            done = setLevel(step[2] === "+" ? current + amount : step[2] === "-" ? current - amount : amount)
        }
        userInteracted()
        if (done) Qt.callLater(function() {
            SoundEffects.play("osd.brightness")
            root.userChanged()
        })
    }
}
