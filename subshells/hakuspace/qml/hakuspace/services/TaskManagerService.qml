pragma Singleton
import QtQuick
import shell.services as Ryoku
import Ryoku.Ui.Singletons

// Shared machine readings use Ryoku's samplers. The process table is fetched
// from the daemon only while a Task Manager view is open; process actions are
// checked against the PID's start time and user by the daemon.
QtObject {
    id: root
    property int subscribers: 0
    property string handoffScreenName: ""
    readonly property bool active: subscribers > 0 && AppState.shellBackend === "hikai"
    readonly property bool collectorRunning: active
    readonly property int collectorPid: 0
    readonly property bool monitorRestartPending: false
    readonly property bool monitorStopPending: false
    readonly property bool monitorFailed: false
    property var processes: []
    property real processTimestamp: -1
    property var previousTicks: ({})
    property real previousTotalTicks: 0
    property bool processRequestPending: false
    property int processGeneration: 0
    property var history: []
    readonly property int historyWindowMs: 60000
    property int intervalMs: 2000

    onActiveChanged: {
        Ryoku.Sysinfo.setActive("hakuspace-task-manager", active)
        Ryoku.StatsFeed.setActive("hakuspace-task-manager", active)
        processGeneration++
        processRequestPending = false
        if (active) pollProcesses()
        if (!active) {
            finishHandoff()
            history = []
            processes = []
            previousTicks = ({})
            previousTotalTicks = 0
            processTimestamp = -1
            actionError = ""; actionStatus = ""
        }
    }
    Component.onDestruction: {
        Ryoku.Sysinfo.setActive("hakuspace-task-manager", false)
        Ryoku.StatsFeed.setActive("hakuspace-task-manager", false)
    }

    readonly property var monitor: Ryoku.Sysinfo.monitor
    readonly property int sampleSeq: monitor.sampleCount
    readonly property real gib: 1073741824
    readonly property var snapshot: {
        if (!active || sampleSeq <= 0) return ({})
        var m = root.monitor
        var cores = (m.coreLoads || []).map(value => Number(value))
        var memoryTotal = m.memoryTotalGiB * gib
        var memoryUsed = m.memoryUsedGiB * gib
        var gpuAvailable = Ryoku.StatsFeed.gpuAvailable
        return {
            schema: 1, seq: sampleSeq, monotonicMs: Date.now(), processMonotonicMs: -1,
            cpu: {available: m.cpuAvailable, warmingUp: !m.cpuAvailable, usage: m.cpuAvailable ? m.cpuPercent : null,
                cores: cores, logicalCount: m.coreCount || cores.length,
                load: m.loadAverage > 0 ? [m.loadAverage] : [],
                frequencyHighestMHz: m.cpuFrequencyGhz > 0 ? Math.round(m.cpuFrequencyGhz * 1000) : null,
                temperatureC: m.cpuTempAvailable ? m.cpuTemp : null, name: m.cpuName},
            memory: {available: m.memoryAvailable && memoryTotal > 0, total: memoryTotal, used: memoryUsed,
                availableBytes: Math.max(0, memoryTotal - memoryUsed), percent: m.memoryAvailable ? m.memoryPercent : null,
                swapUsed: m.swapUsedGiB * gib, swapTotal: m.swapTotalGiB * gib},
            gpus: gpuAvailable || m.gpuMemoryAvailable ? [{id: "0", name: m.gpuName || "GPU", backend: "ryoku",
                status: gpuAvailable ? "available" : "unavailable", available: gpuAvailable,
                usage: gpuAvailable ? Ryoku.StatsFeed.gpuPct : null,
                temperatureC: Ryoku.StatsFeed.gpuTempC > 0 ? Ryoku.StatsFeed.gpuTempC : null,
                powerW: Ryoku.StatsFeed.gpuPowerW > 0 ? Ryoku.StatsFeed.gpuPowerW : null,
                memoryUsed: m.gpuMemoryAvailable ? m.gpuMemoryUsedGiB * gib : null,
                memoryTotal: m.gpuMemoryAvailable ? m.gpuMemoryTotalGiB * gib : null}] : [],
            disks: {readBps: m.diskAvailable ? m.diskReadBytesPerSec : null, writeBps: m.diskAvailable ? m.diskWriteBytesPerSec : null,
                devices: [], mounts: m.storageTotalGiB > 0 ? [{target: "/", source: "root", fstype: "",
                    used: m.storageUsedGiB * gib, available: (m.storageTotalGiB - m.storageUsedGiB) * gib,
                    total: m.storageTotalGiB * gib, percent: m.storageUsedGiB / m.storageTotalGiB * 100}] : []},
            network: {all: {name: "All", rxBps: m.networkRxBytesPerSec, txBps: m.networkTxBytesPerSec},
                interfaces: [], defaultInterface: m.networkInterface || "All"}
        }
    }
    readonly property var cpu: snapshot.cpu || ({})
    readonly property var memory: snapshot.memory || ({})
    readonly property var gpus: snapshot.gpus || []
    readonly property var disks: snapshot.disks || ({})
    readonly property var network: snapshot.network || ({})
    readonly property bool ready: active && !!snapshot.seq
    readonly property bool warmingUp: !ready || !!cpu.warmingUp
    property string error: ""
    property string actionError: ""
    property string actionStatus: ""
    property bool actionBusy: false

    onSampleSeqChanged: {
        if (!ready) return
        var t = snapshot.monotonicMs
        history = history.concat([{t: t, cpu: cpu.usage, gpu: gpus.length ? gpus[0].usage : null, memory: memory.percent,
            rx: network.all.rxBps, tx: network.all.txBps, read: disks.readBps, write: disks.writeBps}])
            .filter(sample => sample.t >= t - historyWindowMs).slice(-800)
    }

    function acquire() { subscribers++ }
    function release() { subscribers = Math.max(0, subscribers - 1) }
    function beginHandoff(screenName) {
        if (!screenName) return
        if (handoffScreenName) { handoffScreenName = screenName; return }
        handoffScreenName = screenName
        acquire()
    }
    function finishHandoff(screenName) {
        if (!handoffScreenName || (screenName && handoffScreenName !== screenName)) return
        handoffScreenName = ""
        release()
    }
    // Ryoku's samplers keep their own cadence (1.5 s); the requested interval is kept for the views.
    function setIntervalMs(ms) {
        if (!Number.isFinite(ms)) return
        intervalMs = Math.max(100, Math.min(2000, Math.round(ms / 100) * 100))
    }
    function pollProcesses() {
        if (!active || processRequestPending) return
        processRequestPending = true
        var generation = processGeneration
        Bus.call("processes.snapshot", {}, function(ok, result, message) {
            if (generation !== root.processGeneration || !root.active) return
            root.processRequestPending = false
            if (!ok || !result || !result.processes) {
                root.error = message || "Process data unavailable"
                return
            }
            root.error = ""
            var total = Number(result.totalTicks || 0)
            var delta = total - root.previousTotalTicks
            var previous = root.previousTicks
            var next = ({})
            var rows = []
            for (var i = 0; i < result.processes.length; i++) {
                var p = result.processes[i]
                var ticks = Number(p.ticks || 0)
                var before = previous[p.key]
                next[p.key] = ticks
                rows.push(Object.assign({}, p, {
                    cpuTotalPercent: before !== undefined && delta > 0
                        ? Math.max(0, (ticks - before) * 100 / delta) : null
                }))
            }
            root.previousTicks = next
            root.previousTotalTicks = total
            root.processes = rows
            root.processTimestamp = Date.now()
        })
    }
    property Timer processPoll: Timer {
        interval: Math.max(1000, root.intervalMs)
        running: root.active
        repeat: true
        onTriggered: root.pollProcesses()
    }
    function sendSignal(process, name) {
        if (!process || actionBusy || !process.startTime) return false
        actionBusy = true
        actionError = ""; actionStatus = ""
        Bus.call("processes.signal", {pid: process.pid, startTime: String(process.startTime), signal: name},
            function(ok, result, message) {
                root.actionBusy = false
                if (ok) { root.actionStatus = "Signal sent"; root.pollProcesses() }
                else root.actionError = message || "Could not signal process"
            })
        return true
    }
    function status() {
        return {active: active, ready: ready, subscribers: subscribers, collectorRunning: collectorRunning,
            collectorPid: 0, seq: snapshot.seq || 0, monotonicMs: snapshot.monotonicMs || 0, intervalMs: intervalMs,
            restartPending: false, failed: false, processCount: processes.length, historyCount: history.length,
            handoffScreenName: handoffScreenName, error: error, actionError: actionError}
    }
}
