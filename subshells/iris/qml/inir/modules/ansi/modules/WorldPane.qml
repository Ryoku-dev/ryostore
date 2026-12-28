pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

Pane {
    id: root
    wants: Math.max(3, root.cities.length)
    // With room for it each city tells its time in figures.
    readonly property bool tall: root.cols >= 30 && root.cities.length > 0 && root.rows >= root.cities.length * 5 - 1
    readonly property var cities: WorldClock.timezones
    readonly property string home: Qt.locale().toString(DateTime.clock.date, "HH:mm")
    readonly property bool named: Boolean(root.pick("showNames", true))
    readonly property bool far: Boolean(root.pick("showOffsets", true))
    readonly property int tailCols: root.far && root.cols >= 24 ? 13 : 6
    Component.onCompleted: root.ask(root.cities)
    onCitiesChanged: { const before = root.held; root.ask(root.cities); before.forEach(zone => WorldClock.release(zone)) }
    Component.onDestruction: root.held.forEach(zone => WorldClock.release(zone))
    property var held: []
    function ask(zones: var): void { root.held = Array.from(zones); root.held.forEach(zone => WorldClock.want(zone)) }
    drawing: "globe"
    empty: root.cities.length === 0 ? Translation.tr("No cities yet") : ""
    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        Repeater {
            model: Array.from(root.cities).slice(0, root.rows)
            Item {
                id: city
                required property string modelData
                readonly property var offset: WorldClock.offsetOf(modelData)
                readonly property date there: {
                    const now = DateTime.clock.date
                    return typeof city.offset === "number" ? new Date(now.getTime() + (now.getTimezoneOffset() + city.offset) * 60000) : now
                }
                readonly property bool day: city.there.getHours() >= 6 && city.there.getHours() < 19
                width: root.width
                height: root.tall ? Tui.ch * 5 : Tui.ch
                TText { say: city.day ? "*" : "("; color: city.day ? Tui.yellow : Tui.blue; font.bold: true }
                // Hours from here.
                readonly property real away: typeof city.offset === "number" ? (city.offset + DateTime.clock.date.getTimezoneOffset()) / 60 : 0
                TText { id: place; x: Tui.cw * 2; visible: root.named; width: Math.min(14, root.cols - 2 - root.tailCols) * Tui.cw; say: WorldClock.labelFor(city.modelData).replace(/\s*\(.*\)$/, "") }
                TText { visible: root.tailCols > 6; x: root.tall ? Tui.cw * 2 : parent.width - Tui.cw * 7 - width; y: root.tall ? Tui.ch : 0; say: city.away === 0 ? "=" : (city.away > 0 ? "+" : "") + Math.round(city.away * 10) / 10 + "h"; color: Tui.dim }
                TBig { visible: root.tall; anchors.right: parent.right; y: Math.round(Tui.ch * 0.5); text: hour.say; tone: city.day ? Tui.fg : Tui.soft }
                TGauge { x: root.tall ? 0 : root.named ? place.x + place.width + Tui.cw : Tui.cw * 2; width: Math.max(0, root.cols - Tui.cols(x) - (root.tall ? 20 : root.tailCols + 1)) * Tui.cw; visible: width >= Tui.cw * 4; value: (city.there.getHours() * 60 + city.there.getMinutes()) / 1440; tone: city.day ? Tui.yellow : Tui.blue; end: tone; y: root.tall ? Tui.ch * 2 : 0 }
                TText { id: hour; visible: !root.tall; anchors.right: parent.right; say: typeof city.offset === "number" ? Qt.locale().toString(city.there, "HH:mm") : "--:--"; font.bold: true }
            }
        }
    }
}
