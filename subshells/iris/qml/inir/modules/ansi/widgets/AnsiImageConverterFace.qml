import QtQuick
import inir.services
import inir.modules.ansi.style

// A hole in the pane to drop pictures in, and what they come out as.
AnsiFace {
    id: root
    readonly property string phase: String(root.widget.conversionState ?? "idle")
    readonly property bool working: root.phase === "converting"
    readonly property string format: String(root.widget.selectedFormat ?? "webp")
    readonly property int total: Number(root.widget.queueTotal ?? 0)
    readonly property int done: Number(root.widget.queueDone ?? 0)
    readonly property color cue: root.phase === "error" ? Tui.red : root.phase === "done" ? Tui.green : root.phase === "hover" ? Tui.accent : Tui.line
    title: Translation.tr("Image converter")
    status: root.working ? root.done + "/" + root.total : ""

    TBox {
        width: root.cols * Tui.cw
        height: (root.rows - (root.large ? 2 : 1)) * Tui.ch
        frame: root.phase === "idle" ? "dashed" : Tui.frame === "none" ? "light" : Tui.frame
        tone: root.cue
        paint: root.phase === "hover" ? Tui.cursorRow : "transparent"
        Column {
            anchors.centerIn: parent
            width: parent.width - Tui.cw * 4
            spacing: root.large ? Tui.ch : 0
            TBig {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.large && !root.working
                text: root.format
                size: 2
                tone: root.phase === "error" ? Tui.red : Tui.accent
            }
            TText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                label: root.phase === "idle" || root.phase === "hover"
                say: root.phase === "idle" ? Translation.tr("Drop images here to convert to %1").arg(root.format)
                    : root.phase === "hover" ? Translation.tr("Release to convert to %1").arg(root.format) : String(root.widget.statusMessage ?? "")
                color: root.phase === "error" ? Tui.red : root.phase === "idle" ? Tui.dim : Tui.fg
            }
            TGauge { visible: root.working; width: parent.width; value: root.total > 0 ? root.done / root.total : 0 }
        }
        DropArea {
            anchors.fill: parent
            keys: ["text/uri-list"]
            onEntered: drag => { drag.accept(Qt.CopyAction); root.widget.hoverDrop(true) }
            onExited: root.widget.hoverDrop(false)
            onDropped: drop => root.widget.takeDrop(drop)
        }
    }
    TSegmented {
        y: (root.rows - 1) * Tui.ch
        width: Math.min(implicitWidth, root.cols * Tui.cw)
        enabled: !root.working
        focusable: false
        accessibleName: Translation.tr("Format")
        current: root.format
        options: Array.from(root.widget.formats ?? []).map(format => ({ value: format, label: format }))
        onPicked: value => root.widget.setFormat(value)
    }
}
