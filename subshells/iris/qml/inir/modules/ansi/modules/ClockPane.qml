pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// The time: in tall figures, in binary, or as three levels that fill up.
Pane {
    id: root
    readonly property string own: String(root.pick("ansi.clock", "auto"))
    readonly property string look: Tui.clocks.includes(root.own) ? root.own : Tui.clock
    readonly property bool seconds: root.widget ? Boolean(root.pick("ansi.seconds", false)) : Boolean(Tui.opt("clockSeconds", false))
    SystemClock { id: ticking; precision: SystemClock.Seconds; enabled: root.seconds && root.live && root.visible }
    readonly property date now: root.seconds ? ticking.date : DateTime.clock.date
    readonly property string written: Qt.locale().toString(root.now, String(Config.options?.time?.format ?? "hh:mm").replace(/:ss/, ""))
    readonly property string hour: root.written.replace(/\s*[AaPp]\.?\s*[Mm]\.?$/, "").trim()
    readonly property string period: root.written.slice(root.hour.length).trim()
    readonly property string figures: root.hour + (root.seconds ? ":" + String(root.now.getSeconds()).padStart(2, "0") : "")
    readonly property int week: {
        const d = new Date(Date.UTC(root.now.getFullYear(), root.now.getMonth(), root.now.getDate()))
        d.setUTCDate(d.getUTCDate() + 4 - (d.getUTCDay() || 7))
        return Math.ceil(((d - new Date(Date.UTC(d.getUTCFullYear(), 0, 1))) / 86400000 + 1) / 7)
    }
    readonly property bool dated: Boolean(root.pick("ansi.date", true)) && root.rows >= 5
    readonly property int below: root.dated ? (root.rows >= 9 ? 3 : 2) : 0
    readonly property string day: Translation.locale.toString(root.now, root.cols < 24 ? "ddd d MMM" : "dddd d MMMM")
    status: Tui.say(Translation.tr("Week %1")).arg(root.week)

    Column {
        anchors.centerIn: parent
        spacing: root.below > 2 ? Tui.ch : Math.round(Tui.ch / 2)
        Loader {
            id: face
            anchors.horizontalCenter: parent.horizontalCenter
            sourceComponent: root.look === "binary" ? binary : root.look === "bars" ? bars : digits
        }
        Column {
            visible: root.dated
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.width
            TText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                label: true
                say: root.day + (root.period.length > 0 ? " " + root.period : "")
            }
            // The day so far.
            TGauge {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(root.cols, Math.round(face.width / Tui.cw)) * Tui.cw
                value: (root.now.getHours() * 60 + root.now.getMinutes()) / 1440
                visible: root.rows >= 9 && root.look !== "bars"
            }
        }
    }
    Component {
        id: digits
        TBig {
            id: figure
            text: root.figures
            size: figure.fit(root.width, root.height - root.below * Tui.ch)
        }
    }
    // Each figure from its eight down to its one, lit where it counts.
    Component {
        id: binary
        Row {
            id: bits
            readonly property var numbers: [root.now.getHours(), root.now.getMinutes()].concat(root.seconds ? [root.now.getSeconds()] : [])
            readonly property int across: bits.numbers.length * 5 - 1
            readonly property int dot: Math.max(1, Math.min(Math.floor(root.cols / bits.across), Math.floor((root.rows - root.below) * 2 / 9)))
            readonly property int side: Tui.cw * bits.dot * 2 - Math.round(Tui.cw / 2)
            spacing: Tui.cw * bits.dot
            Repeater {
                model: bits.numbers
                Row {
                    id: pair
                    required property int modelData
                    spacing: Math.round(Tui.cw / 2)
                    Repeater {
                        model: [Math.floor(pair.modelData / 10), pair.modelData % 10]
                        Column {
                            id: figure
                            required property int modelData
                            spacing: Math.round(Tui.cw / 2)
                            Repeater {
                                model: [8, 4, 2, 1]
                                Rectangle {
                                    required property int modelData
                                    width: bits.side
                                    height: Math.min(bits.side, Math.floor((root.height - root.below * Tui.ch) / 4) - figure.spacing)
                                    color: (figure.modelData & modelData) ? Tui.accent : Tui.track
                                }
                            }
                        }
                    }
                }
            }
            Accessible.role: Accessible.StaticText
            Accessible.name: root.figures
        }
    }
    Component {
        id: bars
        Column {
            id: levels
            width: root.width
            spacing: root.rows - root.below >= 6 ? Math.round(Tui.ch / 2) : 0
            Repeater {
                model: [{ name: "h", value: root.now.getHours(), of: 24 }, { name: "m", value: root.now.getMinutes(), of: 60 }]
                    .concat(root.seconds ? [{ name: "s", value: root.now.getSeconds(), of: 60 }] : [])
                Item {
                    id: level
                    required property var modelData
                    width: levels.width
                    height: Tui.ch
                    TText { say: level.modelData.name; color: Tui.dim }
                    TGauge { x: Tui.cw * 2; width: Math.max(4, root.cols - 5) * Tui.cw; value: level.modelData.value / level.modelData.of }
                    TText { anchors.right: parent.right; say: String(level.modelData.value).padStart(2, "0"); font.bold: true; color: Tui.accent }
                }
            }
            Accessible.role: Accessible.StaticText
            Accessible.name: root.figures
        }
    }
}
