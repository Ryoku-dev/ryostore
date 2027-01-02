pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell.Io
import "kit"
import "sysinfo.js" as Sys
import "leader.js" as Leader

// The system drawer's page: the machine at a glance, in compact rows.
// It reads only while showing (`live`), once a second, through
// bin/edge-drawers-sysinfo, which never wakes a sleeping NVIDIA GPU. Graphs
// keep the last 30 seconds, and start with the line from when the drawer last closed.
FocusScope {
    id: root

    required property var ctl
    property bool live: false
    readonly property bool showing: root.live

    readonly property var cfg: root.ctl.cfg
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.1)
    readonly property bool busy: false
    function focusInput() { root.forceActiveFocus(); }

    // ── reading ──
    property var prev: null
    property var snap: null
    property var rates: ({ cpu: null, down: null, up: null, top: [] })
    property var cpuHist: []
    property var gpuHist: []
    property var downHist: []
    property var upHist: []
    // the graphs from when it last closed, which the readings push out
    property var old: Leader.state.sysGraphs || { cpu: [], gpu: [], down: [], up: [] }
    function keep() {
        const kept = (was, now) => Sys.before(was, now).concat(now);
        root.old = { cpu: kept(root.old.cpu, root.cpuHist), gpu: kept(root.old.gpu, root.gpuHist), down: kept(root.old.down, root.downHist), up: kept(root.old.up, root.upHist) };
        Leader.state.sysGraphs = root.old;
        root.cpuHist = []; root.gpuHist = []; root.downHist = []; root.upHist = [];
    }
    Component.onDestruction: if (root.live) root.keep()

    // which hardware there is, so the drawer's tallest height (its segment on
    // a shared edge) is known before any reading and does not change as
    // readings arrive. Learnt once per shell with one script run at load,
    // then kept up to date by live readings.
    property var shape: Leader.state.sysShape || null
    // a reading that could not tell the disks changes nothing about them
    function shapeOf(s) {
        const disks = s.disks ? s.disks.length : root.shape ? root.shape.disks : 0;
        return { gpu: s.gpu !== null, battery: s.battery !== null, disks: disks, net: s.net !== null };
    }
    function learn(s) {
        const next = root.shapeOf(s);
        if (JSON.stringify(next) === JSON.stringify(root.shape)) return;
        root.shape = next;
        Leader.state.sysShape = next;
    }
    Process {
        id: probe
        command: [root.script]
        running: root.shape === null
        stdout: StdioCollector { onStreamFinished: root.learn(Sys.parse(this.text)) }
    }

    readonly property string script: decodeURIComponent(Qt.resolvedUrl("../../bin/edge-drawers-sysinfo").toString().replace(/^file:\/\//, ""))
    Process {
        id: reader
        command: [root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.live) return;
                const s = Sys.parse(this.text);
                if (!s.disks && root.snap) s.disks = root.snap.disks;
                root.rates = Sys.diff(root.prev, s);
                root.prev = s;
                root.snap = s;
                root.learn(s);
                if (root.rates.cpu !== null) {
                    root.cpuHist = Sys.push(root.cpuHist, root.rates.cpu);
                    root.gpuHist = Sys.push(root.gpuHist, s.gpu ? s.gpu.usage : null);
                    root.downHist = Sys.push(root.downHist, root.rates.down);
                    root.upHist = Sys.push(root.upHist, root.rates.up);
                }
            }
        }
    }
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.showing
        onTriggered: if (!reader.running) reader.running = true
    }
    onLiveChanged: if (root.live) {
        // it may have been open on another screen since
        if (Leader.state.sysGraphs) root.old = Leader.state.sysGraphs;
    } else {
        root.keep();
        root.prev = null; root.snap = null;
        root.rates = { cpu: null, down: null, up: null, top: [] };
    }

    // ── formatting ──
    function bytes(n) {
        if (n === null || n === undefined) return "–";
        const u = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (n >= 1024 && i < u.length - 1) { n /= 1024; i++; }
        return (n >= 100 || i === 0 ? Math.round(n) : n.toFixed(1)) + " " + u[i];
    }
    function pct(v) { return v === null || v === undefined ? "–" : Math.round(v) + "%"; }
    // small shares keep a decimal, so an idle machine is not all 0%
    function share(v) { return v === null || v === undefined ? "" : (v < 10 ? v.toFixed(1) : Math.round(v)) + "%"; }
    function deg(v) { return v === null || v === undefined ? "" : Math.round(v) + "°C"; }
    function mins(m) { return m === null ? "" : (m >= 60 ? Math.floor(m / 60) + "h " : "") + (m % 60) + "m"; }

    // which rows show: switched on, and with hardware behind them
    readonly property var s: root.snap
    readonly property var hw: root.shape || { gpu: false, battery: false, disks: 0, net: false }
    readonly property bool showGpu: root.cfg.showGpu && root.hw.gpu
    readonly property bool showBattery: root.cfg.showBattery && root.hw.battery
    readonly property bool showNet: root.cfg.showNet && root.hw.net
    // until a reading tells the disks, one empty row per known disk, so the drawer
    // opens at its final size instead of growing as readings arrive
    readonly property var disks: !root.cfg.showDisks ? [] : root.s && root.s.disks ? root.s.disks : Array(root.hw.disks).fill(null)
    readonly property int diskRows: root.cfg.showDisks ? root.hw.disks : 0
    readonly property int rowCount: (root.cfg.showCpu ? 1 : 0) + (root.showGpu ? 1 : 0) + (root.cfg.showMem ? 1 : 0)
        + root.diskRows + (root.showNet ? 1 : 0) + (root.showBattery ? 1 : 0)
        + (root.cfg.showTop ? 4 : 0)

    // its height comes from the hardware it has and the rows switched on, not
    // from readings, so it is the same closed, opening and open
    readonly property real restHeight: header.height + 8 + Math.max(1, root.rowCount) * root.rowH
    readonly property real maxHeight: root.restHeight
    readonly property real minHeight: header.height + 8 + 3 * root.rowH
    implicitHeight: root.restHeight

    // ── pieces ──
    // rows on a card or a tile keep clear of its sides
    readonly property real lead: Theme.follows ? 8 : 0
    component Label: PlainLabel {
        cfg: root.cfg
        fs: root.fs - 1
        color: Theme.dim
    }
    component Value: PlainLabel {
        cfg: root.cfg
        fs: root.fs - 1
        figure: true
        font.features: { "tnum": 1 }
        horizontalAlignment: Text.AlignRight
    }
    // a small line graph of the last 30 seconds, and dimmed before it what was there
    // when the drawer last closed. A `share` is a percentage; other values are shown
    // against the largest of them.
    component Spark: Canvas {
        id: sp
        property var values: []
        property var old: []
        property var second: []
        property var oldSecond: []
        property bool share: true
        readonly property var inks: [Theme.accent, Theme.hair, Theme.trim.grid]
        width: parent ? parent.width : 0
        height: root.fs * 1.3
        onValuesChanged: requestPaint()
        onOldChanged: requestPaint()
        onInksChanged: requestPaint()
        onPaint: {
            const g = getContext("2d"), w = sp.width, h = sp.height, A = Theme.accent;
            g.reset();
            if (Theme.trim.etched) {
                // a plate with a cut corner, so that an empty graph is seen to be one, and
                // a line along its floor, which the readings take over from the right
                const cut = 5;
                g.beginPath(); g.moveTo(0, 0); g.lineTo(w - cut, 0); g.lineTo(w, cut); g.lineTo(w, h); g.lineTo(0, h); g.closePath();
                g.fillStyle = Qt.rgba(Theme.hair.r, Theme.hair.g, Theme.hair.b, Theme.hair.a * 0.6); g.fill();
                g.clip();
                g.fillStyle = Qt.rgba(A.r, A.g, A.b, 0.4); g.fillRect(0, h - 1, w, 1);
            }
            // quarters of the time, and a floor to stand on
            if (Theme.trim.grid.a > 0) {
                g.strokeStyle = Theme.trim.grid; g.lineWidth = 1; g.beginPath();
                for (let i = 0; i < (Theme.trim.ruled ? 5 : 0); i++) { const x = Math.round(i * (w - 1) / 4) + 0.5; g.moveTo(x, 0); g.lineTo(x, h); }
                g.moveTo(0, h - 0.5); g.lineTo(w, h - 0.5); g.stroke();
            }
            const was = Sys.before(sp.old, sp.values), wasSecond = Sys.before(sp.oldSecond, sp.second);
            const all = was.concat(sp.values, wasSecond, sp.second);
            const max = sp.share ? Sys.top(all) : Math.max(1, ...all);
            const dx = w / (Sys.SPAN - 1);
            // `after` is how many readings are to the right of these
            const line = (vals, after, alpha, fill) => {
                if (vals.length < 2) return;
                const x0 = w - (vals.length - 1 + after) * dx;
                g.globalAlpha = alpha;
                g.beginPath();
                vals.forEach((v, i) => {
                    const y = h - 1 - Math.min(1, v / max) * (h - 2);
                    if (i === 0) g.moveTo(x0, y); else g.lineTo(x0 + i * dx, y);
                });
                g.strokeStyle = A; g.lineWidth = 1.2; g.stroke();
                if (!fill) return;
                g.lineTo(x0 + (vals.length - 1) * dx, h); g.lineTo(x0, h); g.closePath();
                g.fillStyle = Qt.rgba(A.r, A.g, A.b, 0.25); g.fill();
            };
            line(was, sp.values.length, 0.4, true);
            line(wasSecond, sp.second.length, 0.25, false);
            line(sp.values, 0, 1, true);
            line(sp.second, 0, 0.6, false);
        }
    }
    // a reading: label, a graph or bar in the middle, value and extra on the right
    component ReadingRow: Item {
        id: r
        property string label: ""
        property string value: ""
        property string extra: ""
        default property alias middle: mid.data
        property bool last: false
        width: listCol.width
        height: root.rowH
        RowPlate { cfg: root.cfg; listed: true; last: r.last }
        Label { anchors.left: parent.left; anchors.leftMargin: root.lead; anchors.verticalCenter: parent.verticalCenter; width: parent.width * 0.26 - x; text: r.label }
        Item { id: mid; x: parent.width * 0.28; anchors.verticalCenter: parent.verticalCenter; width: Theme.follows ? Math.max(72, r.width * 0.72 - root.fs * (Theme.trim.ruled ? 16.5 : 14)) : 72; height: root.fs * 1.3 }
        Value { id: valueText; anchors.right: extraText.left; anchors.rightMargin: r.extra === "" ? 0 : 8; anchors.verticalCenter: parent.verticalCenter; text: r.value }
        Value { id: extraText; anchors.right: parent.right; anchors.rightMargin: root.lead; anchors.verticalCenter: parent.verticalCenter; text: r.extra; color: Theme.dim }
    }

    DrawerHeader { id: header; ctl: root.ctl; title: "System"; icon: "monitoring" }

    // a drawer set shorter than its rows scrolls
    Keys.onPressed: event => {
        const ctrl = event.modifiers === Qt.ControlModifier, down = event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J);
        if (!down && event.key !== Qt.Key_Up && !(ctrl && event.key === Qt.Key_K)) return;
        const to = flick.contentY + (down ? root.rowH : -root.rowH);
        flick.contentY = Math.max(0, Math.min(flick.contentHeight - flick.height, to));
        event.accepted = true;
    }
    Card {
        id: card
        cfg: root.cfg
        anchors.top: header.bottom
        anchors.topMargin: 8
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
    Flickable {
        id: flick
        objectName: "rows"
        anchors.fill: parent
        contentHeight: listCol.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar { policy: flick.contentHeight > flick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }

        Column {
            id: listCol
            width: flick.width

            ReadingRow {
                visible: root.cfg.showCpu
                label: "CPU"
                value: root.pct(root.rates.cpu)
                extra: root.s ? root.deg(root.s.cpuTemp) : ""
                Spark { values: root.cpuHist; old: root.old.cpu }
            }
            ReadingRow {
                visible: root.showGpu
                label: "GPU"
                value: !root.s || !root.s.gpu ? "" : root.s.gpu.state === "asleep" ? "asleep" : root.pct(root.s.gpu.usage)
                extra: root.s && root.s.gpu ? root.deg(root.s.gpu.temp) : ""
                Spark { values: root.gpuHist; old: root.old.gpu }
            }
            ReadingRow {
                visible: root.cfg.showMem
                label: "RAM"
                value: root.s && root.s.mem ? root.bytes(root.s.mem.total - root.s.mem.avail) + " / " + root.bytes(root.s.mem.total) : "–"
                Meter { cfg: root.cfg; width: parent.width; anchors.verticalCenter: parent.verticalCenter; part: root.s && root.s.mem ? 1 - root.s.mem.avail / root.s.mem.total : 0 }
            }
            Repeater {
                model: root.disks
                delegate: ReadingRow {
                    id: dr
                    required property var modelData
                    label: !dr.modelData ? "Disk" : dr.modelData.mount === "/" ? "Disk /" : dr.modelData.mount
                    value: !dr.modelData ? "–" : root.bytes(dr.modelData.used) + " / " + root.bytes(dr.modelData.size)
                    Meter { cfg: root.cfg; width: parent.width; anchors.verticalCenter: parent.verticalCenter; part: dr.modelData ? dr.modelData.used / dr.modelData.size : 0 }
                }
            }
            ReadingRow {
                visible: root.showNet
                label: "Network"
                value: root.rates.down === null ? "–" : "↓ " + root.bytes(root.rates.down) + "/s"
                extra: root.rates.up === null ? "" : "↑ " + root.bytes(root.rates.up) + "/s"
                Spark { values: root.downHist; old: root.old.down; second: root.upHist; oldSecond: root.old.up; share: false }
            }
            ReadingRow {
                id: bat
                visible: root.showBattery
                readonly property var b: root.s ? root.s.battery : null
                label: "Battery"
                value: !bat.b ? "" : root.pct(bat.b.charge) + (bat.b.watts > 0 ? " · " + bat.b.watts + " W" : "")
                extra: !bat.b ? "" : bat.b.minutesLeft !== null ? root.mins(bat.b.minutesLeft) + (bat.b.status === "Charging" ? " to full" : " left") : bat.b.status.toLowerCase()
                Meter { cfg: root.cfg; width: parent.width; anchors.verticalCenter: parent.verticalCenter; part: bat.b && bat.b.charge !== null ? bat.b.charge / 100 : 0; high: Sys.batteryLow(bat.b) }
            }
            Item {
                visible: root.cfg.showTop
                width: flick.width
                height: root.rowH
                SectionLabel { cfg: root.cfg; fs: root.fs - 3; x: root.lead; width: parent.width - 2 * x; anchors.bottom: parent.bottom; anchors.bottomMargin: Theme.follows ? 6 : 2; text: "Top processes" }
            }
            Repeater {
                model: root.cfg.showTop ? 3 : 0
                delegate: Item {
                    id: pr
                    required property int index
                    readonly property var p: root.rates.top.length > pr.index ? root.rates.top[pr.index] : null
                    width: listCol.width
                    height: root.rowH
                    RowPlate { cfg: root.cfg; listed: true; last: pr.index === 2 }
                    Label { anchors.left: parent.left; anchors.leftMargin: root.lead; anchors.right: cpuText.left; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; text: pr.p ? pr.p.name : (pr.index === 0 ? "–" : ""); color: Theme.bright }
                    Value { id: cpuText; anchors.right: memText.left; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: pr.p ? root.share(pr.p.cpu) : "" }
                    Value { id: memText; anchors.right: parent.right; anchors.rightMargin: root.lead; anchors.verticalCenter: parent.verticalCenter; width: root.fs * 5; text: pr.p ? root.bytes(pr.p.rss) : ""; color: Theme.dim }
                }
            }
        }
    }
    }
}
