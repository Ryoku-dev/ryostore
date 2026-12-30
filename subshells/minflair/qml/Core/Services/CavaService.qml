import QtQuick
import Quickshell
import shell.services as Ryoku
import "."
pragma Singleton

// Ryoku adapter for minflair's CavaService. Upstream ran its own cava process
// (36 bars, 0..100). In Ryoku the shared analyser is Ryoku.AudioBars (40
// levels, 0..1, frozen while Ryoku's power policy pauses the bar pill); this
// claims it only while upstream's own gate holds (the active player is
// playing and the profile is not power-saver, the only time the bars draw)
// and resamples the levels into the upstream shape.
Item {
    id: root

    readonly property int barCount: 36
    // Shown spectrum views (CavaConsumer): nothing is analysed for none.
    property int consumerCount: 0
    readonly property bool isCavaActive: consumerCount > 0 && MprisService.isPlaying && SystemInfoService.powerProfile !== "power-saver"
    readonly property var cavaData: {
        if (!root.isCavaActive)
            return [];

        const src = Ryoku.AudioBars.levels;
        const n = src ? src.length : 0;
        if (n === 0)
            return [];

        let vals = [];
        for (let i = 0; i < root.barCount; i++) {
            const at = Math.min(n - 1, Math.floor(i * n / root.barCount));
            vals.push(Math.round(Math.max(0, Math.min(1, src[at])) * 100));
        }
        return vals;
    }

    onIsCavaActiveChanged: Ryoku.AudioBars.setActive("minflair-cava", root.isCavaActive)
    Component.onCompleted: Ryoku.AudioBars.setActive("minflair-cava", root.isCavaActive)
    Component.onDestruction: Ryoku.AudioBars.setActive("minflair-cava", false)
}
