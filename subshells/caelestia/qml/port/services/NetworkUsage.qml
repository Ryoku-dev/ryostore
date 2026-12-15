pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku
import "../core"

Singleton {
    id: root

    readonly property int historyLength: 30
    readonly property real downloadSpeed: Ryoku.StatsFeed.downBps
    readonly property real uploadSpeed: Ryoku.StatsFeed.upBps
    property real downloadTotal: 0
    property real uploadTotal: 0
    readonly property CircularBuffer downloadBuffer: CircularBuffer {
        capacity: root.historyLength + 1
    }
    readonly property CircularBuffer uploadBuffer: CircularBuffer {
        capacity: root.historyLength + 1
    }

    function ref(owner: QtObject): void {
        Ryoku.StatsFeed.setActive(owner, true);
    }

    function unref(owner: QtObject): void {
        Ryoku.StatsFeed.setActive(owner, false);
    }

    Connections {
        function onSamplesChanged(): void {
            const seconds = Ryoku.Sysinfo.monitor.samplePeriodMs / 1000;
            root.downloadTotal += root.downloadSpeed * seconds;
            root.uploadTotal += root.uploadSpeed * seconds;
            root.uploadBuffer.push(root.uploadSpeed);
            root.downloadBuffer.push(root.downloadSpeed);
        }

        target: Ryoku.Sysinfo.monitor
    }
}
