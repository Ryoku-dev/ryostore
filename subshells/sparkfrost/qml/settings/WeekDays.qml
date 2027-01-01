pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The days of the week, each on or off; Sunday is 0. Monday comes first, or
// Sunday, as the language has it.
Row {
    id: root

    property var days: []
    signal picked(var days)

    readonly property int first: I18n.lang === "ro" ? 1 : 0
    // How wide it may be.
    property real room: 400
    readonly property real cell: Math.min(46, (root.room - 36) / 7)
    spacing: 6
    Repeater {
        model: 7
        delegate: Rectangle {
            id: day
            required property int index
            readonly property int n: (day.index + root.first) % 7
            readonly property bool on: root.days.includes(day.n)
            width: root.cell
            height: 32
            radius: 16
            color: day.on ? Theme.alpha(Theme.accent, 0.24) : touch.containsMouse ? Theme.hover : "transparent"
            border.width: day.activeFocus ? 2 : 1
            border.color: day.on || day.activeFocus ? Theme.accent : Theme.hairline
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: Alarms.dayName(day.n)
            Accessible.checked: day.on
            Keys.onSpacePressed: day.flip()
            function flip() {
                root.picked(day.on ? root.days.filter(d => d !== day.n) : root.days.concat([day.n]));
            }
            Txt {
                anchors.centerIn: parent
                text: Alarms.dayName(day.n)
                font.pixelSize: 13
                color: day.on ? Theme.select : Theme.text2
            }
            MouseArea {
                id: touch
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: day.flip()
            }
        }
    }
}
