import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The month as a wall of small screens under a folder tab, today lit, with the weather at the foot.
Item {
    id: root
    property var extra: null
    signal closeAsked()
    implicitWidth: Look.px(420)
    implicitHeight: body.y + body.height

    readonly property var loc: Qt.locale()
    readonly property int first: loc.firstDayOfWeek % 7
    property date today: new Date()
    property date pick: new Date(today.getFullYear(), today.getMonth(), today.getDate())
    readonly property date month: new Date(pick.getFullYear(), pick.getMonth(), 1)
    readonly property date origin: new Date(month.getFullYear(), month.getMonth(), 1 - (month.getDay() - first + 7) % 7)
    property int way: 1

    function day(i) { return new Date(origin.getFullYear(), origin.getMonth(), origin.getDate() + i) }
    function same(a, b) { return a.getDate() === b.getDate() && a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear() }
    function week(d) {
        const t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
        t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
        return Math.ceil(((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7);
    }
    function walk(n) { select(new Date(pick.getFullYear(), pick.getMonth(), pick.getDate() + n)) }
    function turn(n) {
        const last = new Date(pick.getFullYear(), pick.getMonth() + n + 1, 0).getDate();
        select(new Date(pick.getFullYear(), pick.getMonth() + n, Math.min(pick.getDate(), last)));
    }
    function select(d) {
        const changed = d.getMonth() !== pick.getMonth() || d.getFullYear() !== pick.getFullYear();
        root.way = d > root.pick ? 1 : -1;
        root.pick = d;
        if (changed) slide.restart();
    }

    focus: true
    Component.onCompleted: forceActiveFocus()
    Keys.onLeftPressed: walk(-1)
    Keys.onRightPressed: walk(1)
    Keys.onUpPressed: walk(-7)
    Keys.onDownPressed: walk(7)
    Keys.onPressed: e => {
        if (e.key === Qt.Key_PageUp) turn(-1);
        else if (e.key === Qt.Key_PageDown) turn(1);
        else if (e.key === Qt.Key_Home) select(new Date(today.getFullYear(), today.getMonth(), today.getDate()));
        else return;
        e.accepted = true;
    }
    WheelHandler { acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad; onWheel: e => root.turn(e.angleDelta.y > 0 ? -1 : 1) }

    // ---- the folder tabs
    Row {
        x: Look.px(26); spacing: Look.px(5)
        Repeater {
            model: [root.loc.standaloneMonthName(root.month.getMonth()), String(root.month.getFullYear())]
            Item {
                id: tab
                required property string modelData
                required property int index
                width: label.implicitWidth + Look.px(40); height: Look.px(44)
                anchors.bottom: parent?.bottom
                Rectangle { width: parent.width; height: Look.px(60); y: tab.index ? Look.px(5) : 0; radius: Look.px(15); color: tab.index ? Look.rim : Look.voltA }
                Say { id: label; anchors.horizontalCenter: parent.horizontalCenter; y: (tab.index ? Look.px(5) : 0) + Look.px(7); voice: "act"; size: tab.index ? 16 : 20; text: tab.modelData; color: tab.index ? Look.paper : Look.onVolt }
            }
        }
    }
    Rectangle {
        anchors { fill: nav; margins: -Look.px(4) }
        radius: height / 2; color: Look.ink; border { width: 1.5; color: Look.hair }
    }
    Row {
        id: nav
        anchors { right: parent.right; rightMargin: Look.px(18); bottom: body.top; bottomMargin: Look.px(6) }
        spacing: Look.px(6)
        Dial { size: 32; icon: "chevron_left"; tip: I18n.tr("Previous month"); onClicked: root.turn(-1) }
        Dial { size: 32; icon: "today"; tip: I18n.tr("Today"); onClicked: root.select(new Date(root.today.getFullYear(), root.today.getMonth(), root.today.getDate())) }
        Dial { size: 32; icon: "chevron_right"; tip: I18n.tr("Next month"); onClicked: root.turn(1) }
    }

    Housing {
        id: body
        y: Look.px(40); width: parent.width
        height: stack.height + Look.px(34)
        radius: Look.px(28)

        Column {
            id: stack
            x: Look.px(10); y: Look.px(9); width: parent.width - x * 2
            spacing: Look.px(8)
            readonly property real side: Look.px(24)
            readonly property real cell: (width - side) / 7

            Row {
                x: stack.side
                Repeater {
                    model: 7
                    Say { required property int index; width: stack.cell; horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 12; text: root.loc.dayName((root.first + index) % 7, Locale.ShortFormat) }
                }
            }
            Item {
                width: parent.width; height: Look.px(6 * 40); clip: true
                Item {
                    id: wall
                    width: parent.width; height: parent.height
                    ParallelAnimation {
                        id: slide
                        NumberAnimation { target: wall; property: "x"; from: root.way * Look.px(70); to: 0; duration: Look.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Look.enter }
                        NumberAnimation { target: wall; property: "opacity"; from: 0; to: 1; duration: Look.quick }
                    }
                    Repeater {
                        model: 6
                        Say { required property int index; y: index * Look.px(40); width: stack.side - Look.px(4); height: Look.px(40); horizontalAlignment: Text.AlignHCenter; voice: "digits"; size: 11; color: Look.mute; text: root.week(root.day(index * 7 + 3)) }
                    }
                    Repeater {
                        model: 42
                        Item {
                            id: tv
                            required property int index
                            readonly property date d: root.day(index)
                            readonly property bool inMonth: d.getMonth() === root.month.getMonth()
                            readonly property bool now: root.same(d, root.today)
                            readonly property bool chosen: root.same(d, root.pick)
                            x: stack.side + (index % 7) * stack.cell; y: Math.floor(index / 7) * Look.px(40)
                            width: stack.cell; height: Look.px(40)
                            Accessible.role: Accessible.Button; Accessible.name: d.toLocaleDateString(root.loc, Locale.LongFormat)
                            Rectangle {
                                anchors.fill: parent; anchors.margins: Look.px(2)
                                radius: Look.px(11)
                                color: tv.chosen ? Look.voltA : over.containsMouse ? Look.rimHi : tv.inMonth ? Look.rim : Look.panel
                                Rectangle {
                                    anchors.fill: parent; anchors.margins: Look.px(3)
                                    radius: Look.px(8)
                                    color: tv.now ? Look.voltA : tv.inMonth ? Look.void_ : Look.ink
                                    Pattern { visible: tv.now; kind: "hatch"; anchors.fill: parent; anchors.margins: Look.px(3); strength: 0.14 }
                                }
                                Say {
                                    anchors.centerIn: parent; voice: "act"; size: 14; text: tv.d.getDate()
                                    color: tv.now ? Look.onVolt : !tv.inMonth ? Look.mute : tv.d.getDay() === 0 || tv.d.getDay() === 6 ? Look.steel : Look.paper
                                }
                            }
                            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.forceActiveFocus(); root.select(tv.d) } }
                        }
                    }
                }
            }
            Say {
                width: parent.width; horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 12
                readonly property int off: Math.round((root.pick - new Date(root.today.getFullYear(), root.today.getMonth(), root.today.getDate())) / 86400000)
                text: root.pick.toLocaleDateString(root.loc, "dddd d MMMM") + "  /  " + (off === 0 ? I18n.tr("Today") : off > 0 ? I18n.tr("In %1 days").arg(off) : I18n.tr("%1 days ago").arg(-off))
            }

            // ---- the weather
            Row {
                width: parent.width; spacing: Look.px(6)
                visible: Ryoku.Weather.available
                Capsule {
                    width: parent.width - days.width - parent.spacing; height: Look.px(70); radius: Look.px(22); dotted: true
                    Icon { id: sky; x: Look.px(14); anchors.verticalCenter: parent.verticalCenter; size: 30; name: Ryoku.WeatherFormat.symbolFor(Ryoku.Weather.current?.code ?? 3, Ryoku.Weather.isDay) }
                    Column {
                        anchors { left: sky.right; leftMargin: Look.px(10); right: parent.right; rightMargin: Look.px(10); verticalCenter: parent.verticalCenter }
                        spacing: -Look.px(3)
                        Say { width: parent.width; voice: "stamp"; size: 24; text: Ryoku.Weather.temp }
                        Say { width: parent.width; size: 11; color: Look.steel; text: Ryoku.Weather.conditionText }
                        Say { width: parent.width; voice: "micro"; size: 10; text: Ryoku.Weather.city }
                    }
                }
                Row {
                    id: days
                    spacing: Look.px(4)
                    Repeater {
                        model: Ryoku.Weather.daily.slice(0, 3)
                        Rectangle {
                            required property var modelData
                            width: Look.px(50); height: Look.px(70); radius: Look.px(14); color: Look.void_
                            border.width: Look.px(2); border.color: Look.rim
                            Column {
                                anchors.centerIn: parent; width: parent.width - Look.px(8)
                                Say { width: parent.width; horizontalAlignment: Text.AlignHCenter; voice: "micro"; size: 10; text: modelData.day }
                                Icon { width: parent.width; size: 20; name: Ryoku.WeatherFormat.symbolFor(modelData.code, true) }
                                Say { width: parent.width; horizontalAlignment: Text.AlignHCenter; size: 11; text: modelData.high }
                                Say { width: parent.width; horizontalAlignment: Text.AlignHCenter; size: 10; color: Look.mute; text: modelData.low }
                            }
                        }
                    }
                }
            }
        }
    }
}
