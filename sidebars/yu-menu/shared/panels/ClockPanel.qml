import QtQuick
import "../parts"
import "../lib/format.js" as Format
import "../lib/system.js" as System
import "../lib/calendar.js" as Calendar
import "../lib/draw.js" as Draw

// The calendar: any month with Ryoku's events and holidays, the chosen day, the
// next holiday, how far the year is and the next days' weather.
PanelBody {
    id: root

    objectName: "panel-clock"
    title: root.look.tr("Calendar")
    meta: root.backend.now.toLocaleDateString(root.look.locale,
        root.look.tr("dddd, MMMM d")).replace(/-feira/i, "")
    width: 804
    spacing: 12

    readonly property bool weather: root.desk.options.weather && root.backend.weatherAvailable
    readonly property int firstDay: root.look.locale.firstDayOfWeek % 7
    readonly property string today: Calendar.key(root.backend.now)
    // the month asked for, in months from this one
    property int offset: 0
    // the month drawn: it changes halfway through the transition
    property int shownOffset: 0
    readonly property var shown: Calendar.month(root.backend.now.getFullYear(),
        root.backend.now.getMonth(), root.shownOffset)
    readonly property var weeks: Calendar.weeks(root.shown.getFullYear(), root.shown.getMonth(), root.firstDay)
    property string selected: root.today
    readonly property var chosenDate: Calendar.fromKey(root.selected)
    readonly property var chosenEvents: {
        root.backend.events;
        return root.backend.eventsOn(root.selected);
    }
    readonly property var chosenHolidays: root.backend.holidays[root.selected] || []
    readonly property var upcoming: Calendar.nextHoliday(root.backend.holidays, root.today)
    readonly property var inMonth: Calendar.monthHolidays(root.backend.holidays,
        root.shown.getFullYear(), root.shown.getMonth())
    readonly property var year: Calendar.yearProgress(root.backend.now)

    function capital(s) { return s.charAt(0).toUpperCase() + s.slice(1); }
    function longDay(date, pattern) {
        return date.toLocaleDateString(root.look.locale, root.look.tr(pattern)).replace(/-feira/i, "");
    }

    // ── motion ──────────────────────────────────────────────────────────
    readonly property bool calm: root.look.enterMs === 0
    // opening: weeks arrive, today is marked, the year fills
    property real opened: root.calm ? 1 : 0
    NumberAnimation on opened { running: !root.calm; from: 0; to: 1; duration: 900 }
    // a month change, 0 to 1 and back to rest at 0
    property real turn: 0
    function show(next) {
        const target = Math.max(-1200, Math.min(1200, next));
        if (target === root.offset)
            return;
        root.offset = target;
        if (root.calm) {
            root.shownOffset = target;
        } else if (!turning.running) {
            turning.restart();
        } else if (turnSwap.passed) {
            root.shownOffset = target;
        }
    }
    function goToday() {
        root.selected = root.today;
        root.show(0);
    }
    // each style turns the page in its own tempo: a hard sweep, a light that
    // cuts, ink that settles
    readonly property int turnMs: root.look.brutal ? 280 : root.look.galdr ? 360 : 560
    SequentialAnimation {
        id: turning
        PropertyAction { target: turnSwap; property: "passed"; value: false }
        NumberAnimation {
            target: root; property: "turn"; from: 0; to: 0.5; duration: root.turnMs * 0.47
            easing.type: root.look.ink ? Easing.InSine : root.look.brutal ? Easing.InQuart : Easing.InCubic
        }
        PropertyAction { target: turnSwap; property: "passed"; value: true }
        ScriptAction { script: root.shownOffset = root.offset }
        NumberAnimation {
            target: root; property: "turn"; from: 0.5; to: 1; duration: root.turnMs * 0.53
            easing.type: root.look.ink ? Easing.OutSine : root.look.brutal ? Easing.OutQuart : Easing.OutCubic
        }
        PropertyAction { target: root; property: "turn"; value: 0 }
    }
    QtObject { id: turnSwap; property bool passed: false }

    onShownChanged: root.backend.wantHolidays(root.years())
    Component.onCompleted: root.backend.wantHolidays(root.years())
    // the years on screen and this one, for the next holiday
    function years() {
        const list = [root.backend.now.getFullYear(), root.backend.now.getFullYear() + 1];
        [root.shown.getFullYear(), root.shown.getFullYear() + (root.shown.getMonth() === 11 ? 1 : 0),
            root.shown.getFullYear() - (root.shown.getMonth() === 0 ? 1 : 0)]
            .forEach(y => { if (list.indexOf(y) < 0) list.push(y); });
        return list;
    }

    // ── keys ────────────────────────────────────────────────────────────
    function handleKey(event) {
        switch (event.key) {
        case Qt.Key_Left: root.show(root.offset - 1); return true;
        case Qt.Key_Right: root.show(root.offset + 1); return true;
        case Qt.Key_Home: root.goToday(); return true;
        }
        return false;
    }
    function cancel() {
        if (!entry.activeFocus)
            return false;
        entry.text = "";
        entry.focus = false;
        root.desk.forceActiveFocus();
        return true;
    }
    function addEntry() {
        if (root.backend.addEvent(root.selected, entry.text))
            entry.text = "";
    }

    component NavButton: Button {
        height: 30
        look: root.look
    }

    Row {
        spacing: 38

        // ── left: time, month, year ─────────────────────────────────────
        Column {
            width: 414
            spacing: 12

            Row {
                spacing: 22
                Title {
                    id: time
                    look: root.look
                    text: root.backend.now.toLocaleTimeString(root.look.locale,
                        root.backend.is24h ? "HH:mm" : "h:mm AP")
                    font.pixelSize: root.look.galdr ? 58 : 48
                }
                Column {
                    anchors.verticalCenter: time.verticalCenter
                    spacing: 4
                    Meta {
                        look: root.look
                        label: root.backend.now.toLocaleDateString(root.look.locale, "dddd").replace(/-feira/i, "")
                        color: root.look.text
                        font.pixelSize: 11
                    }
                    Meta { look: root.look; label: root.longDay(root.backend.now, "MMMM d, yyyy") }
                }
            }

            Item {
                width: parent.width
                height: 30
                Title {
                    objectName: "monthName"
                    anchors.verticalCenter: parent.verticalCenter
                    look: root.look
                    readonly property string name: root.capital(root.shown.toLocaleDateString(root.look.locale, "MMMM"))
                        + (root.shown.getFullYear() !== root.backend.now.getFullYear() ? " " + root.shown.getFullYear() : "")
                    text: root.look.brutal ? name : root.look.caps(name)
                    font.pixelSize: root.look.galdr ? 25 : root.look.ink ? 18 : 21
                    font.letterSpacing: root.look.ink ? 3 : 0
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    NavButton { objectName: "monthPrevious"; width: 34; label: "‹"; onClicked: root.show(root.offset - 1) }
                    NavButton { objectName: "monthToday"; width: 70; label: root.look.tr("Today"); onClicked: root.goToday() }
                    NavButton { objectName: "monthNext"; width: 34; label: "›"; onClicked: root.show(root.offset + 1) }
                }
            }

            Item {
                id: grid
                width: parent.width
                height: 22 + 6 * 42
                clip: true
                readonly property real cell: (width - 30) / 7

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        if (event.angleDelta.y !== 0)
                            root.show(root.offset + (event.angleDelta.y > 0 ? -1 : 1));
                    }
                }
                Repeater {
                    model: Format.weekdays(root.firstDay)
                    delegate: Meta {
                        required property int modelData
                        required property int index
                        x: 30 + index * grid.cell
                        width: grid.cell
                        horizontalAlignment: Text.AlignHCenter
                        look: root.look
                        label: root.look.locale.dayName(modelData, Locale.NarrowFormat)
                    }
                }
                Column {
                    id: sheet
                    y: 22
                    // ink dissolves the month and brings the next into focus
                    opacity: root.look.ink && root.turn > 0 ? Math.abs(root.turn - 0.5) * 1.6 + 0.2 : 1
                    Repeater {
                        model: root.weeks
                        delegate: Row {
                            id: line
                            required property var modelData
                            required property int index
                            opacity: Math.max(0, Math.min(1, root.opened * 3 - line.index * 0.3))
                            Text {
                                width: 30
                                height: 42
                                verticalAlignment: Text.AlignVCenter
                                text: line.modelData.number
                                color: root.look.alpha(root.look.muted, 0.7)
                                font.family: root.look.mono
                                font.pixelSize: 10
                            }
                            Repeater {
                                model: line.modelData.days
                                delegate: Item {
                                    id: day
                                    required property var modelData
                                    readonly property bool today: day.modelData.key === root.today
                                    readonly property bool picked: day.modelData.key === root.selected
                                    readonly property bool holiday: (root.backend.holidays[day.modelData.key] || []).length > 0
                                    readonly property int count: {
                                        root.backend.events;
                                        return Math.min(3, root.backend.eventsOn(day.modelData.key).length);
                                    }
                                    objectName: "day-" + day.modelData.key
                                    width: grid.cell
                                    height: 42
                                    Plate {
                                        id: dayPlate
                                        anchors.centerIn: parent
                                        width: 38
                                        height: 34
                                        readonly property bool wanted: (day.picked && !day.today) || over.containsMouse
                                        property real lift: dayPlate.wanted ? 1 : 0
                                        Behavior on lift {
                                            enabled: root.look.fadeMs > 0
                                            NumberAnimation { duration: root.look.fadeMs; easing.type: root.look.ease }
                                        }
                                        opacity: dayPlate.lift
                                        visible: dayPlate.lift > 0
                                        radius: root.look.ink ? 14 : root.look.radius
                                        chamfer: root.look.galdr ? 10 : 0
                                        fill: over.pressed ? root.look.pressFill
                                            : over.containsMouse && !day.picked ? root.look.hoverFill
                                            : root.look.alpha(root.look.raised, root.look.brutal ? 0.9 : 0)
                                        stroke: root.look.galdr ? root.look.accent : root.look.text
                                        line: day.picked ? 1.4 : 0
                                        // picking a day: Brutalismo stamps its frame down,
                                        // Galdr's frame closes in, Shizuka's ring blooms
                                        NumberAnimation {
                                            id: pickMark
                                            target: dayPlate; property: "scale"
                                            from: root.look.brutal ? 1.22 : root.look.galdr ? 1.15 : 0.8; to: 1
                                            duration: root.look.brutal ? 120 : root.look.moveMs
                                            easing.type: root.look.galdr ? Easing.OutBack : root.look.ease
                                        }
                                    }
                                    TodayMark {
                                        anchors.centerIn: parent
                                        visible: day.today
                                        look: root.look
                                        t: Math.max(0, Math.min(1, root.opened * 2 - 0.8))
                                    }
                                    Text {
                                        anchors.centerIn: parent
                                        text: day.modelData.day
                                        color: day.today && !root.look.ink ? root.look.controlInk
                                            : day.holiday && !day.modelData.out ? root.look.accentText : root.look.text
                                        opacity: day.modelData.out ? 0.32 : 1
                                        font.family: root.look.mono
                                        font.pixelSize: 14
                                        font.bold: day.today || day.holiday
                                    }
                                    Row {
                                        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 }
                                        spacing: 2
                                        visible: !day.modelData.out
                                        Repeater {
                                            model: day.count
                                            delegate: Rectangle {
                                                width: 5
                                                height: root.look.brutal ? 4 : 5
                                                radius: root.look.ink ? 2.5 : 0
                                                rotation: root.look.galdr ? 45 : 0
                                                color: day.today && !root.look.ink ? root.look.controlInk : root.look.mark
                                            }
                                        }
                                    }
                                    MouseArea {
                                        id: over
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (root.selected !== day.modelData.key && !root.calm)
                                                pickMark.restart();
                                            root.selected = day.modelData.key;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                // brutal: red blocks sweep across and leave the new month
                Repeater {
                    model: root.look.brutal && root.turn > 0 ? 6 : 0
                    delegate: Rectangle {
                        required property int index
                        readonly property real t: root.turn
                        y: 24 + index * 42
                        height: 38
                        color: root.look.accent
                        // covers from the right, then leaves to the left
                        readonly property real edge: Math.max(0, Math.min(1, t * 2.4 - index * 0.06))
                        readonly property real tail: Math.max(0, Math.min(1, (t - 0.5) * 2.4 - index * 0.06))
                        x: grid.width * (1 - edge)
                        width: grid.width * Math.max(0, edge - tail)
                    }
                }
                // galdr: a 45-degree light cuts across
                Mark {
                    visible: root.look.galdr && root.turn > 0
                    x: grid.width + 60 - root.turn * (grid.width + grid.height + 200)
                    d: root.look.galdr ? "M" + grid.height + " 0h150L150 " + grid.height + "H0Z" : ""
                    fill: root.look.alpha(root.look.accent, 0.5 * Math.sin(Math.PI * root.turn))
                    stroke: root.look.accent
                    line: 1.5
                }
                // ink: drops bloom and fade
                Mark {
                    visible: root.look.ink && root.turn > 0
                    d: root.look.ink && root.turn > 0 ? Draw.blob(130, 110, 30 + 60 * root.turn, 3, 0.4)
                        + Draw.blob(260, 170, 40 + 70 * root.turn, 5, 0.4) + Draw.blob(320, 70, 20 + 30 * root.turn, 8, 0.4) : ""
                    fill: root.look.alpha(root.look.text, 0.18 * Math.sin(Math.PI * root.turn))
                }
            }

            Item {
                width: parent.width
                height: 12
                Meta {
                    look: root.look
                    label: root.look.tr("%1 · day %2 of %3",
                        [root.backend.now.getFullYear(), root.year.day, root.year.days])
                }
                Meta {
                    anchors.right: parent.right
                    look: root.look
                    label: Math.floor(100 * root.year.day / root.year.days) + "%"
                    color: root.look.text
                }
            }
            Progress {
                width: parent.width
                look: root.look
                value: root.year.day / root.year.days * Math.max(0, Math.min(1, root.opened * 1.4 - 0.3))
            }
        }

        // ── right: the chosen day and the holidays ──────────────────────
        Column {
            width: 352
            spacing: 10

            Title {
                objectName: "chosenDay"
                look: root.look
                readonly property string name: root.capital(root.longDay(root.chosenDate, "dddd, d"))
                text: root.look.brutal ? name : root.look.caps(name)
                font.pixelSize: root.look.galdr ? 25 : root.look.ink ? 18 : 21
                font.letterSpacing: root.look.ink ? 2.5 : 0
            }
            Meta {
                width: parent.width
                look: root.look
                label: {
                    const n = root.chosenEvents.length;
                    const away = Calendar.between(root.today, root.selected);
                    const when = away === 0 ? root.look.tr("Today") : away === 1 ? root.look.tr("Tomorrow")
                        : away === -1 ? root.look.tr("Yesterday")
                        : root.longDay(root.chosenDate, "MMMM d, yyyy");
                    const what = root.chosenHolidays.length > 0 ? root.chosenHolidays[0].name
                        : n === 0 ? root.look.tr("No events")
                        : root.look.tr(n === 1 ? "%1 event (one)" : "%1 events", [n]);
                    return when + " · " + what;
                }
            }

            ListView {
                id: list
                width: parent.width
                // from the count: a list of no height builds no rows to measure
                height: Math.max(0, Math.min(count, 3) * 50 - 6)
                visible: count > 0
                spacing: 6
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.chosenEvents
                add: Transition { NumberAnimation { property: "y"; from: list.height; duration: root.look.enterMs } }
                delegate: Item {
                    id: event
                    required property var modelData
                    objectName: "event-" + event.modelData.id
                    width: ListView.view.width
                    height: 44
                    Plate {
                        anchors.fill: parent
                        radius: root.look.ink ? 14 : root.look.radius
                        chamfer: root.look.chamfer
                        fill: root.look.alpha(root.look.raised, 0.8)
                    }
                    Rectangle { visible: root.look.brutal; width: 4; height: parent.height; color: root.look.accent }
                    Mark {
                        visible: !root.look.brutal
                        d: root.look.galdr ? "M15 15L22 22L15 29L8 22Z"
                            : Draw.blob(15, 22, 5, Number(event.modelData.id) || 1, 0.4)
                        fill: root.look.mark
                    }
                    Text {
                        id: hour
                        x: 30
                        anchors.verticalCenter: parent.verticalCenter
                        width: event.modelData.time ? 52 : 0
                        text: event.modelData.time || ""
                        textFormat: Text.PlainText
                        color: root.look.muted
                        font.family: root.look.mono
                        font.pixelSize: 12
                    }
                    T {
                        anchors {
                            left: hour.right; leftMargin: event.modelData.time ? 4 : 0
                            right: drop.left; rightMargin: 6
                            verticalCenter: parent.verticalCenter
                        }
                        look: root.look
                        text: event.modelData.text || ""
                    }
                    T {
                        id: drop
                        objectName: "remove-" + event.modelData.id
                        anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                        look: root.look
                        text: "✕"
                        color: root.look.muted
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -10
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.backend.removeEvent(event.modelData.id)
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: 40
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 20 : root.look.radius
                    chamfer: root.look.chamfer
                    fill: "transparent"
                    property color edge: entry.activeFocus ? root.look.accent : root.look.lineStrong
                    Behavior on edge {
                        enabled: root.look.fadeMs > 0
                        ColorAnimation { duration: root.look.fadeMs }
                    }
                    stroke: edge
                    line: entry.activeFocus ? 1.4 : 1
                }
                TextInput {
                    id: entry
                    objectName: "eventEntry"
                    anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                    color: root.look.text
                    selectionColor: root.look.accent
                    selectedTextColor: root.look.accentInk
                    font.family: root.look.family
                    font.pixelSize: 13
                    clip: true
                    maximumLength: 200
                    onAccepted: root.addEntry()
                }
                T {
                    anchors { left: entry.left; verticalCenter: parent.verticalCenter }
                    visible: entry.text === ""
                    look: root.look
                    text: root.look.tr("15:00 New event…")
                    color: root.look.muted
                }
            }

            Item {
                visible: root.upcoming !== null
                width: parent.width
                height: 88
                Plate {
                    anchors.fill: parent
                    radius: root.look.ink ? 14 : root.look.radius
                    chamfer: root.look.chamfer
                    fill: root.look.alpha(root.look.raised, 0.8)
                }
                Column {
                    anchors { left: parent.left; leftMargin: 18; right: away.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 6
                    Meta { look: root.look; label: root.look.tr("Next holiday") }
                    Title {
                        objectName: "nextHoliday"
                        width: parent.width
                        elide: Text.ElideRight
                        look: root.look
                        text: !root.upcoming ? "" : root.look.brutal ? root.upcoming.name : root.look.caps(root.upcoming.name)
                        font.pixelSize: root.look.galdr ? 23 : root.look.ink ? 16 : 19
                        font.letterSpacing: root.look.ink ? 2 : 0
                    }
                    Meta {
                        width: parent.width
                        look: root.look
                        label: root.upcoming ? root.longDay(Calendar.fromKey(root.upcoming.key), "dddd, MMMM d") : ""
                    }
                }
                Column {
                    id: away
                    anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter }
                    Title {
                        anchors.right: parent.right
                        look: root.look
                        text: root.upcoming ? root.upcoming.days : ""
                        color: root.look.accentText
                        font.pixelSize: 34
                    }
                    Meta { anchors.right: parent.right; look: root.look; label: root.look.tr("days") }
                }
            }

            Meta {
                visible: root.inMonth.length > 0
                look: root.look
                label: root.shownOffset === 0 ? root.look.tr("This month") : root.look.tr("That month")
            }
            Column {
                width: parent.width
                spacing: 4
                Repeater {
                    model: root.inMonth.slice(0, 4)
                    delegate: Item {
                        id: holiday
                        required property var modelData
                        width: parent.width
                        height: 16
                        Text {
                            text: String(holiday.modelData.day).padStart(2, "0")
                            color: root.look.accentText
                            font.family: root.look.mono
                            font.pixelSize: 12
                            font.bold: true
                        }
                        T {
                            x: 30
                            width: parent.width - 30
                            look: root.look
                            text: holiday.modelData.name
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }

    // ── the next days ───────────────────────────────────────────────────
    Divider {
        look: root.look
        width: parent.width
        visible: forecast.visible
    }
    Row {
        id: forecast
        visible: root.weather && root.backend.week.length > 0
        width: parent.width
        Repeater {
            model: root.weather ? root.backend.week : []
            delegate: Column {
                id: next
                required property var modelData
                required property int index
                width: root.width / Math.max(1, root.backend.week.length)
                spacing: 4
                Meta {
                    anchors.horizontalCenter: parent.horizontalCenter
                    look: root.look
                    label: next.index === 0 ? root.look.tr("Today")
                        : Format.shortDayName(next.modelData.date.toLocaleDateString(root.look.locale, "ddd"))
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: next.modelData.high + "° " + next.modelData.low + "°"
                    textFormat: Text.PlainText
                    color: root.look.text
                    font.family: root.look.mono
                    font.pixelSize: 13
                }
                T {
                    anchors.horizontalCenter: parent.horizontalCenter
                    look: root.look
                    text: root.look.tr(System.condition(next.modelData.code))
                    color: root.look.muted
                    font.pixelSize: 11
                }
            }
        }
    }
}
