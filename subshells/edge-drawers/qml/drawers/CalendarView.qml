pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "kit"
import "calendar.js" as Cal
import "list.js" as List
import "look.js" as Look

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
    readonly property var look: Look.of(root.cfg.stripStyle)
    readonly property color inkOnToday: Theme.accentInk
    readonly property real fs: root.cfg.fontSize
    readonly property real rowH: Math.round(root.fs * 2.5)
    readonly property real cellH: Math.round(root.fs * 2.3)
    readonly property bool busy: field.text.length > 0 || menu.visible
    function focusInput() { field.take(); }

    // ── the chosen day ──
    readonly property string today: Cal.key(root.now)
    property string day: root.today
    onLiveChanged: { root.stopEdit(); root.day = Qt.binding(() => root.today); root.selectedId = ""; root.undoHint = false; }
    function choose(day) { root.stopEdit(); root.day = day; root.selectedId = ""; }
    readonly property date date: Cal.date(root.day)
    readonly property int firstDay: root.cfg.weekStart === "monday" ? 1 : root.cfg.weekStart === "sunday" ? 0 : Qt.locale().firstDayOfWeek % 7
    readonly property var days: Cal.month(root.day, root.firstDay)

    // ── its events ──
    readonly property var agenda: (void root.events.events, root.events.forDate(root.day))
    // by id, so it stays on its event when the list changes
    property string selectedId: ""
    readonly property int selectedIndex: root.agenda.findIndex(e => e.id === root.selectedId)
    function select(index) {
        root.selectedId = index >= 0 && index < root.agenda.length ? root.agenda[index].id : "";
        if (root.selectedIndex >= 0) listView.positionViewAtIndex(root.selectedIndex, ListView.Contain);
    }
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

    property bool undoHint: false
    Timer { id: undoHintTimer; interval: 5000; onTriggered: root.undoHint = false }
    function remove(id) {
        const at = root.selectedIndex;
        if (!root.events.remove(id)) return;
        if (id === root.editingId) root.stopEdit();
        root.select(Math.min(at, root.agenda.length - 1));
        root.removed();
    }
    function removeDay(day) {
        if (!root.events.removeDay(day)) return;
        root.stopEdit();
        root.selectedId = "";
        root.removed();
    }
    function removed() { root.undoHint = true; undoHintTimer.restart(); }
    Twice { id: sure }
    function undo() {
        const back = root.events.undo();
        if (!back) return;
        root.undoHint = false;
        root.choose(back.date);
    }

    function handleKey(event) {
        sure.seen(event);
        const both = event.modifiers === (Qt.ControlModifier | Qt.ShiftModifier);
        const ctrl = (event.modifiers & Qt.ControlModifier) && !(event.modifiers & (Qt.AltModifier | Qt.ShiftModifier));
        const empty = field.text.length === 0;
        const k = event.key;
        if (ctrl && k === Qt.Key_J) root.select(List.step(root.selectedIndex, 1, root.agenda.length));
        else if (ctrl && k === Qt.Key_K) root.select(List.step(root.selectedIndex, -1, root.agenda.length));
        else if (ctrl && k === Qt.Key_N) root.fresh();
        else if (ctrl && k === Qt.Key_E) root.edit(root.selectedId);
        else if (ctrl && k === Qt.Key_M) {
            const row = root.selectedIndex >= 0 ? listView.itemAtIndex(root.selectedIndex) : null;
            if (row) root.askEvent(row.modelData, row, 30, row.height);
        }
        else if (both && k === Qt.Key_M) root.askDay();
        else if (ctrl && k === Qt.Key_D) { if (root.selectedIndex >= 0 && sure.press(root.selectedId, event)) root.remove(root.selectedId); }
        else if (both && k === Qt.Key_D) { if (root.agenda.length > 0 && sure.press("day " + root.day, event)) root.removeDay(root.day); }
        else if (ctrl && (k === Qt.Key_L || k === Qt.Key_H)) root.choose(Cal.addDays(root.day, k === Qt.Key_L ? 1 : -1));
        else if (both && (k === Qt.Key_L || k === Qt.Key_H)) root.choose(Cal.addMonths(root.day, k === Qt.Key_L ? 1 : -1));
        else if (ctrl && k === Qt.Key_Z && empty) root.undo();
        else if (k === Qt.Key_PageDown) root.choose(Cal.addMonths(root.day, 1));
        else if (k === Qt.Key_PageUp) root.choose(Cal.addMonths(root.day, -1));
        else if (k === Qt.Key_Down) root.choose(Cal.addDays(root.day, 7));
        else if (k === Qt.Key_Up) root.choose(Cal.addDays(root.day, -7));
        else if (empty && k === Qt.Key_Right) root.choose(Cal.addDays(root.day, 1));
        else if (empty && k === Qt.Key_Left) root.choose(Cal.addDays(root.day, -1));
        else if (empty && k === Qt.Key_Home) root.choose(root.today);
        else if (k === Qt.Key_Escape && root.editingId !== "") root.stopEdit();
        else if (k === Qt.Key_Escape && !empty) field.text = "";
        else return;
        event.accepted = true;
    }

    // the same for every month and day, so the drawer never jumps
    implicitHeight: column.implicitHeight
    readonly property real restHeight: root.implicitHeight - (notice.visible ? notice.height + column.spacing : 0)
    readonly property real maxHeight: root.implicitHeight
    // all but the notice and the events
    readonly property real around: header.height + monthRow.height + month.height + rule.height + dayName.height + field.height + footer.height + 7 * column.spacing
    readonly property real minHeight: root.around + root.rowH

    Column {
        id: column
        width: parent.width
        spacing: 8

        DrawerHeader { id: header; ctl: root.ctl; title: "Calendar"; icon: "calendar_month" }
        Notice { id: notice; cfg: root.cfg; text: root.events.notice; onDismissed: root.events.dismissNotice() }

        Item {
            id: monthRow
            width: parent.width
            height: root.fs * 1.8
            PlainLabel {
                objectName: "month"
                anchors.verticalCenter: parent.verticalCenter
                cfg: root.cfg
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
            cfg: root.cfg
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
                            cfg: root.cfg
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
                                style: root.cfg.stripStyle
                                part: "day"
                                filled: cell.isToday
                                chosen: cell.chosen
                                hovered: area.containsMouse
                            }
                            PlainLabel {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: -1
                                cfg: root.cfg
                                text: cell.d.day
                                color: cell.isToday ? root.inkOnToday : cell.d.inMonth ? Theme.bright : Theme.faint
                                strong: cell.isToday
                            }
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 4
                                width: 4
                                height: 4
                                radius: Math.min(2, root.look.inner)
                                visible: (void root.events.events, root.events.hasEvents(cell.d.key))
                                color: cell.isToday ? root.inkOnToday : Theme.accent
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
            cfg: root.cfg
            text: (root.day === root.today ? "Today, " : "") + Qt.formatDate(root.date, "dddd d MMMM")
        }

        Card {
            cfg: root.cfg
            width: parent.width
            height: root.cfg.height > 0 ? Math.max(root.rowH, root.height - root.around - (notice.visible ? notice.height + column.spacing : 0))
                : root.cfg.maxRows * root.rowH
            ListView {
                id: listView
                anchors.fill: parent
                clip: true
                model: root.agenda
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: listView.contentHeight > listView.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff }
                PlainLabel {
                    anchors.centerIn: parent
                    visible: root.agenda.length === 0
                    cfg: root.cfg
                    text: "Nothing planned"
                    color: Theme.faint
                }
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
                    RowPlate { id: back; cfg: root.cfg; listed: true; last: row.index === listView.count - 1; hovered: hover.hovered; selected: row.modelData.id === root.selectedId }
                    PlainLabel {
                        id: when
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: root.fs * (root.look.mono || Theme.trim.ruled ? 4.4 : 3.6)
                        cfg: root.cfg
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
                        cfg: root.cfg
                        text: row.modelData.text
                        color: back.on(Theme.bright)
                    }
                    PlainLabel {
                        id: until
                        anchors.right: del.left
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        cfg: root.cfg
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
            cfg: root.cfg
            icon: "add"
            placeholder: "Add an event, like 14:00 dentist"
            onAccepted: root.enter()
            onKey: event => root.handleKey(event)
        }
        PlainLabel {
            id: footer
            objectName: "hint"
            width: parent.width
            height: root.fs * 1.6
            verticalAlignment: Text.AlignVCenter
            cfg: root.cfg
            fs: root.fs - 2
            text: sure.waiting !== "" ? (sure.waiting === root.selectedId ? "Press again to delete it" : root.agenda.length === 1 ? "Press again to delete the day's event" : "Press again to delete all " + root.agenda.length + " of the day")
                : root.editingId !== "" ? "Enter changes it, Escape leaves it as it was"
                : root.undoHint ? "Ctrl+Z to undo"
                : root.selectedIndex >= 0 ? "Ctrl+E edit, Ctrl+D delete, Ctrl+M more"
                : "Arrows to choose a day, F1 for keys"
            color: sure.waiting !== "" ? Theme.danger : Theme.faint
        }
    }

    PickMenu { id: menu; cfg: root.cfg; onClosed: root.focusInput() }
}
