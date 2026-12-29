pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// Every window as a pane, as large as lets them all be seen, the name of each in its line.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property int across: root.plan.across
    readonly property var regions: Array.from({ length: panes.count }, (_, i) => panes.itemAt(i)).filter(item => item?.blurs).map(item => item.region)
    readonly property var plan: {
        const count = Math.max(1, root.host.windows.length)
        const wide = Tui.cols(root.width * Math.min(0.96, 0.92 * root.host.size)), high = Tui.rows(root.height * Math.min(0.94, 0.88 * root.host.size)), widest = Math.round(62 * root.host.size)
        const shape = Tui.cw / Tui.ch * 0.62
        let best = { across: Math.max(1, Math.floor(wide / 17)), cols: 16, rows: 6 }
        let most = 0
        for (let across = 1; across <= count; across++) {
            const down = Math.ceil(count / across)
            const rows = Math.min(Math.floor((high - down + 1) / down), Math.round(Math.min(widest, Math.floor((wide - across + 1) / across)) * shape) + 2)
            const cols = Math.min(widest, Math.floor((wide - across + 1) / across), Math.round((rows - 2) / shape) + 2)
            if (rows < 5 || cols < 16 || rows * cols <= most) continue
            most = rows * cols
            best = { across: across, cols: cols, rows: rows }
        }
        return best
    }
    readonly property int down: Math.ceil(root.host.windows.length / root.plan.across)
    readonly property int stepX: (root.plan.cols + 1) * Tui.cw
    readonly property int stepY: root.plan.rows * Tui.ch + Tui.cw

    Repeater {
        id: panes
        model: root.host.windows
        TReveal {
            id: pane
            required property var modelData
            required property int index
            readonly property int line: Math.floor(pane.index / root.plan.across)
            readonly property int inLine: Math.min(root.plan.across, root.host.windows.length - pane.line * root.plan.across)
            readonly property bool on: pane.index === root.host.at
            open: root.open
            width: root.plan.cols * Tui.cw
            height: root.plan.rows * Tui.ch
            x: Math.round((root.width - pane.inLine * root.stepX + Tui.cw) / 2) + (pane.index % root.plan.across) * root.stepX
            y: Math.round((root.height - root.down * root.stepY + Tui.cw) / 2) + pane.line * root.stepY
            TFrame {
                anchors.fill: parent
                ground: true
                focused: pane.on
                raw: true
                padX: 0
                titleKind: pane.on ? "inverse" : Tui.title === "inverse" ? "line" : Tui.title
                title: AppSearch.appName(pane.modelData.appId)
                status: pane.modelData.workspaceIndex > 0 ? String(pane.modelData.workspaceIndex) : ""
                footer: pane.modelData.title
                WindowPicture { anchors.fill: parent; win: pane.modelData; plain: root.host.plain; chosen: pane.on }
            }
            THand {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                Accessible.role: Accessible.ListItem
                Accessible.name: pane.modelData.title
                onMoved: root.host.at = pane.index
                onClicked: mouse => mouse.button === Qt.MiddleButton ? root.host.shut(pane.index) : root.host.take(pane.index)
            }
        }
    }
}
