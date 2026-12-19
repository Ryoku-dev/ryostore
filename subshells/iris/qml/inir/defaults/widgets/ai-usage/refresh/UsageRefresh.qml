pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool collectionReady: false
    property int watchers: 0
    readonly property bool refreshing: collector.running ?? false
    property bool _cancelling: false
    property bool _refreshAfterCancel: false
    signal collected(int exitCode)

    readonly property string collectorPath: decodeURIComponent(
        String(Qt.resolvedUrl("../bin/collect-usage")).replace(/^file:\/\//, ""))
    readonly property var collectorCommand: {
        const custom = String(Quickshell.env("RYOKU_AI_USAGE_COLLECTOR") || "")
        return custom.length > 0 ? [root.collectorPath, custom] : [root.collectorPath]
    }

    function watch(on: bool): void {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1))
        if (root.watchers === 0) {
            pollTimer.stop()
            retryTimer.stop()
            root._refreshAfterCancel = false
            if (collector.running) {
                root._cancelling = true
                collector.signal(15)
            }
        } else if (!pollTimer.running) {
            pollTimer.start()
        }
    }

    function refresh(): void {
        if (root._cancelling) {
            root._refreshAfterCancel = root.watchers > 0
            return
        }
        if (collector.running) return
        retryTimer.stop()
        collector.running = true
        if (root.watchers > 0) pollTimer.restart()
    }

    Process {
        id: collector
        command: root.collectorCommand
        onExited: (exitCode, exitStatus) => {
            if (root._cancelling) {
                root._cancelling = false
                const restart = root._refreshAfterCancel
                root._refreshAfterCancel = false
                if (restart && root.watchers > 0) Qt.callLater(root.refresh)
                return
            }
            root.collectionReady = true
            if (exitCode === 75 && root.watchers > 0) retryTimer.restart()
            root.collected(exitCode)
        }
    }

    // collectors rescan whole agent histories, so nothing polls while no card is on screen
    Timer {
        id: pollTimer
        interval: 15000
        repeat: true
        onTriggered: root.refresh()
    }
    Timer {
        id: retryTimer
        interval: 2000
        onTriggered: root.refresh()
    }
}
