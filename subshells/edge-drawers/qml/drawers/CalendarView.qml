pragma ComponentBehavior: Bound
import QtQuick
import "kit"
import "calendar.js" as Cal
import "list.js" as List
import "keys.js" as Keymap

// The calendar drawer's page: a month, the chosen day's events, and a field that
// adds one. The field keeps the keyboard: while it is empty the arrows choose a
// day and Home goes to today. Escape clears the field, then closes the drawer.
Item {
    id: root

    required property var ctl
    required property var events    // EventStore
    required property date now
    property bool live: false

    readonly property var cfg: root.ctl.cfg
    readonly property var look: Theme.look
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.5)
    readonly property real cellH: Math.round(root.fs * 2.3)
    readonly property bool busy: field.text.length > 0 || menu.visible
    function focusInput() { field.take(); }

    // ── the chosen day ──
    readonly property string today: Cal.key(root.now)
    property string day: root.today
    onLiveChanged: { root.stopEdit(); root.day = Qt.binding(() => root.today); root.selectedId = ""; hint.undo = false; }
    function choose(day) { root.stopEdit(); root.day = day; root.selectedId = ""; }
    readonly property date date: Cal.date(root.day)
    readonly property int firstDay: root.cfg.weekStart === "monday" ? 1 : root.cfg.weekStart === "sunday" ? 0 : Qt.locale().firstDayOfWeek % 7
    readonly property var days: Cal.month(root.day, root.firstDay)

    // ── its events ──
    readonly property var agenda: (void root.events.items, root.events.forDate(root.day))
    // by id, so it stays on its event when the list changes
    property alias selectedId: listView.chosen
    readonly property alias selectedIndex: listView.at
    function select(index) { listView.choose(index); }
    // ── changing one ──
    // its line is in the field again; Enter puts it back
    property string editingId: ""
    function edit(id) {
        const e = root.agenda.find(x => x.id === id);
        if (!e) return;
        root.selectedId = id;
        root.editingId = id;
        field.text = Cal.entryLine(e);
        root.focusInput();
    }
    function stopEdit() { if (root.editingId !== "") { root.editingId = ""; field.text = ""; } }
    function enter() {
        if (root.editingId === "") { if (root.events.add(root.day, field.text)) field.text = ""; }
        else if (field.text.trim() === "" || root.events.change(root.editingId, field.text)) root.stopEdit();
    }
    function fresh() { root.stopEdit(); root.select(-1); root.focusInput(); }

    // ── menus ──
    function askEvent(e, item, x, y) {
        const p = item.mapToItem(root, x, y);
        menu.open([{ heading: e.text }, { name: "Edit", run: () => root.edit(e.id) }, { name: "Delete", run: () => root.remove(e.id) }], p.x, p.y);
    }
    // of the chosen day, under it
    function askDay() {
        const at = root.days.findIndex(d => d.key === root.day), n = root.agenda.length, day = root.day;
        const p = cells.itemAt(at).mapToItem(root, 0, root.cellH);
        menu.open([{ heading: Qt.formatDate(root.date, "dddd d MMMM") }, { name: "New event", run: root.fresh }]
            .concat(day !== root.today ? [{ name: "Go to today", run: () => root.choose(root.today) }] : [])
            .concat(n > 0 ? [{ name: n === 1 ? "Delete its event" : "Delete its " + n + " events", run: () => root.removeDay(day) }] : []), p.x, p.y);
    }

    function remove(id) {
        const at = id === root.selectedId ? root.selectedIndex : -1;
        if (!root.events.remove(id)) return;
        if (id === root.editingId) root.stopEdit();
        if (at >= 0) root.select(Math.min(at, root.agenda.length - 1));
        hint.removed();
    }
    function removeDay(day) {
        if (!root.events.removeDay(day)) return;
        root.stopEdit();
        root.selectedId = "";
        hint.removed();
    }
    function undo() {
        const back = root.events.undo();
        if (!back) return;
        hint.undo = false;
        root.choose(back.date);
    }

    function next(days) { root.choose(Cal.addDays(root.day, days)); }
    readonly property var keys: [
        ["Days", [
            { keys: "Ctrl+L / Ctrl+H", does: "the next day, or the one before", run: at => root.next(at ? -1 : 1) },
            { keys: "Right / Left", does: "the same, while the field is empty", when: () => field.text.length === 0, run: at => root.next(at ? -1 : 1) },
            { keys: "Down / Up", does: "a week later, or earlier", run: at => root.next(at ? -7 : 7) },
            { keys: "Ctrl+Shift+L / Ctrl+Shift+H, Page Down / Page Up", also: "wheel", does: "the next month, or the one before", run: at => root.choose(Cal.addMonths(root.day, at ? -1 : 1)) },
            { keys: "Ctrl+Shift+M", also: "right click", does: "the day's menu", run: () => root.askDay() },
            { keys: "Ctrl+Shift+D", does: "delete all events of the day", twice: () => root.agenda.length > 0 ? "day " + root.day : "", run: () => root.removeDay(root.day) },
            { keys: "Home", does: "go to today, while the field is empty", when: () => field.text.length === 0, run: () => root.choose(root.today) }
        ]],
        ["Events", [
            { also: "Enter", does: "add what you typed to the chosen day; start with a time for one, as in 14:00 dentist" },
            { keys: "Ctrl+N", does: "type a new one", run: () => root.fresh() },
            { keys: "Ctrl+K / Ctrl+J", does: "select an event", run: at => root.select(List.step(root.selectedIndex, at ? 1 : -1, root.agenda.length)) },
            { keys: "Ctrl+E", also: "double click", does: "change the selected event", run: () => root.edit(root.selectedId) },
            { keys: "Ctrl+M", also: "right click", does: "its menu", run: () => {
                const row = listView.row();
                if (row) root.askEvent(row.modelData, row, 30, row.height);
            } },
            { keys: "Ctrl+D", does: "delete the selected event", twice: () => root.selectedIndex >= 0 ? root.selectedId : "", run: () => root.remove(root.selectedId) },
            { keys: "Ctrl+Z", does: "undo the last delete", when: () => field.text.length === 0, run: () => root.undo() },
            { keys: "Escape", does: "leave the event as it was, or clear what you typed", when: () => root.editingId !== "" || field.text.length > 0,
                run: () => { if (root.editingId !== "") root.stopEdit(); else field.text = ""; } }
        ]]
    ]

    // the same for every month and day, so the drawer never jumps
    implicitHeight: column.implicitHeight
    readonly property real restHeight: root.implicitHeight - (notice.visible ? notice.height + column.spacing : 0)
    readonly property real maxHeight: root.implicitHeight
    // all but the notice and the events
    readonly property real around: header.height + monthRow.height + month.height + rule.height + dayName.height + field.height + hint.height + 7 * column.spacing
    readonly property real minHeight: root.around + root.rowH

    Column {
        id: column
        width: parent.width
        spacing: 8

        DrawerHeader { id: header; ctl: root.ctl; title: "Calendar"; icon: "calendar_month" }
        Notice { id: notice; fs: root.fs; text: root.events.notice; onDismissed: root.events.dismissNotice() }

        Item {
            id: monthRow
            width: parent.width
            height: root.fs * 1.8
            PlainLabel {
                objectName: "month"
                anchors.verticalCenter: parent.verticalCenter
                fs: root.fs
                text: Qt.formatDate(root.date, "MMMM yyyy")
                strong: true
                heading: true
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                IconButton { objectName: "today"; visible: root.day !== root.today; fs: root.fs; text: "today"; onClicked: root.choose(root.today) }
                IconButton { fs: root.fs; text: "chevron_left"; onClicked: root.choose(Cal.addMonths(root.day, -1)) }
                IconButton { fs: root.fs; text: "chevron_right"; onClicked: root.choose(Cal.addMonths(root.day, 1)) }
            }
        }

        Card {
            id: month
            sheet: true
            width: parent.width
            height: root.fs * 1.7 + 6 * root.cellH
            Column {
                width: parent.width
                Row {
                    Repeater {
                        model: 7
                        PlainLabel {
                            required property int index
                            width: (month.width - 2 * month.inset) / 7
                            height: root.fs * 1.7
                            horizontalAlignment: Text.AlignHCenter
                            fs: root.fs - 2
                            figure: true
                            text: Qt.locale().dayName((root.firstDay + index) % 7, Locale.ShortFormat).slice(0, 2)
                            color: Theme.faint
                        }
                    }
                }
                Grid {
                    columns: 7
                    WheelHandler {
                        // one month a notch, however finely a touchpad scrolls
                        property real turned: 0
                        onWheel: event => {
                            turned += event.angleDelta.y;
                            if (Math.abs(turned) < 120) return;
                            root.choose(Cal.addMonths(root.day, turned < 0 ? 1 : -1));
                            turned = 0;
                        }
                    }
                    Repeater {
                        id: cells
                        model: 42
                        Item {
                            id: cell
                            required property int index
                            readonly property var d: root.days[cell.index]
                            readonly property bool isToday: cell.d.key === root.today
                            readonly property bool chosen: cell.d.key === root.day
                            objectName: "day-" + cell.d.key
                            width: (month.width - 2 * month.inset) / 7
                            height: root.cellH
                            Plate {
                                anchors.centerIn: parent
                                width: Math.min(cell.width - 4, root.cellH + 6)
                                height: root.cellH - 2
                                part: "day"
                                filled: cell.isToday
                                chosen: cell.chosen
                                hovered: area.containsMouse
                            }
                            PlainLabel {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: -1
                                fs: root.fs
                                text: cell.d.day
                                color: cell.isToday ? Theme.accentInk : cell.d.inMonth ? Theme.bright : Theme.faint
                                strong: cell.isToday
                            }
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 4
                                width: 4
                                height: 4
                                radius: Math.min(2, root.look.inner)
                                visible: (void root.events.items, root.events.hasEvents(cell.d.key))
                                color: cell.isToday ? Theme.accentInk : Theme.accent
                            }
                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: mouse => {
                                    root.choose(cell.d.key);
                                    root.focusInput();
                                    if (mouse.button === Qt.RightButton) root.askDay();
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle { id: rule; width: parent.width; height: 1; color: Theme.trim.sheets ? "transparent" : Theme.hair }
        SectionLabel {
            id: dayName
            quiet: true
            width: parent.width
            base: root.fs
            text: (root.day === root.today ? "Today, " : "") + Qt.formatDate(root.date, "dddd d MMMM")
        }

        Card {
            width: parent.width
            height: root.cfg.height > 0 ? Math.max(root.rowH, root.height - root.around - (notice.visible ? notice.height + column.spacing : 0))
                : root.cfg.maxRows * root.rowH
            ItemList {
                id: listView
                fs: root.fs
                anchors.fill: parent
                model: root.agenda
                empty: "Nothing planned"
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    width: listView.width
                    height: root.rowH
                    objectName: "event-" + row.modelData.text
                    HoverHandler { id: hover }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) root.askEvent(row.modelData, row, mouse.x, mouse.y);
                            else { root.selectedId = row.modelData.id; root.focusInput(); }
                        }
                        onDoubleClicked: root.edit(row.modelData.id)
                    }
                    RowPlate { id: back; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.modelData.id === root.selectedId }
                    PlainLabel {
                        id: when
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fs * (root.look.mono || Theme.trim.ruled ? 4.4 : 3.6)
                        fs: root.fs - 1
                        text: row.modelData.time || "all day"
                        figure: true
                        color: back.on(Theme.accent)
                    }
                    PlainLabel {
                        objectName: "event"
                        anchors.left: when.right
                        anchors.leftMargin: 6
                        anchors.right: until.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        fs: root.fs
                        text: row.modelData.text
                        color: back.on(Theme.bright)
                    }
                    PlainLabel {
                        id: until
                        anchors.right: del.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        fs: root.fs - 2
                        text: row.modelData.endTime ? "until " + row.modelData.endTime : ""
                        figure: true
                        color: back.softOn(Theme.faint)
                    }
                    IconButton {
                        id: del
                        dark: back.lit
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: hover.hovered ? 1 : 0
                        fs: root.fs - 2
                        text: "close"
                        onClicked: root.remove(row.modelData.id)
                    }
                }
            }
        }

        Field {
            id: field
            width: parent.width
            fs: root.fs
            icon: "add"
            placeholder: "Add an event, like 14:00 dentist"
            onAccepted: root.enter()
            onKey: event => Keymap.handle(event, root.keys, hint.sure)
        }
        Hint {
            id: hint
            width: parent.width
            height: root.fs * 1.6
            verticalAlignment: Text.AlignVCenter
            fs: root.fs - 2
            again: hint.sure.waiting === root.selectedId ? "Press again to delete it"
                : root.agenda.length === 1 ? "Press again to delete the day's event" : "Press again to delete all " + root.agenda.length + " of the day"
            first: root.editingId !== "" ? "Enter changes it, Escape leaves it as it was" : ""
            usual: root.selectedIndex >= 0 ? "Ctrl+E edit, Ctrl+D delete, Ctrl+M more" : "Arrows to choose a day, F1 for keys"
        }
    }

    PickMenu { id: menu; fs: root.fs; onClosed: root.focusInput() }
}
