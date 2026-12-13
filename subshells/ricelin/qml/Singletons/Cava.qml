pragma Singleton
import QtQuick
import Quickshell
import shell.services as Platform

Singleton {
    id: root
    readonly property int bars: 5
    readonly property bool wanted: Runtime.barUsers > 0 && Flags.musicViz
    readonly property bool available: true
    readonly property var levels: {
        const source = Platform.AudioBars.levels;
        const values = [];
        for (let bar = 0; bar < bars; bar++) {
            const first = Math.floor(bar * source.length / bars);
            const last = Math.floor((bar + 1) * source.length / bars);
            let sum = 0;
            for (let i = first; i < last; i++) sum += source[i];
            values.push(sum / Math.max(1, last - first));
        }
        return values;
    }
    readonly property bool active: wanted && !Platform.AudioBars.silent
    onWantedChanged: Platform.AudioBars.setActive(root, wanted)
    Component.onCompleted: Platform.AudioBars.setActive(root, wanted)
    Component.onDestruction: Platform.AudioBars.setActive(root, false)
}
