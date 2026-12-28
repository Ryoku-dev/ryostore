pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The desktop in small, for the welcome and its choices: the status line in its style, and the board where it opens.
Item {
    id: root
    readonly property var look: parent?.look ?? ({})
    function value(key: string, fallback: var): var { return key in root.look ? root.look[key] : Config.getNestedValue(key, fallback) ?? fallback }
    readonly property string style: String(root.value("ansi.bar.style", "strip"))
    readonly property string place: String(root.value("ansi.board.place", "center"))
    readonly property int gap: root.style === "strip" ? 0 : Math.round(Tui.cw * 0.75)
    readonly property int line: Tui.ch + 6 + (root.style === "strip" ? 0 : Tui.cw)

    component Part: Item {
        property string words: ""
        property bool strong: false
        width: said.width + (root.style === "blocks" ? Tui.cw * 2 : 0)
        height: root.line
        TBox { anchors.fill: parent; visible: root.style === "blocks"; tight: true }
        TText { id: said; x: root.style === "blocks" ? Tui.cw : 0; y: Math.round((parent.height - height) / 2); width: implicitWidth; elide: Text.ElideNone; say: parent.words; color: parent.strong ? Tui.accent : Tui.fg; font.bold: parent.strong }
    }
    Rectangle { visible: root.style === "strip"; width: parent.width; height: root.line; color: Tui.ground }
    Rectangle { visible: root.style === "strip"; y: root.line; width: parent.width; height: 1; color: Tui.line }
    TBox { visible: root.style === "float"; tight: true; x: root.gap; y: root.gap; width: parent.width - x * 2; height: root.line }
    readonly property int side: root.style === "float" ? root.gap + Tui.cw : root.style === "blocks" ? root.gap : Tui.cw
    Part { x: root.side; y: root.gap; words: "Shima"; strong: true }
    Part { x: Math.round((parent.width - width) / 2); y: root.gap; words: "10:24" }
    Part { x: parent.width - width - root.side; y: root.gap; words: "vol 40"; visible: parent.width > Tui.cw * 30 }

    Row {
        id: board
        readonly property int free: root.height - root.line - root.gap
        readonly property bool whole: root.place === "full"
        readonly property int cols: Math.max(12, Math.floor(root.width * (whole ? 1 : 0.76) / Tui.cw / 2)) - (whole ? 1 : 0)
        readonly property int rows: Math.max(4, Math.floor(board.free * (whole ? 0.98 : 0.7) / Tui.ch))
        visible: board.free > Tui.ch * 5
        x: Math.round((root.width - width) / 2)
        y: root.line + root.gap + (root.place === "drop" || whole ? 2 : Math.round((board.free - height) / 2))
        TFrame { width: board.cols * Tui.cw; height: board.rows * Tui.ch; ground: true; focused: true; title: Translation.tr("Clock")
            TBig { id: figures; anchors.centerIn: parent; visible: parent.width > width && parent.height > height; text: "10:24" }
            TText { anchors.centerIn: parent; width: implicitWidth; visible: !figures.visible; say: "10:24"; color: Tui.accent; font.bold: true }
        }
        TFrame {
            width: board.cols * Tui.cw
            height: board.rows * Tui.ch
            ground: true
            title: Translation.tr("System")
            Repeater {
                model: [0.42, 0.7, 0.3, 0.55].slice(0, Math.max(0, board.rows - 2))
                TGauge { required property real modelData; required property int index; y: index * Tui.ch; width: parent.width; value: modelData }
            }
        }
    }
}
