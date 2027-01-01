pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Usage at a glance: CPU, temperature, memory, GPU and network throughput.
//   "ruler": bare icons and figures joined by short dotted rules;
//   "pills": each in a capsule with a 2 px border;
//   "bare":  bare icons and figures.
// Figures stay ivory; only a hot reading changes colour, with its own icon.
//
// The drives (SSD, NVMe, HDD) show how full each one is, in the warning
// colour from 90% up; a click opens the storage panel.
//
// When the bar is short of room (see BarFit), it gives up in steps: first
// the dotted rules (level 2), then the GPU (3), the temperature (4), the
// memory (6), the drives (7) and the network (8). The processor always
// stays.
Row {
    id: root

    property var screen: null
    property string look: "ruler"
    property int squeeze: 0
    readonly property real k: Math.max(0.6, Math.min(1.3, Settings.o.statSize / 100))

    readonly property int tempLevel: Theme.severity(Thermals.barValue, Thermals.barLimit)
    readonly property var wanted: [Settings.o.statCpu ? "cpu" : "", Settings.o.statTemp && Thermals.barValue > 0 ? "temp" : "", Settings.o.statRam ? "ram" : "", Settings.o.statDrives && root.barDrives.length > 0 ? "drives" : "", Settings.o.statGpu && Gpu.available ? "gpu" : "", Settings.o.statNet ? "net" : ""].filter(k => k !== "")

    // The drives that show: mounted ones, less those left out.
    readonly property var barDrives: Storage.drives.filter(d => d.total > 0 && !(Settings.o.hiddenDrives ?? []).includes(d.name))
    readonly property bool watchDrives: Settings.o.statDrives && !ShellState.quiet
    property bool watches: false
    function tend(on) {
        if (root.watches === on)
            return;
        root.watches = on;
        Storage.watch(on);
    }
    onWatchDrivesChanged: root.tend(root.watchDrives)
    Component.onCompleted: root.tend(root.watchDrives)
    Component.onDestruction: root.tend(false)

    // How lively an arrow is for a rate in bytes a second: still under
    // 2 kB/s, quicker with every tenfold.
    function flowOf(rate) {
        return rate < 2048 ? 0 : Math.min(1, 0.25 + Math.log10(rate / 2048) / 5);
    }
    function driveTag(d) {
        if (Settings.o.driveLabel === "name")
            return d.isRoot ? I18n.t("sysDrive") : (d.label || d.short);
        return d.short;
    }
    function esc(t) {
        return String(t).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
    }
    readonly property string drivesText: root.barDrives.map(d => {
        const pct = Math.round(d.percent);
        const tag = '<font color="' + Theme.gold + '">' + root.esc(root.driveTag(d)) + "</font>&nbsp;";
        return tag + (pct >= 90 ? '<font color="' + Theme.severityColor(2) + '">' + pct + "%</font>" : pct + "%");
    }).join("&nbsp;&nbsp;")
    readonly property var shown: root.keysAt(root.squeeze)
    readonly property string lookNow: root.look === "ruler" && root.squeeze >= 2 ? "bare" : root.look
    // Each figure's own width, measured even while it is hidden.
    readonly property var natural: ({
            cpu: cpuEntry.itemW,
            temp: tempEntry.itemW,
            ram: ramEntry.itemW,
            drives: drivesEntry.itemW,
            gpu: gpuEntry.itemW,
            net: netEntry.itemW
        })

    function keysAt(level) {
        return root.wanted.filter(k => !(k === "gpu" && level >= 3) && !(k === "temp" && level >= 4) && !(k === "ram" && level >= 6) && !(k === "drives" && level >= 7) && !(k === "net" && level >= 8));
    }
    // The width the figures would take at a squeeze level.
    function widthAt(level) {
        const keys = root.keysAt(level);
        const look = root.look === "ruler" && level >= 2 ? "bare" : root.look;
        const gap = look === "pills" ? 8 : (look === "ruler" ? 2 + 16 + 2 : 6);
        let w = 0;
        for (let i = 0; i < keys.length; i++)
            w += root.natural[keys[i]] + (i > 0 ? gap : 0);
        return w;
    }

    spacing: root.lookNow === "pills" ? 8 : (root.lookNow === "ruler" ? 2 : 6)

    Entry {
        id: cpuEntry
        host: root
        key: "cpu"
        panel: "thermals"
        icon: "cpu"
        ratio: Sys.cpu
        value: Math.round(Sys.cpu * 100) + "%"
        label: I18n.t("cpu") + " " + value
    }
    Entry {
        id: tempEntry
        host: root
        key: "temp"
        panel: "thermals"
        icon: root.tempLevel === 2 ? "flame" : (root.tempLevel === 1 ? "warning" : "thermometer")
        iconColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.gold
        valueColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.text1
        ratio: Thermals.barLimit > 0 ? Thermals.barValue / Thermals.barLimit : 0
        value: Math.round(Thermals.barValue) + "°"
        label: I18n.t("temperature") + " " + value
    }
    Entry {
        id: ramEntry
        host: root
        key: "ram"
        panel: "storage"
        icon: "memory"
        ratio: Sys.memRatio
        value: Math.round(Sys.memRatio * 100) + "%"
        label: I18n.t("memory") + " " + value
    }
    Entry {
        id: drivesEntry
        host: root
        key: "drives"
        panel: "storage"
        icon: "drive"
        rich: true
        // The fullest one.
        ratio: root.barDrives.reduce((m, d) => Math.max(m, d.percent / 100), 0)
        iconColor: ratio >= 0.9 ? Theme.severityColor(2) : Theme.gold
        value: root.drivesText
        label: I18n.t("drivesBtn") + " " + root.barDrives.map(d => root.driveTag(d) + " " + Math.round(d.percent) + "%").join(", ")
    }
    Entry {
        id: gpuEntry
        host: root
        key: "gpu"
        panel: "gpu"
        icon: "gpu"
        ratio: Gpu.util
        value: Math.round(Gpu.util * 100) + "%"
        label: I18n.t("gpu") + " " + value
    }
    Entry {
        id: netEntry
        host: root
        key: "net"
        panel: "network"
        icon: "arrowDown"
        flow: root.flowOf(Sys.rxRate)
        flow2: root.flowOf(Sys.txRate)
        value: Sys.formatRate(Sys.rxRate)
        icon2: "arrowUp"
        value2: Sys.formatRate(Sys.txRate)
        label: I18n.t("network")
    }

    component Entry: Row {
        id: entry

        property var host: null
        readonly property real k: entry.host?.k ?? 1
        property string key: ""
        property string panel: ""
        property string icon: ""
        property string value: ""
        property string icon2: ""
        property string value2: ""
        property color iconColor: Theme.gold
        // 0..1 draws the icon in a small ring gauge; below 0, bare.
        property real ratio: -1
        property color valueColor: Theme.text1
        property string label: ""
        property bool rich: false
        // Traffic: how fast each arrow runs, 0 still.
        property real flow: 0
        property real flow2: 0
        readonly property int place: (entry.host?.shown.indexOf(entry.key) ?? -1)
        readonly property real itemW: entry.host?.look === "pills" ? pill.implicitWidth : item.implicitWidth
        readonly property bool open: ShellState.openPanel === entry.panel && ShellState.panelScreen === entry.host?.screen

        function toggle(x) {
            ShellState.toggle(entry.panel, entry.host?.screen, x);
        }

        visible: entry.place >= 0
        spacing: 2

        Rule {
            visible: entry.host?.lookNow === "ruler" && entry.place > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            color: Theme.alpha(Theme.text1, 0.26)
        }

        Pill {
            id: pill
            visible: entry.host?.look === "pills"
            anchors.verticalCenter: parent.verticalCenter
            icon: entry.icon
            value: entry.value
            rich: entry.rich
            ratio: Settings.o.statDials && !entry.rich ? entry.ratio : -1
            iconColor: entry.iconColor
            valueColor: entry.valueColor
            active: entry.open
            k: entry.k
            label: entry.label
            opens: entry.panel
            on: entry.host?.screen ?? null
            onClicked: x => entry.toggle(x)

            Arrow {
                visible: entry.icon2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon2
                size: 14 * entry.k
                color: Theme.gold
                flow: entry.flow2
                up: true
            }
            Figure {
                visible: entry.value2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: entry.value2
                weight: Font.Medium
                font.pixelSize: Math.round(13 * entry.k)
                color: entry.valueColor
            }
        }

        BarItem {
            id: item
            visible: entry.host?.look !== "pills"
            anchors.verticalCenter: parent.verticalCenter
            active: entry.open
            k: entry.k
            label: entry.label
            opens: entry.panel
            on: entry.host?.screen ?? null
            onClicked: x => entry.toggle(x)

            Arrow {
                visible: !dial.visible
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon
                size: 15 * entry.k
                color: entry.iconColor
                flow: entry.flow
            }
            Dial {
                id: dial
                visible: entry.ratio >= 0 && Settings.o.statDials
                anchors.verticalCenter: parent.verticalCenter
                size: 2 * Math.round(13 * entry.k)
                icon: entry.icon
                ratio: entry.ratio
                color: entry.iconColor
            }
            Figure {
                anchors.verticalCenter: parent.verticalCenter
                textFormat: entry.rich ? Text.StyledText : Text.PlainText
                text: entry.value
                weight: Font.Medium
                font.pixelSize: Math.round(13 * entry.k)
                color: entry.open ? Theme.select : entry.valueColor
            }
            Arrow {
                visible: entry.icon2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon2
                size: 15 * entry.k
                color: entry.iconColor
                flow: entry.flow2
                up: true
            }
            Figure {
                visible: entry.value2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: entry.value2
                weight: Font.Medium
                font.pixelSize: Math.round(13 * entry.k)
                color: entry.valueColor
            }
        }
    }

    // An icon that, given a flow, runs through its box in its own direction
    // and fades in and out at the ends, as traffic passes.
    component Arrow: Item {
        id: arrow
        property string name: ""
        property real size: 15
        property color color: Theme.gold
        property real flow: 0
        property bool up: false
        property real u: 0.5
        property real lastT: -1

        implicitWidth: arrow.size
        implicitHeight: arrow.size

        Icon {
            readonly property real way: arrow.flow > 0 ? (arrow.u - 0.5) * 0.6 * arrow.size : 0
            y: arrow.up ? -way : way
            opacity: arrow.flow > 0 ? Math.min(1, 1.7 * Math.sin(Math.PI * arrow.u) + 0.15) : 1
            name: arrow.name
            size: arrow.size
            color: arrow.color
        }
        Pulse {
            id: run
            anchors.fill: parent
            want: arrow.flow > 0
            onTChanged: {
                const dt = run.t - arrow.lastT;
                arrow.lastT = run.t;
                if (dt > 0 && dt < 0.5)
                    arrow.u = (arrow.u + dt * (0.35 + 1.6 * arrow.flow)) % 1;
            }
        }
    }
}
