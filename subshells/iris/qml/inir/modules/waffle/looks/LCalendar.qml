pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.common
import inir.services

FocusScope {
    id: root

    readonly property var calendar: Config.options?.waffles?.calendar ?? ({})
    property var locale: String(root.calendar.locale ?? "").length > 0 ? Qt.locale(root.calendar.locale) : Qt.locale()
    readonly property bool shortDays: root.calendar.force2CharDayOfWeek ?? true
    readonly property date today: new Date(DateTime.clock.date.getFullYear(), DateTime.clock.date.getMonth(), DateTime.clock.date.getDate())
    property var markers: ({})
    property var pickedDay: null
    property date anchor: new Date(root.today.getFullYear(), root.today.getMonth(), 1)
    property int weeks: 0
    readonly property date shown: new Date(start.getFullYear(), start.getMonth(), start.getDate() + 17)
    property date selected: root.today
    readonly property int firstDay: root.locale.firstDayOfWeek % 7
    readonly property date start: {
        const first = root.anchor
        const back = (first.getDay() - root.firstDay + 7) % 7
        return new Date(first.getFullYear(), first.getMonth(), 1 - back + root.weeks * 7)
    }
    readonly property real cell: root.width / 7
    signal picked(date day)

    function same(a: date, b: date): bool {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate()
    }
    function turn(by: int): void {
        const target = new Date(root.shown.getFullYear(), root.shown.getMonth() + by, 1)
        root.weeks = 0
        root.anchor = target
        root.selected = target
    }
    function select(day: date): void {
        root.selected = day
        if (day.getMonth() !== root.shown.getMonth() || day.getFullYear() !== root.shown.getFullYear()) {
            root.anchor = new Date(day.getFullYear(), day.getMonth(), 1)
            root.weeks = 0
        }
    }
    function shift(days: int): void {
        root.select(new Date(root.selected.getFullYear(), root.selected.getMonth(), root.selected.getDate() + days))
    }

    implicitWidth: Lattice.s(328)
    implicitHeight: head.height + Lattice.space3 + days.height + grid.height
    activeFocusOnTab: true
    Keys.onLeftPressed: root.shift(-1)
    Keys.onRightPressed: root.shift(1)
    Keys.onUpPressed: root.shift(-7)
    Keys.onDownPressed: root.shift(7)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_PageUp) root.select(new Date(root.selected.getFullYear(), root.selected.getMonth() - 1, Math.min(root.selected.getDate(), 28)))
        else if (event.key === Qt.Key_PageDown) root.select(new Date(root.selected.getFullYear(), root.selected.getMonth() + 1, Math.min(root.selected.getDate(), 28)))
        else if (event.key === Qt.Key_Home) root.select(root.today)
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) root.picked(root.selected)
        else return
        event.accepted = true
    }

    Item {
        id: head
        width: parent.width
        height: Lattice.controlHeight

        LText {
            anchors.left: parent.left
            anchors.leftMargin: 0
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - Lattice.s(72) - Lattice.space3
            text: root.shown.toLocaleDateString(root.locale, "MMMM yyyy")
            kind: "body"
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Lattice.space1
            LButton {
                kind: "subtle"
                icon: "chevron-up"
                filledIcon: false
                iconSize: Lattice.s(12)
                activeFocusOnTab: false
                tip: Translation.tr("Previous month")
                onClicked: root.turn(-1)
            }
            LButton {
                kind: "subtle"
                icon: "chevron-down"
                filledIcon: false
                iconSize: Lattice.s(12)
                activeFocusOnTab: false
                tip: Translation.tr("Next month")
                onClicked: root.turn(1)
            }
        }
    }

    Row {
        id: days
        anchors.top: head.bottom
        anchors.topMargin: Lattice.space3
        height: Lattice.s(28)
        Repeater {
            model: 7
            LText {
                required property int index
                width: root.cell
                height: days.height
                horizontalAlignment: Text.AlignHCenter
                readonly property string name: root.locale.dayName((root.firstDay + index) % 7, Locale.ShortFormat)
                text: root.shortDays ? name.slice(0, 2) : name
                kind: "caption"
                color: Lattice.textSecondary
            }
        }
    }

    Grid {
        id: grid
        anchors.top: days.bottom
        columns: 7

        Repeater {
            model: 42
            Item {
                id: day
                required property int index
                readonly property date date: new Date(root.start.getFullYear(), root.start.getMonth(), root.start.getDate() + day.index)
                readonly property bool inMonth: day.date.getMonth() === root.shown.getMonth()
                readonly property bool isToday: root.same(day.date, root.today)
                readonly property bool isSelected: (root.activeFocus && root.same(day.date, root.selected))
                    || (root.pickedDay !== null && root.same(day.date, root.pickedDay))
                readonly property var dots: root.markers[day.date.getTime()] ?? []
                Accessible.role: Accessible.Button
                Accessible.name: day.date.toLocaleDateString(root.locale, Locale.LongFormat)
                Accessible.onPressAction: day.choose()
                function choose(): void {
                    root.select(day.date)
                    root.picked(root.selected)
                    root.forceActiveFocus()
                }
                width: root.cell
                height: Lattice.s(36)

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(root.cell, Lattice.s(32))
                    height: width
                    radius: width / 2
                    color: day.isToday ? (hand.held ? Lattice.accentPressed : hand.hovered ? Lattice.accentHover : Lattice.accent)
                        : hand.held ? Lattice.subtlePressed : hand.hovered ? Lattice.subtleHover : "transparent"
                    border.width: day.isSelected && !day.isToday ? 1 : 0
                    border.color: Lattice.accent

                    Rectangle {
                        anchors.centerIn: parent
                        visible: day.isToday && day.isSelected && root.activeFocus
                        width: parent.width - 4
                        height: width
                        radius: width / 2
                        color: "transparent"
                        border.width: 1
                        border.color: Lattice.accentInk
                    }
                }
                LText {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    tabular: true
                    strong: day.isToday
                    color: day.isToday ? Lattice.accentInk : day.inMonth ? Lattice.text : Lattice.textTertiary
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: Lattice.space2
                    spacing: Lattice.space1
                    Repeater {
                        model: day.dots
                        Rectangle {
                            required property var modelData
                            width: Lattice.space2
                            height: width
                            radius: width / 2
                            color: day.isToday ? Lattice.accentInk : modelData
                        }
                    }
                }
                LPointer {
                    id: hand
                    anchors.fill: parent
                    onClicked: day.choose()
                }
            }
        }
    }

    // One fixed grid. Wheel changes the first civil date, never the delegate model.
    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        property real remainder: 0
        onWheel: event => {
            const delta = event.pixelDelta.y && Math.abs(event.angleDelta.y) !== 120 ? event.pixelDelta.y / Lattice.s(36) : event.angleDelta.y / 120
            if (!delta) return
            remainder -= delta
            const steps = Math.trunc(remainder)
            remainder -= steps
            if (steps) {
                root.weeks += steps
                root.selected = root.shown
            }
            event.accepted = true
        }
    }
}
