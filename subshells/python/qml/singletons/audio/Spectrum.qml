pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host
import "../../"

// Serpantinum's spectrum service, answered by Ryoku's shared AudioBars feed
// instead of the serpantinum-audio binary: while anything subscribes, this
// singleton holds one AudioBars demand, and drops it when the last consumer
// leaves or the item unloads, so a hidden visualizer analyses nothing.
RefCountedService {
    id: root

    readonly property int barCount: Host.AudioBars.bars
    readonly property var emptyLevels: {
        let arr = [];
        for (let i = 0; i < barCount; i++) arr.push(0.0);
        return Object.freeze(arr);
    }
    readonly property var barLevels: root.active ? Host.AudioBars.levels : root.emptyLevels
    readonly property int activeConsumers: root.subscribers
    readonly property bool isPlaying: MprisController.isPlaying || Audio.hasActiveStream
    // Ryoku's feed decays and idles on its own; there is no process to keep
    // alive past the last frame.
    readonly property bool isDecaying: false
    readonly property bool processEnabled: root.active

    function registerConsumer() {
        subscribe();
    }

    function unregisterConsumer() {
        unsubscribe();
    }

    function resetBars() {}

    onActiveChanged: Host.AudioBars.setActive(root, root.active)
    Component.onDestruction: Host.AudioBars.setActive(root, false)
}
