pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

// Ryoku adapter for upstream services/Cava.qml. Upstream runs its own `cava`
// process for the bar's wave and the dashboard. Here the spectrum is Ryoku's
// shared AudioBars feed: this store claims its demand only while a player is
// playing and the bar wave or the dashboard is shown, and folds its bars into
// upstream's twelve levels. The show, silence and hide timing is upstream's.
QtObject {
    id: root
    readonly property bool available: true
    property string bars: ""
    property var levels: []
    property bool soundPresent: false
    property bool audioVisible: false
    readonly property int barCount: 12
    readonly property int soundThreshold: 10

    // Dashboard demand tracking (single shared feed)
    property int _dashboardSubscribers: 0
    readonly property bool dashboardRequested: _dashboardSubscribers > 0

    function acquireDashboard() {
        _dashboardSubscribers++
        syncProcess()
    }

    function releaseDashboard() {
        if (_dashboardSubscribers > 0) {
            _dashboardSubscribers--
            syncProcess()
        }
    }

    // Feed while a player is active in the media centre mode (when the bar wave is on) or the dashboard asks.
    readonly property bool topbarRequested: ChromeLayout.topBarMode && ShellSettingsStore.showCava && CenterState.baseMode === "media"
    readonly property bool policyEnabled: available && (ShellSettingsStore.showCava || dashboardRequested)
    readonly property bool shouldRun: Media.playing && Media.title !== "" && available && (topbarRequested || dashboardRequested)
    property bool feeding: false
    onFeedingChanged: Ryoku.AudioBars.setActive("hakuspace-cava", feeding)
    Component.onDestruction: Ryoku.AudioBars.setActive("hakuspace-cava", false)

    function resetSoundDetection() {
        showTimer.stop()
        silenceTimer.stop()
        soundPresent = false
    }

    // Evaluates audio peak against threshold with generous silence tolerance for rests.
    function observePeak(peak) {
        if (!shouldRun) return
        if (peak >= soundThreshold) {
            silenceTimer.stop()
            soundPresent = true
            if (!audioVisible && !showTimer.running) {
                showTimer.start()
            }
        } else if (soundPresent && !silenceTimer.running) {
            silenceTimer.start()
        }
    }

    // Synchronizes the feed demand according to playback and subscriber state.
    function syncProcess() {
        if (!shouldRun) {
            showTimer.stop()
            silenceTimer.stop()
            soundPresent = false
            bars = ""
            levels = []
            if (!policyEnabled) {
                hideTimer.stop()
                audioVisible = false
                feeding = false
            } else if (audioVisible || feeding) {
                // Delay teardown by 3s across pause/track switches.
                if (!hideTimer.running) hideTimer.start()
            } else {
                hideTimer.stop()
            }
        } else {
            hideTimer.stop()
            if (audioVisible && !soundPresent && !silenceTimer.running) {
                silenceTimer.start()
            }
            feeding = true
        }
    }

    Component.onCompleted: syncProcess()
    onShouldRunChanged: syncProcess()
    onPolicyEnabledChanged: {
        if (!shouldRun) syncProcess()
    }

    // Sustained sound (700ms) before revealing TopBar visualizer to ensure musical start
    property Timer showTimer: Timer {
        interval: 700
        repeat: false
        onTriggered: {
            if (root.shouldRun && root.soundPresent)
                root.audioVisible = true
        }
    }

    // Retract visualizer if silence persists for 3 seconds continuously
    property Timer silenceTimer: Timer {
        interval: 3000
        repeat: false
        onTriggered: {
            root.soundPresent = false
            root.audioVisible = false
        }
    }

    // Keep the visualizer and feed warm across 3s pause/track transitions
    property Timer hideTimer: Timer {
        interval: 3000
        repeat: false
        onTriggered: {
            if (!root.shouldRun) {
                root.bars = ""
                root.levels = []
                root.resetSoundDetection()
                root.audioVisible = false
                root.feeding = false
            }
        }
    }

    // Fold Ryoku's bars into upstream's twelve levels (0..1) and glyph string.
    property Connections feed: Connections {
        target: root.feeding ? Ryoku.AudioBars : null
        function onLevelsChanged() {
            if (!root.shouldRun) return
            var source = Ryoku.AudioBars.levels
            if (!source || source.length < root.barCount) return
            var glyphLevels = ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]
            var output = ""
            var numericLevels = []
            var peak = 0
            var span = source.length / root.barCount
            for (var i = 0; i < root.barCount; ++i) {
                var norm = 0
                for (var j = Math.floor(i * span); j < Math.floor((i + 1) * span); ++j)
                    norm = Math.max(norm, Math.max(0.0, Math.min(1.0, source[j])))
                peak = Math.max(peak, Math.round(norm * 1000))
                numericLevels.push(norm)
                output += glyphLevels[Math.max(0, Math.min(7, Math.floor(norm * 7)))]
            }
            if (peak === 0 && !root.soundPresent && root.bars === "") return
            root.bars = output
            root.levels = numericLevels
            root.observePeak(peak)
        }
    }
}
