pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import inir.services
import inir.modules.ansi.style

// Every disk that is mounted, how full it is and what is left on it.
Pane {
    id: root
    readonly property bool wanted: root.live && root.visible
    property var disks: []
    readonly property var here: root.disks[list.currentIndex] ?? null
    readonly property int each: root.rows >= root.disks.length * 3 - 1 ? 3 : root.rows >= root.disks.length * 2 ? 2 : 1
    // What each one is called, when its place says nothing.
    property var labels: ({})
    function named(disk: var): string {
        const last = disk.at === "/" ? "/" : disk.at.split("/").pop()
        return /^[0-9a-f]{4,8}-[0-9a-f-]{4,}$/i.test(last) ? root.labels[disk.from] || disk.from.split("/").pop() : last
    }
    status: root.disks.length > 0 ? Tui.say(Translation.tr("%1 free")).arg(root.size(root.disks.reduce((sum, disk) => sum + disk.free, 0))) : ""
    rawStatus: true
    hints: "⏎ " + Translation.tr("Open")
    wants: Math.max(3, root.disks.length * 3 - 1)
    drawing: "floppy"
    empty: root.disks.length === 0 && !read.running ? Translation.tr("No disks to show") : ""
    function size(bytes: real): string {
        const units = ["B", "K", "M", "G", "T", "P"]
        let at = 0
        while (bytes >= 1000 && at < units.length - 1) { bytes /= 1024; at++ }
        return (bytes >= 100 || at < 3 ? Math.round(bytes) : bytes.toFixed(1)) + units[at]
    }
    function open(disk: var): void { if (disk) { Qt.openUrlExternally("file://" + disk.at.split("/").map(encodeURIComponent).join("/")); root.done() } }
    function key(event: var): bool { return list.key(event) }
    Timer { interval: 15000; repeat: true; running: root.wanted; triggeredOnStart: true; onTriggered: { read.running = true; names.running = true } }
    Process {
        id: names
        command: ["lsblk", "-J", "-o", "PATH,LABEL,PARTLABEL"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = {}
                const walk = list => { for (const item of list ?? []) { found[item.path] = item.label || item.partlabel || ""; walk(item.children) } }
                try { walk(JSON.parse(text).blockdevices) } catch (error) {}
                root.labels = found
            }
        }
    }
    Process {
        id: read
        command: ["df", "-PTB1"]
        environment: ({ LC_ALL: "C" })
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {}
                const found = []
                for (const line of text.split("\n").slice(1)) {
                    const part = /^(\S+)\s+(\S+)\s+(\d+)\s+(\d+)\s+(\d+)\s+\S+\s+(.+)$/.exec(line)
                    if (!part || !part[1].startsWith("/dev/") && !/^(nfs|cifs|sshfs|fuse\.sshfs|fuse\.rclone|zfs|9p)/.test(part[2]) || part[1].startsWith("/dev/loop")) continue
                    const disk = { from: part[1], kind: part[2], used: Number(part[4]), free: Number(part[5]), at: part[6] }
                    disk.all = disk.used + disk.free
                    // Volumes of one disk are mounted many times over: the shortest place speaks for them.
                    const twin = seen[disk.from]
                    if (twin) { if (disk.at.length < twin.at.length) twin.at = disk.at; continue }
                    if (disk.all <= 0) continue
                    seen[disk.from] = disk
                    found.push(disk)
                }
                root.disks = found
            }
        }
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        total: root.disks.length
        onUsed: index => root.open(root.disks[index])
        delegate: THand {
            id: row
            required property int index
            readonly property var disk: root.disks[row.index] ?? ({ at: "", from: "", kind: "", used: 0, free: 0, all: 1 })
            readonly property real share: row.disk.used / Math.max(1, row.disk.all)
            readonly property bool lit: list.currentIndex === row.index && root.active
            readonly property string words: root.named(row.disk)
            readonly property string told: root.size(row.disk.used) + "/" + root.size(row.disk.all)
            readonly property int name: root.each > 1 ? 0 : Math.min(18, Math.floor(root.cols * 0.36))
            width: list.width
            height: (row.index === root.disks.length - 1 ? Math.min(2, root.each) : root.each) * Tui.ch
            Accessible.role: Accessible.ListItem
            Accessible.name: row.words + " " + row.told
            onMoved: list.currentIndex = row.index
            onClicked: { list.currentIndex = row.index; root.open(row.disk) }
            Rectangle { width: parent.width; height: Math.min(2, root.each) * Tui.ch; color: row.lit ? Tui.cursorRow : row.over ? Tui.hover : "transparent" }
            TText { id: mount; x: Tui.cw; width: root.each > 1 ? Math.min(row.words.length * Tui.cw, row.width - (row.told.length + 3) * Tui.cw) : row.name * Tui.cw; say: row.words; font.bold: true }
            TText { x: mount.x + mount.width + Tui.cw * 2; visible: root.each > 1; width: Math.max(0, figure.x - x - Tui.cw); say: row.disk.kind + "  " + row.disk.from.replace("/dev/", ""); color: Tui.dim }
            TText { id: figure; x: row.width - width - Tui.cw; say: row.told; color: Tui.soft }
            TGauge {
                x: Tui.cw * (1 + (row.name > 0 ? row.name + 1 : 0))
                y: root.each > 1 ? Tui.ch : 0
                width: Math.max(Tui.cw, Tui.snapW((row.name > 0 ? figure.x : row.width) - x - Tui.cw))
                value: row.share
                tone: Tui.heatOf(row.share)
            }
        }
    }
}
