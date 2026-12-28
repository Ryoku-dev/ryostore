pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.ansi.style
import "Skies.js" as Skies

Pane {
    id: root
    readonly property var now: Weather.data
    readonly property bool known: Weather.enabled && !String(root.now?.temp ?? "--").startsWith("--")
    readonly property string temp: String(root.now?.temp ?? "").replace(/[CF]$/, "")
    readonly property var sky: Skies.of(root.now?.wCode, Weather.isNightNow())
    readonly property var hours: Array.from(root.now?.hourly ?? [])
    readonly property var days: Array.from(root.now?.forecast ?? [])
    readonly property bool wide: root.cols >= 30
    readonly property bool narrow: root.cols < 26
    wants: root.known ? 6 + Math.min(7, root.days.length) : 5
    // How warm a degree is, as a colour.
    readonly property bool fahrenheit: /F$/.test(String(root.now?.temp ?? ""))
    function warmth(degrees: real): color {
        if (!Tui.heat) return Tui.accent
        const c = root.fahrenheit ? (degrees - 32) / 1.8 : degrees
        const steps = [[-5, Tui.blue], [8, Tui.cyan], [18, Tui.green], [26, Tui.yellow], [35, Tui.red]]
        const at = steps.findIndex(step => c < step[0])
        if (at <= 0) return at === 0 ? Tui.blue : Tui.red
        const share = (c - steps[at - 1][0]) / (steps[at][0] - steps[at - 1][0])
        return ColorUtils.mix(steps[at][1], steps[at - 1][1], share)
    }
    status: Boolean(root.pick("hideLocation", false)) ? "" : Weather.visibleCity
    rawStatus: true
    drawing: "cloud"
    empty: !Weather.enabled ? Translation.tr("Weather is off") : !root.known ? Translation.tr("No weather yet") : ""
    hints: "r " + Translation.tr("Refresh")
    function key(event: var): bool {
        if (event.key !== Qt.Key_R) return false
        Weather.forceRefresh()
        return true
    }

    Column {
        anchors.fill: parent
        visible: root.known
        Row {
            spacing: Tui.cw * 2
            // The sky, as a terminal draws it.
            Column {
                visible: root.wide
                Repeater {
                    model: root.sky.art
                    TText { required property string modelData; width: Tui.cw * 13; say: modelData; color: Tui.hues[root.sky.hue]; elide: Text.ElideNone }
                }
            }
            Column {
                spacing: 0
                TBig { text: root.temp.replace("°", "") + "°"; size: 1; visible: root.rows >= 5 }
                TText { visible: root.rows < 5; say: root.temp; color: Tui.accent; font.bold: true }
                Item { width: 1; height: root.rows >= 5 ? Tui.ch * 3 - Math.round(Tui.ch / 2) * 5 : 0 }
                TText { width: root.width - (root.wide ? Tui.cw * 15 : 0); label: true; say: Weather.describeWeather(root.now?.wCode, Weather.isNightNow()) }
                TText {
                    width: root.width - (root.wide ? Tui.cw * 15 : 0)
                    say: {
                        const feels = Tui.say(Translation.tr("Feels %1")).arg(String(root.now?.tempFeelsLike ?? "--").replace(/[CF]$/, ""))
                        const both = feels + "  " + Tui.say(Weather.rainLabel)
                        return !root.narrow && both.length <= root.cols - (root.wide ? 15 : 0) ? both : feels
                    }
                    color: Tui.dim
                }
                TText { visible: root.narrow && root.rows >= 6; width: root.width; label: true; say: Weather.rainLabel; color: Tui.dim }
            }
        }
        // With one row left, the days to come in a line.
        Item { width: 1; height: Tui.ch; visible: root.rows === 7 && root.wide }
        Row {
            visible: root.rows > 5 && root.rows < 9 && root.wide
            spacing: Tui.cw * 3
            Repeater {
                model: parent.visible ? root.days.slice(1, 1 + Math.max(1, Math.floor((root.cols + 3) / 13))) : []
                Row {
                    id: next
                    required property var modelData
                    spacing: Tui.cw
                    TText { label: true; say: String(next.modelData.dayName ?? ""); color: Tui.dim }
                    TText { say: Math.round(Number(next.modelData.hiVal)) + "°"; color: root.warmth(Number(next.modelData.hiVal)) }
                    TText { say: Math.round(Number(next.modelData.loVal)) + "°"; color: Tui.dim }
                }
            }
        }
        Item { width: 1; height: Tui.ch; visible: root.rows >= 9 }
        Repeater {
            model: root.rows >= 9 ? root.days.slice(0, Math.min(7, root.rows - (root.narrow ? 7 : 6))) : []
            Item {
                id: day
                required property var modelData
                required property int index
                readonly property var span: root.days.slice(0, 7)
                readonly property real low: Math.min(...day.span.map(d => Number(d.loVal)))
                readonly property real high: Math.max(...day.span.map(d => Number(d.hiVal)))
                readonly property real reach: Math.max(1, day.high - day.low)
                width: root.width
                height: Tui.ch
                TText { width: Tui.cw * 5; label: true; say: day.index === 0 ? Translation.tr("Today") : String(day.modelData.dayName ?? ""); color: day.index === 0 ? Tui.accent : Tui.fg }
                TText { x: Tui.cw * 6; width: Tui.cw * 4; horizontalAlignment: Text.AlignRight; say: String(day.modelData.lo ?? "").replace(/[CF]$/, ""); color: Tui.dim }
                Item {
                    id: lane
                    x: Tui.cw * 11
                    width: Math.max(0, root.cols - 16) * Tui.cw
                    height: Tui.ch
                    Rectangle { y: Math.round(Tui.ch / 2); width: parent.width; height: 1; color: Tui.track }
                    Rectangle {
                        x: Math.round((Number(day.modelData.loVal) - day.low) / day.reach * lane.width)
                        width: Math.max(Tui.cw, Math.round((Number(day.modelData.hiVal) - Number(day.modelData.loVal)) / day.reach * lane.width))
                        y: Math.round(Tui.ch * 0.34)
                        height: Math.round(Tui.ch * 0.34)
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: root.warmth(Number(day.modelData.loVal)) }
                            GradientStop { position: 1; color: root.warmth(Number(day.modelData.hiVal)) }
                        }
                    }
                }
                TText { x: root.width - Tui.cw * 4; width: Tui.cw * 4; say: String(day.modelData.hi ?? "").replace(/[CF]$/, "") }
            }
        }
        // Rows to spare say the rest of the day.
        Item { width: 1; height: Tui.ch; visible: more.visible }
        Grid {
            id: more
            visible: root.wide && root.rows >= 10 + Math.min(7, root.days.length)
            columns: 2
            Repeater {
                model: more.visible ? [[Translation.tr("Humidity"), root.now.humidity], [Translation.tr("Wind"), root.now.wind], [Translation.tr("Sunrise"), root.now.sunrise], [Translation.tr("Sunset"), root.now.sunset]] : []
                Item {
                    id: fact
                    required property var modelData
                    required property int index
                    width: Math.floor(root.cols / 2) * Tui.cw
                    height: Tui.ch
                    TText { label: true; say: fact.modelData[0]; color: Tui.dim }
                    TText { x: parent.width - width - (fact.index % 2 === 0 ? Tui.cw * 2 : 0); say: String(fact.modelData[1] ?? "--") }
                }
            }
        }
    }
}
