pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import inir.services
import inir.modules.common
import inir.modules.ansi.style
import inir.host

// The card every terminal shows on the first day: whose machine it is and what it is made of.
Pane {
    id: root
    property var facts: ({})
    readonly property bool logo: root.cols >= 40
    readonly property int logoCols: root.logo ? Math.min(22, Math.floor(root.cols * 0.36)) : 0
    readonly property var lines: [
        ["os", SystemInfo.distroName], ["kernel", root.facts.kernel ?? ""], ["host", root.facts.host ?? ""], ["up", DateTime.uptimeDisplay],
        ["wm", CompositorService.compositor ?? SystemInfo.desktopEnvironment], ["shell", "Shima, ANSi"], ["cpu", root.facts.cpu ?? ""], ["gpu", root.facts.gpu ?? ""],
        ["mem", ResourceUsage.memoryTotal > 1 ? ResourceUsage.maxAvailableMemoryString : ""], ["font", Tui.fontFamily.replace(/ Nerd Font.*$/, "") + " " + Tui.fontSize]
    ].filter(line => String(line[1] ?? "").length > 0).slice(0, Math.max(1, root.rows - 5))
    Process {
        running: true
        command: ["sh", "-c", "uname -r; cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo; sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -1; lspci 2>/dev/null | sed -n 's/.*\\(VGA\\|3D\\)[^:]*: //p' | head -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [kernel, host, cpu, gpu] = text.split("\n")
                const brief = name => String(name ?? "").replace(/\((R|TM|tm|r)\)/g, "").replace(/\s*(CPU|Processor|with .*|\d+-Core|Corporation|\(rev .*\))/g, "").replace(/\s+@.*$/, "").replace(/\s+/g, " ").trim()
                root.facts = { kernel, host: String(host ?? "").trim(), cpu: brief(cpu), gpu: brief(String(gpu ?? "").replace(/^.*\[(.+?)\].*$/, "$1")) }
            }
        }
    }
    Image { id: mark; visible: false; source: Qt.resolvedUrl(Host.shellPath("assets/icons/" + SystemInfo.distroIcon + ".svg")); sourceSize: Qt.size(256, 256) }
    TPicture {
        visible: root.logo
        width: root.logoCols * Tui.cw
        height: Math.round(width / Tui.ch) * Tui.ch
        y: Math.max(0, Math.floor((root.rows - Tui.rows(height)) / 2)) * Tui.ch
        source: mark.source
        colours: "ink"
        see: true
        answers: false
    }
    Column {
        x: root.logo ? (root.logoCols + 2) * Tui.cw : 0
        width: root.width - x
        anchors.verticalCenter: parent.verticalCenter
        Row {
            TText { say: SystemInfo.username; color: Tui.accent; font.bold: true }
            TText { say: "@"; color: Tui.dim }
            TText { say: SystemInfo.hostname; color: Tui.accent; font.bold: true }
        }
        TText { say: "-".repeat(Math.min(root.cols, SystemInfo.username.length + SystemInfo.hostname.length + 1)); color: Tui.line }
        Repeater {
            model: root.lines.length
            Item {
                id: fact
                required property int index
                width: parent.width
                height: Tui.ch
                TText { width: Tui.cw * 7; label: true; say: root.lines[fact.index]?.[0] ?? ""; color: Tui.accent }
                TText { x: Tui.cw * 8; width: parent.width - x; say: String(root.lines[fact.index]?.[1] ?? "") }
            }
        }
        Item { width: 1; height: Tui.ch; visible: root.rows >= 8 }
        Repeater {
            model: root.rows >= 8 ? 2 : 0
            Row {
                id: half
                required property int index
                Repeater { model: 8; Rectangle { required property int index; width: Tui.cw * 3; height: Tui.ch; color: Tui.sixteen[half.index * 8 + index] } }
            }
        }
    }
}
