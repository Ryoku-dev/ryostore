pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.ansi.style
import inir.modules.ansi.bar

// Arranging the desktop under ANSi: it steps back into a pane of its own, over the wallpaper written in letters. Loaded
// three times by the shared Background: `under` is what it steps back onto, `over` its line and its title, and `inside`
// the status lines where they will stand, drawn as they are.
Item {
    id: root

    property string side: "under"
    property string output: ""
    property var room: null
    property var card: ({ x: 0, y: 0, s: 1, p: 0 })
    property bool waiting: false
    property string still: ""
    readonly property bool ready: root.side !== "under" || (under.item?.ready ?? false)
    readonly property real p: Tui.clamp(root.card.p, 0, 1)

    Loader {
        id: under
        anchors.fill: parent
        active: root.side === "under"
        sourceComponent: Item {
            readonly property bool ready: letters.ready || letters.failed || root.still.length === 0
            opacity: Math.min(1, root.p * 1.6)
            Rectangle { anchors.fill: parent; color: Tui.bg }
            TPicture {
                id: letters
                anchors.fill: parent
                source: root.still
                kind: "letters"
                answers: false
                opacity: Tui.dark ? 0.3 : 0.36
            }
        }
    }

    // The desktop's picture is brought down to the card's own pixels when it has a mask; its corners stay square.
    readonly property Item cardMask: root.side === "over" ? mask : null
    readonly property real cardCorner: 0
    readonly property bool cardCut: false
    Rectangle { id: mask; visible: false; width: root.width; height: root.height }

    Loader {
        active: root.side === "over"
        opacity: root.p
        x: Math.round(root.card.x) - Tui.cw
        y: Math.round(root.card.y) - Tui.ch
        width: Math.round(root.width * root.card.s) + Tui.cw * 2
        height: Math.round(root.height * root.card.s) + Tui.ch * 2
        sourceComponent: TFrame {
            kind: Tui.frame === "none" ? "light" : Tui.frame
            title: Translation.tr("Desktop")
            status: root.output
        }
    }

    // Where the lines will stand, lit while what is in hand lines up with one.
    readonly property var lit: {
        const out = {}
        if (root.side !== "inside" || DesktopArrange.dragOutput !== root.output || DesktopArrange.phase === "idle") return out
        for (const line of DesktopArrange.slots) for (const id of (line?.ids ?? [])) out[id] = true
        for (const id in DesktopArrange.matched) out[id] = true
        return out
    }
    Repeater {
        model: root.side === "inside" ? ["top", "bottom"].filter(edge => AnsiBars.stands(edge, root.output)) : []
        BarSheet {
            id: line
            required property string modelData
            y: line.modelData === "top" ? 0 : root.height - height
            width: root.width
            edge: line.modelData
            output: root.output
            screen: Quickshell.screens.find(screen => screen.name === root.output) ?? null
            Rectangle { anchors.fill: parent; visible: Boolean(root.lit["@" + line.modelData]); color: Qt.alpha(Tui.accent, 0.25) }
        }
    }
}
