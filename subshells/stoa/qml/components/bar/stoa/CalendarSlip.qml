import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The month in big condensed figures. Past days are struck off in pencil, today is ringed in red.
Item {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(400); implicitHeight: col.height + Look.px(36)
    readonly property var loc: Qt.locale()
    readonly property int first: loc.firstDayOfWeek % 7
    property date today: new Date()
    property date pick: new Date(today.getFullYear(), today.getMonth(), today.getDate())
    readonly property date month: new Date(pick.getFullYear(), pick.getMonth(), 1)
    readonly property date origin: new Date(month.getFullYear(), month.getMonth(), 1 - (month.getDay() - first + 7) % 7)
    property int way: 1
    function day(i) { return new Date(origin.getFullYear(), origin.getMonth(), origin.getDate() + i) }
    function same(a, b) { return a.toDateString() === b.toDateString() }
    function select(d) { const changed = d.getMonth() !== pick.getMonth() || d.getFullYear() !== pick.getFullYear(); root.way = d > root.pick ? 1 : -1; root.pick = d; if (changed && !Look.still) slide.restart() }
    function walk(n) { select(new Date(pick.getFullYear(), pick.getMonth(), pick.getDate() + n)) }
    function turn(n) { const last = new Date(pick.getFullYear(), pick.getMonth() + n + 1, 0).getDate(); select(new Date(pick.getFullYear(), pick.getMonth() + n, Math.min(pick.getDate(), last))) }
    function home() { select(new Date(today.getFullYear(), today.getMonth(), today.getDate())) }
    focus: true
    Component.onCompleted: forceActiveFocus()
    Keys.onLeftPressed: walk(-1)
    Keys.onRightPressed: walk(1)
    Keys.onUpPressed: walk(-7)
    Keys.onDownPressed: walk(7)
    Keys.onPressed: e => { if (e.key === Qt.Key_PageUp) turn(-1); else if (e.key === Qt.Key_PageDown) turn(1); else if (e.key === Qt.Key_Home) home(); else return; e.accepted = true }
    Roll { onRolled: by => root.turn(by) }
    Column {
        id: col
        x: Look.px(18); y: Look.px(16); width: parent.width - 2 * x; spacing: Look.px(10)
        Item {
            width: parent.width; height: Look.px(62)
            Worn { id: name; width: Math.min(parent.width * 0.62, Look.px(26) * text.length); height: parent.height; text: root.loc.standaloneMonthName(root.month.getMonth()) }
            Say { anchors { right: parent.right; top: parent.top; topMargin: -Look.px(6) } voice: "serif"; size: 34; text: root.month.getFullYear() }
            Row {
                anchors { right: parent.right; bottom: parent.bottom } spacing: Look.px(2)
                Key { implicitHeight: Look.px(26); bare: true; icon: "chevron_left"; onClicked: root.turn(-1) }
                Key { implicitHeight: Look.px(26); bare: true; text: I18n.tr("Today"); size: 10; onClicked: root.home() }
                Key { implicitHeight: Look.px(26); bare: true; icon: "chevron_right"; onClicked: root.turn(1) }
            }
        }
        Rectangle { width: parent.width; height: 1; color: Look.line }
        Row { Repeater { model: 7; Say { required property int index; width: col.width / 7; horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 9; color: Look.dim; text: root.loc.dayName((root.first + index) % 7, Locale.ShortFormat) } } }
        Item {
            width: parent.width; height: Look.px(6 * 38); clip: true
            Item {
                id: wall
                width: parent.width; height: parent.height
                SequentialAnimation { id: slide; NumberAnimation { target: wall; property: "x"; from: root.way * Look.px(90); to: 0; duration: Look.swift; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter } }
                Repeater {
                    model: 42
                    Item {
                        id: d
                        required property int index
                        readonly property date at: root.day(index)
                        readonly property bool inside: at.getMonth() === root.month.getMonth()
                        readonly property bool now: root.same(at, root.today)
                        readonly property bool chosen: root.same(at, root.pick)
                        readonly property bool gone: at < root.today && !now
                        x: (index % 7) * width; y: Math.floor(index / 7) * height; width: col.width / 7; height: Look.px(38)
                        Accessible.role: Accessible.Button; Accessible.name: at.toLocaleDateString(root.loc, Locale.LongFormat)
                        Rectangle { visible: over.containsMouse || d.chosen && !d.now; anchors.fill: parent; anchors.margins: Look.px(3); color: "transparent"; border.width: 1; border.color: d.chosen ? Look.paper : Look.line }
                        Say { anchors.centerIn: parent; voice: "gothic"; size: 25; text: d.at.getDate(); elide: Text.ElideNone; color: !d.inside ? Look.line : d.gone ? Look.dim : Look.paper }
                        Scrawl { visible: d.gone && d.inside; on: visible; kind: "strike"; anchors.centerIn: parent; width: Look.px(26); height: Look.px(8); rotation: -14; ink: Look.dim; thick: Look.px(1.6); seed: d.index; span: 200 }
                        Scrawl { visible: d.now; on: visible; anchors.centerIn: parent; width: Look.px(46); height: Look.px(36); ink: Look.red; thick: Look.px(3); hot: over.containsMouse; seed: 11 }
                        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.forceActiveFocus(); root.select(d.at) } }
                    }
                }
            }
        }
        Rectangle { width: parent.width; height: 1; color: Look.line }
        Item {
            width: parent.width; height: Look.px(58)
            readonly property int off: Math.round((root.pick - new Date(root.today.getFullYear(), root.today.getMonth(), root.today.getDate())) / 86400000)
            Moon { id: moon; width: Look.px(54); day: new Date(root.pick.getFullYear(), root.pick.getMonth(), root.pick.getDate(), 20); anchors.verticalCenter: parent.verticalCenter }
            Column {
                anchors { left: moon.right; leftMargin: Look.px(14); right: parent.right; verticalCenter: parent.verticalCenter }
                Say { width: parent.width; voice: "serif"; size: 25; text: root.pick.toLocaleDateString(root.loc, "dddd d MMMM") }
                Say { width: parent.width; voice: "micro"; size: 9.5; readonly property int off: parent.parent.off; text: off === 0 ? I18n.tr("Today") + (Ryoku.Weather.available ? ", " + Ryoku.Weather.temp + ", " + Ryoku.Weather.conditionText : "") : off > 0 ? I18n.tr("In %1 days").arg(off) : I18n.tr("%1 days ago").arg(-off) }
            }
        }
    }
}
