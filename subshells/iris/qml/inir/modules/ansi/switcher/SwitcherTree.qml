pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style

// The desktop as a tree: each workspace a branch, its windows hanging from it. Tab goes by the last used; up and down, by
// the tree.
Item {
    id: root
    required property var host
    property bool open: false
    readonly property var regions: reveal.blurs ? [reveal.region] : []
    readonly property var lines: {
        const spaces = []
        root.host.windows.forEach((win, at) => {
            let space = spaces.find(item => item.id === win.workspaceId)
            if (!space) {
                const known = (NiriService.allWorkspaces ?? []).find(item => item.id === win.workspaceId)
                space = { id: win.workspaceId, index: win.workspaceIndex ?? 0, name: String(known?.name ?? ""), output: String(known?.output ?? ""), wins: [] }
                spaces.push(space)
            }
            space.wins.push({ win: win, at: at })
        })
        spaces.sort((a, b) => a.output === b.output ? a.index - b.index : a.output < b.output ? -1 : 1)
        const several = Quickshell.screens.length > 1
        const out = []
        spaces.forEach((space, s) => {
            const last = s === spaces.length - 1
            out.push({ at: -1, stem: last ? "└─ " : "├─ ", words: String(space.index) + (space.name ? " " + space.name : ""), end: several ? space.output : "" })
            space.wins.forEach((item, w) => out.push({ at: item.at, win: item.win, stem: (last ? "   " : "│  ") + (w === space.wins.length - 1 ? "└─ " : "├─ ") }))
        })
        return out
    }
    readonly property int here: root.lines.findIndex(line => line.at === root.host.at)
    // The next window in the tree, over the branches.
    function move(by: int): void {
        for (let i = root.here + by; i >= 0 && i < root.lines.length; i += by) if (root.lines[i].at >= 0) { root.host.at = root.lines[i].at; return }
    }
    readonly property int rows: Math.min(root.lines.length, Math.max(6, Math.min(Math.round(28 * root.host.size), Tui.rows(root.height) - 6)))
    TReveal {
        id: reveal
        open: root.open
        width: Math.min(Tui.cols(root.width) - 4, Math.round(74 * root.host.size)) * Tui.cw
        height: (root.rows + 3) * Tui.ch
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) * 0.45)
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }
        TFrame {
            anchors.fill: parent
            ground: true
            focused: true
            padX: 1
            title: Translation.tr("Windows")
            status: (root.host.at + 1) + "/" + root.host.windows.length
            TText { say: "."; color: Tui.dim }
            ListView {
                id: tree
                y: Tui.ch
                width: parent.width
                height: root.rows * Tui.ch
                clip: true
                interactive: false
                model: root.lines
                currentIndex: root.here
                highlightFollowsCurrentItem: false
                onCurrentIndexChanged: tree.positionViewAtIndex(tree.currentIndex, ListView.Contain)
                delegate: THand {
                    id: line
                    required property var modelData
                    readonly property bool leaf: line.modelData.at >= 0
                    readonly property bool on: line.leaf && line.modelData.at === root.host.at
                    readonly property int stem: line.modelData.stem.length
                    enabled: line.leaf
                    width: tree.width
                    height: Tui.ch
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    onMoved: root.host.at = line.modelData.at
                    onClicked: mouse => mouse.button === Qt.MiddleButton ? root.host.shut(line.modelData.at) : root.host.take(line.modelData.at)
                    Accessible.role: Accessible.ListItem
                    Accessible.name: line.modelData.win?.title ?? line.modelData.words
                    TText { elide: Text.ElideNone; say: line.modelData.stem; color: Tui.line }
                    Rectangle { visible: line.on; x: line.stem * Tui.cw; width: parent.width - x; height: parent.height; color: Tui.accent }
                    TText { visible: !line.leaf; x: line.stem * Tui.cw; say: line.modelData.words ?? ""; font.bold: true; color: Tui.accent }
                    TAppIcon {
                        visible: line.leaf
                        x: (line.stem + 1) * Tui.cw
                        anchors.verticalCenter: parent.verticalCenter
                        icon: line.leaf ? AppSearch.guessIcon(line.modelData.win.appId) : ""
                        name: line.leaf ? AppSearch.appName(line.modelData.win.appId) : ""
                        letterTone: line.on ? Tui.inkOnAccent : hue
                    }
                    TText {
                        visible: line.leaf
                        x: (line.stem + 4) * Tui.cw
                        width: parent.width - x - tail.width - Tui.cw * 2
                        say: line.modelData.win?.title || tail.say
                        font.bold: line.on
                        color: line.on ? Tui.inkOnAccent : Tui.fg
                    }
                    TText {
                        id: tail
                        anchors { right: parent.right; rightMargin: Tui.cw }
                        width: Math.min(implicitWidth, line.width * 0.35)
                        say: line.leaf ? AppSearch.appName(line.modelData.win.appId) : line.modelData.end
                        color: line.on ? Tui.inkOnAccent : Tui.dim
                    }
                }
            }
        }
    }
}
