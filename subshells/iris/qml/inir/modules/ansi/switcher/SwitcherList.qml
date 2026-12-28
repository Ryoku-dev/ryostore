pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// The windows as lines, with the picture of the one the cursor is on beside them.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property var regions: reveal.blurs ? [reveal.region] : []
    readonly property int cols: Math.min(Math.round(108 * root.host.size), Tui.cols(root.width) - 6)
    readonly property bool wide: root.cols >= 76
    readonly property int listCols: root.wide ? Math.floor(root.cols * 0.5) : root.cols - 2
    readonly property int rows: Math.min(Math.max(root.wide ? 13 : 3, root.host.windows.length), Math.min(24, Tui.rows(root.height) - 6))
    TReveal {
        id: reveal
        open: root.open
        width: root.cols * Tui.cw
        height: (root.rows + 2) * Tui.ch
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) * 0.45)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: true
            padX: 0
            title: Translation.tr("Windows")
            status: (root.host.at + 1) + "/" + root.host.windows.length
            footerRight: root.host.signs
            pressable: true
            onHinted: (words, sign) => root.host.pressed(sign)
            TList {
                id: list
                width: root.listCols * Tui.cw
                height: parent.height
                total: root.host.windows.length
                active: true
                currentIndex: root.host.at
                onUsed: index => root.host.take(index)
                onMiddle: index => root.host.shut(index)
                delegate: TRow {
                    id: row
                    readonly property var win: root.host.windows[row.index] ?? null
                    onMoved: root.host.at = row.index
                    lead: String(row.index + 1).padStart(root.host.windows.length > 9 ? 2 : 1)
                    leadTone: Tui.dim
                    indent: 0
                    words: "   " + (row.win?.title || AppSearch.appName(row.win?.appId ?? ""))
                    strong: row.here
                    end: AppSearch.appName(row.win?.appId ?? "")
                    TAppIcon {
                        parent: row
                        x: Tui.cw * (root.host.windows.length > 9 ? 4 : 3)
                        anchors.verticalCenter: parent.verticalCenter
                        icon: AppSearch.guessIcon(row.win?.appId ?? "")
                        name: AppSearch.appName(row.win?.appId ?? "")
                    }
                }
            }
            Rectangle { visible: root.wide; x: root.listCols * Tui.cw + Math.floor(Tui.cw / 2); width: 1; height: parent.height; color: Tui.line }
            WindowPicture {
                id: picture
                visible: root.wide
                x: (root.listCols + 2) * Tui.cw
                width: Tui.snapW(parent.width - x - Tui.cw)
                height: Math.min(root.rows - 2, Math.round(width * 0.6 / Tui.ch)) * Tui.ch
                win: root.host.here
                plain: root.host.plain
                chosen: true
            }
            Column {
                visible: root.wide
                x: picture.x
                y: picture.height
                width: picture.width
                TText { width: parent.width; say: root.host.here?.title ?? ""; font.bold: true }
                TText { width: parent.width; say: Tui.say(Translation.tr("Workspace")) + " " + (root.host.here?.workspaceIndex ?? ""); color: Tui.dim }
            }
        }
    }
}
