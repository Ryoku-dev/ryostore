pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.ansi.style

// The machine at work: the processor over time with each of its cores, then every other level.
Pane {
    id: root
    readonly property bool wanted: root.live && root.visible
    onWantedChanged: root.wanted ? ResourceUsage.keepAlive(root) : ResourceUsage.releaseKeepAlive(root)
    Component.onCompleted: if (root.wanted) ResourceUsage.keepAlive(root)
    Component.onDestruction: ResourceUsage.releaseKeepAlive(root)

    readonly property var cores: Array.from(ResourceUsage.cpuCoreUsage ?? [])
    // On the desktop, the widget says which of them it shows.
    function shows(key: string): bool { return !root.widget || Boolean(root.pick(key, true)) }
    readonly property bool charted: root.shows("showCpu")
    readonly property var levels: [
        { name: "mem", value: ResourceUsage.memoryUsedPercentage, note: ResourceUsage.kbToGbString(ResourceUsage.memoryUsed) + (root.cols < 30 ? "" : "/" + ResourceUsage.maxAvailableMemoryString), hide: !root.shows("showMemory") },
        { name: "swap", value: ResourceUsage.swapUsedPercentage, note: ResourceUsage.kbToGbString(ResourceUsage.swapUsed), hide: ResourceUsage.swapTotal <= 1 || root.widget && root.rows < 12 },
        { name: "gpu", value: ResourceUsage.gpuUsage, note: Math.round(ResourceUsage.gpuUsage * 100) + "%" + (ResourceUsage.gpuTemp > 0 ? " " + ResourceUsage.gpuTemp + "°" : ""), hide: !ResourceUsage.gpuUsageAvailable || !root.shows("showGpu") },
        { name: "temp", value: ResourceUsage.cpuTemp / 100, note: ResourceUsage.cpuTemp + "°", hide: ResourceUsage.cpuTemp <= 0 || !root.shows("showTemp") },
        { name: "gpu°", value: ResourceUsage.gpuTemp / 100, note: ResourceUsage.gpuTemp + "°", hide: ResourceUsage.gpuTemp <= 0 || !root.widget || !root.shows("showGpuTemp") },
        { name: "disk", value: ResourceUsage.diskUsedPercentage, note: Math.round(ResourceUsage.diskUsedPercentage * 100) + "%", hide: !root.shows("showDisk") }
    ].filter(level => !level.hide)
    readonly property int noteCols: root.levels.reduce((most, level) => Math.max(most, level.note.length), 4)
    readonly property int coreCols: root.cols >= 44 && root.cores.length > 0 ? (root.cores.length > 12 ? 24 : 14) : 0
    property string model: ""
    FileView {
        path: "/proc/cpuinfo"
        onLoaded: root.model = String(text().match(/^model name[^:]*: *(.+)$/m)?.[1] ?? "").replace(/\((R|TM)\)/gi, "").replace(/\s*(CPU|Processor|with .*|\d+-Core|@.*)/g, "").replace(/\s+/g, " ").trim()
    }
    readonly property bool named: root.rows >= 14 && root.cols >= 44
    readonly property int room: Math.max(2, root.rows - root.levels.length - (root.rows > 10 ? 1 : 0))
    status: "cpu " + Tui.padLeft(Math.round(ResourceUsage.cpuUsage * 100), 2) + "%" + (ResourceUsage.cpuTemp > 0 ? " " + ResourceUsage.cpuTemp + "°" : "")

    TText {
        visible: root.named
        width: graph.width
        say: [root.model, ResourceUsage.cpuFrequencyMhz > 0 ? (ResourceUsage.cpuFrequencyMhz / 1000).toFixed(2) + " GHz" : ""].filter(part => part.length > 0).join("  ")
        color: Tui.dim
    }
    TGraph {
        id: graph
        visible: root.charted
        y: root.named ? Tui.ch : 0
        width: (root.cols - (root.coreCols > 0 ? root.coreCols + 1 : 0)) * Tui.cw
        height: root.room * Tui.ch - y
        values: ResourceUsage.cpuUsageHistory
    }
    Grid {
        visible: root.coreCols > 0
        x: (root.cols - root.coreCols) * Tui.cw
        flow: Grid.TopToBottom
        rows: Math.max(1, Math.min(root.room, Math.ceil(root.cores.length / (root.coreCols > 14 ? 2 : 1))))
        columnSpacing: Tui.cw
        Repeater {
            model: root.coreCols > 0 ? Math.min(root.cores.length, root.room * (root.coreCols > 14 ? 2 : 1)) : 0
            Row {
                id: core
                required property int index
                spacing: Tui.cw
                TText { width: Tui.cw * 2; horizontalAlignment: Text.AlignRight; say: String(core.index); color: Tui.dim }
                TGauge { width: Tui.cw * (root.coreCols > 14 ? 8 : 11); value: root.cores[core.index] ?? 0; hot: true; anchors.verticalCenter: parent.verticalCenter }
            }
        }
    }
    Column {
        y: root.charted ? parent.height - height : Math.max(0, Math.floor((root.rows - root.levels.length) / 2)) * Tui.ch
        width: parent.width
        Repeater {
            model: root.levels.length
            Item {
                id: level
                required property int index
                readonly property var entry: root.levels[level.index]
                width: root.width
                height: Tui.ch
                TText { label: true; say: level.entry?.name ?? ""; color: Tui.soft }
                TGauge { x: Tui.cw * 5; width: Math.max(4, root.cols - 6 - root.noteCols) * Tui.cw; value: level.entry?.value ?? 0; hot: true; anchors.verticalCenter: parent.verticalCenter }
                TText { anchors.right: parent.right; width: Tui.cw * root.noteCols; horizontalAlignment: Text.AlignRight; say: level.entry?.note ?? "" }
            }
        }
    }
}
