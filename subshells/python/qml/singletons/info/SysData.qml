pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host
import "../../"

// Serpantinum's system readings, answered by Ryoku's Sysinfo/StatsFeed and
// Battery services instead of serpantinum-core. Readings poll only while a
// subscriber, a prewarm or a history graph holds StatsFeed demand; history
// tracks sample the live readings on their own interval and keep the last
// historySize points, like upstream's `watch history`.
Singleton {
    id: root
    readonly property int cpu: Math.round(Host.Sysinfo.cpu * 100)
    readonly property int ramPercent: Math.round(Host.Sysinfo.mem * 100)
    readonly property real ramGb: Host.Sysinfo.memUsedGiB
    readonly property int temp: Math.round(Host.Sysinfo.tempC)
    readonly property real netRx: Host.StatsFeed.downBps
    readonly property real netTx: Host.StatsFeed.upBps
    readonly property real diskGb: Host.StatsFeed.diskUsedGiB
    readonly property real diskTotalGb: Host.StatsFeed.diskTotalGiB
    readonly property int diskPercent: diskTotalGb > 0 ? Math.round(diskGb / diskTotalGb * 100) : 0

    readonly property bool isDesktop: Host.Battery.ready ? !Host.Battery.present : SystemInfo.isDesktop
    readonly property int batteryCapacity: Host.Battery.present ? Host.Battery.pct : 0
    readonly property bool isCharging: Host.Battery.present && (Host.Battery.charging || Host.Battery.state === Host.Battery.stateFullyCharged)
    readonly property string batteryStatus: {
        if (!Host.Battery.present) return "Unknown";
        if (Host.Battery.state === Host.Battery.stateFullyCharged) return "Fully Charged";
        if (Host.Battery.charging) return "Charging";
        if (Host.Battery.discharging) return "Discharging";
        return "Unknown";
    }
    readonly property string batteryIcon: isCharging ? "󰂄" : (batteryCapacity > 20 ? "󰁹" : "󰂃")
    readonly property bool onBattery: Host.Battery.present && Host.Battery.discharging

    property int subscribers: 0
    property bool prewarming: false

    readonly property int historySize: 64
    property var historyUsers: ({})
    property int historyUserCount: 0

    function subscribe() { subscribers++; }
    function unsubscribe() { subscribers = Math.max(0, subscribers - 1); }
    function prewarm() { prewarming = true; warmup.restart(); }
    function updateDemand() { Host.StatsFeed.setActive(root, subscribers > 0 || prewarming || historyUserCount > 0); }
    onSubscribersChanged: updateDemand()
    onPrewarmingChanged: updateDemand()
    onHistoryUserCountChanged: updateDemand()
    Component.onDestruction: Host.StatsFeed.setActive(root, false)

    Timer {
        id: warmup
        interval: Host.StatsFeed.pollMs + 200
        onTriggered: root.prewarming = false
    }

    function formatGb(gb) {
        const units = "GTPEZY";
        let i = 0;
        while (gb >= 1023.95 && i < units.length - 1) {
            gb /= 1024;
            i++;
        }
        return gb.toFixed(1) + units[i];
    }

    function pushHistory(list, value) {
        let next = list.length >= root.historySize ? list.slice(1) : list.slice();
        next.push(isNaN(value) ? 0 : Number(value));
        return next;
    }

    function historyFor(interval) {
        for (let i = 0; i < historyTracks.count; i++) {
            let track = historyTracks.objectAt(i);
            if (track && track.interval === interval) return track;
        }
        return null;
    }

    function acquireHistory(interval) {
        let users = root.historyUsers[interval] || 0;
        if (users === 0) {
            let exists = false;
            for (let i = 0; i < historyModel.count; i++) {
                if (historyModel.get(i).interval === interval) exists = true;
            }
            if (!exists) historyModel.append({ interval: interval });
        }
        root.historyUsers[interval] = users + 1;
        root.historyUserCount++;
    }

    function releaseHistory(interval) {
        if (!root.historyUsers[interval]) return;
        root.historyUsers[interval] = root.historyUsers[interval] - 1;
        root.historyUserCount = Math.max(0, root.historyUserCount - 1);
        if (root.historyUsers[interval] === 0) historyPruneTimer.restart();
    }

    ListModel {
        id: historyModel
    }

    Timer {
        id: historyPruneTimer
        interval: 3000
        onTriggered: {
            for (let i = historyModel.count - 1; i >= 0; i--) {
                let interval = historyModel.get(i).interval;
                if (!root.historyUsers[interval]) {
                    delete root.historyUsers[interval];
                    historyModel.remove(i);
                }
            }
        }
    }

    Instantiator {
        id: historyTracks
        model: historyModel

        delegate: QtObject {
            id: track
            required property int interval
            property var cpu: []
            property var ramPercent: []
            property var ramGb: []
            property var temp: []

            function sample() {
                track.cpu = root.pushHistory(track.cpu, root.cpu);
                track.ramPercent = root.pushHistory(track.ramPercent, root.ramPercent);
                track.ramGb = root.pushHistory(track.ramGb, root.ramGb);
                track.temp = root.pushHistory(track.temp, root.temp);
            }

            // Seconds, like upstream's --interval; a track lives only while it
            // has users (pruned 3 s after the last leaves, timer and all).
            property Timer ticker: Timer {
                interval: Math.max(1, track.interval) * 1000
                repeat: true
                triggeredOnStart: true
                running: root.historyUserCount > 0
                onTriggered: track.sample()
            }
        }
    }
}
