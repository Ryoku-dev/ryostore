pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.iris.style

// The same month, selection and event marks in a sidebar and the dashboard.
FocusScope {
    id: root
    readonly property bool albumed: IrisDesign.albumAt(root)
    property date selectedDate: DateTime.clock.date
    // Album's days are round and stand a little closer.
    readonly property bool rounded: root.albumed
    property real cellHeight: Math.round((root.rounded ? 30 : 34) * IrisStyle.density)
    readonly property date month: new Date(selectedDate.getFullYear(), selectedDate.getMonth(), 1)
    readonly property int weekStart: IrisStyle.weekStart
    readonly property int offset: (month.getDay() - weekStart + 7) % 7
    signal dateSelected(date value)
    implicitHeight: grid.implicitHeight
    onSelectedDateChanged: if (root.activeFocus) focusSelected.restart()

    Timer {
        id: focusSelected
        interval: 0
        onTriggered: days.itemAt(root.selectedDate.getDate() + root.offset - 1)?.forceActiveFocus()
    }

    function move(days: int): void {
        root.dateSelected(new Date(root.selectedDate.getFullYear(), root.selectedDate.getMonth(), root.selectedDate.getDate() + days))
    }
    function eventsOn(date: date): bool {
        Events.list; CalendarSync.events
        return Events.getAllEventsForDate(date).length > 0 || CalendarSync.getEventsForDate(date).length > 0
    }
    Keys.onLeftPressed: event => { root.move(-1); event.accepted = true }
    Keys.onRightPressed: event => { root.move(1); event.accepted = true }
    Keys.onUpPressed: event => { root.move(-7); event.accepted = true }
    Keys.onDownPressed: event => { root.move(7); event.accepted = true }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) { root.dateSelected(DateTime.clock.date); event.accepted = true; return }
        if (event.key !== Qt.Key_PageUp && event.key !== Qt.Key_PageDown) return
        root.dateSelected(new Date(root.month.getFullYear(), root.month.getMonth() + (event.key === Qt.Key_PageUp ? -1 : 1), 1))
        event.accepted = true
    }

    GridLayout {
        id: grid
        width: root.width
        columns: 7
        columnSpacing: 0
        rowSpacing: Math.round(2 * IrisStyle.density)
        Repeater {
            model: 7
            IrisText {
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                horizontalAlignment: Text.AlignHCenter
                text: Translation.locale.dayName((root.weekStart + index) % 7, Locale.ShortFormat).slice(0, 2)
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeFootnote
            }
        }
        Repeater {
            id: days
            model: 42
            IrisButton {
                id: day
                required property int index
                readonly property date date: new Date(root.month.getFullYear(), root.month.getMonth(), index - root.offset + 1)
                readonly property bool today: date.toDateString() === DateTime.clock.date.toDateString()
                readonly property bool inMonth: date.getMonth() === root.month.getMonth()
                readonly property bool hasEvents: inMonth && root.eventsOn(date)
                Layout.fillWidth: !root.rounded
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: root.rounded ? root.cellHeight : 1
                Layout.preferredHeight: root.cellHeight
                implicitWidth: 0
                quiet: !day.today
                selected: date.toDateString() === root.selectedDate.toDateString()
                toggled: day.selected && !day.today
                emphasized: day.today
                // Album marks the day in the picture's colour, as its widgets do; white stays for what was chosen.
                readonly property bool sparked: root.rounded && day.today
                Binding on colBackground { when: day.sparked; value: IrisTone.spark }
                Binding on colBackgroundHover { when: day.sparked; value: IrisTone.spark }
                buttonRadius: IrisStyle.capsule(root.cellHeight)
                buttonRadiusPressed: buttonRadius
                activeFocusOnTab: activeFocus || day.selected
                Accessible.name: Translation.locale.toString(day.date, "dddd, d MMMM yyyy")
                onClicked: root.dateSelected(day.date)
                IrisText {
                    anchors.centerIn: parent
                    text: String(day.date.getDate())
                    color: day.sparked ? IrisTone.solidInk : day.today || day.selected ? day.foreground : day.inMonth ? IrisStyle.text : IrisStyle.muted
                    font.family: IrisStyle.fontNumbers
                    font.pixelSize: IrisStyle.typeLabel
                    font.weight: IrisStyle.weight(day.today || day.selected ? Font.Bold : Font.Medium)
                }
                Rectangle {
                    visible: day.hasEvents && !day.today
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    width: Math.round(3 * IrisStyle.density)
                    height: width
                    radius: width / 2
                    color: IrisStyle.secondaryAccent
                }
            }
        }
    }
}
