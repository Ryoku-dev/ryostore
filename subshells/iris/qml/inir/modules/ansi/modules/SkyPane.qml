pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// The sun on its way over the day, and tonight's moon.
Pane {
    id: root
    readonly property bool known: /\d/.test(String(Weather.data?.sunrise ?? ""))
    readonly property real gone: Weather.sunProgress
    readonly property bool up: root.gone > 0 && root.gone < 1
    readonly property bool both: root.cols >= 40
    readonly property int arcCols: root.both ? Math.min(root.cols - 20, 60) : root.cols
    readonly property int arcRows: Math.max(3, Math.min(9, root.rows - 4))
    status: root.known ? Translation.tr("%1 of light").arg(root.length) : ""
    function minutes(time: string): int {
        const found = /(\d+):(\d+)\s*([AP]M)?/i.exec(time)
        return !found ? 0 : (Number(found[1]) % (found[3] ? 12 : 24) + (/pm/i.test(found[3] ?? "") ? 12 : 0)) * 60 + Number(found[2])
    }
    readonly property string length: {
        const span = root.minutes(String(Weather.data?.sunset ?? "")) - root.minutes(String(Weather.data?.sunrise ?? ""))
        return Math.floor(span / 60) + "h " + String(span % 60).padStart(2, "0")
    }
    Item {
        id: arc
        visible: root.known
        width: root.arcCols * Tui.cw
        height: (root.arcRows + 3) * Tui.ch
        readonly property int floor: root.arcRows * Tui.ch
        function at(share: real): point { return Qt.point(Math.round(share * (root.arcCols - 1)) * Tui.cw, Math.round((1 - Math.sin(share * Math.PI)) * (arc.floor - Tui.ch) * 2 / Tui.ch) * Tui.ch / 2) }
        Repeater {
            model: Math.floor(root.arcCols / 2)
            Rectangle {
                required property int index
                readonly property real share: (index + 0.5) / Math.floor(root.arcCols / 2)
                readonly property point spot: arc.at(share)
                x: spot.x + Math.round(Tui.cw / 4)
                y: spot.y + Math.round(Tui.ch / 4)
                width: Math.round(Tui.cw / 2)
                height: width
                color: share <= root.gone ? Tui.yellow : Tui.line
            }
        }
        Rectangle { y: arc.floor + Math.round(Tui.ch / 2); width: parent.width; height: 1; color: Tui.line }
        Rectangle {
            visible: root.up
            readonly property point spot: arc.at(root.gone)
            x: spot.x - Tui.cw
            y: spot.y
            width: Tui.cw * 3
            height: Tui.ch
            color: Tui.yellow
            TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; say: "*"; color: Tui.inkOn(Tui.yellow); font.bold: true }
        }
        TText { y: (root.arcRows + 1) * Tui.ch; say: String(Weather.data?.sunrise ?? ""); color: Tui.soft }
        TText { y: (root.arcRows + 1) * Tui.ch; width: parent.width; horizontalAlignment: Text.AlignRight; say: String(Weather.data?.sunset ?? ""); color: Tui.soft }
    }
    TEmpty { anchors.centerIn: arc; visible: !root.known; cols: Tui.cols(arc.width); rows: root.rows; say: Translation.tr("No weather yet"); drawing: "cloud" }
    Column {
        visible: root.both || !root.known
        x: root.width - width
        width: Tui.cw * 16
        TScene { width: Tui.cw * 16; height: Tui.ch * Math.min(7, Math.max(4, root.rows - 3)); scene: "moon"; running: false; at: Weather.moonAge / 29.530588853; ink: Tui.fg }
        TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; label: true; say: Weather.moonPhaseName }
        TText { width: parent.width; horizontalAlignment: Text.AlignHCenter; say: Math.round(Weather.moonIllumination * 100) + "%"; color: Tui.dim }
    }
}
