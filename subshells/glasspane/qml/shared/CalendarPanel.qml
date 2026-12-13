pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R
Rectangle {
    id: root
    required property var colors
    radius: 9; color: colors.panel; border.color: colors.border
    implicitWidth: 360; implicitHeight: 590
    SystemClock { id: clock; precision: SystemClock.Minutes }
    property date month: new Date(clock.date.getFullYear(),clock.date.getMonth(),1)
    function shift(delta) { month=new Date(month.getFullYear(),month.getMonth()+delta,1) }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 18; spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: "Notifications"; font.pixelSize: 15; font.weight: Font.DemiBold; color: root.colors.ink }
            Tile { colors: root.colors; text: "Clear all"; enabled: R.Notifs.history.length>0; onClicked: R.Notifs.clearAll() }
        }
        ListView {
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            model: R.Notifs.history
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width; height: 70; radius: 6; color: root.colors.field
                Column { anchors.left: parent.left; anchors.right: dismiss.left; anchors.margins: 10; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                    Text { width: parent.width; text: modelData.appName || "Notification"; color: root.colors.muted; font.pixelSize: 10; elide: Text.ElideRight }
                    Text { width: parent.width; text: modelData.summary || ""; color: root.colors.ink; font.pixelSize: 12; elide: Text.ElideRight }
                    Text { width: parent.width; text: modelData.body || ""; color: root.colors.muted; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                }
                Tile { id: dismiss; anchors.right: parent.right; anchors.top: parent.top; colors: root.colors; glyph: "close"; onClicked: R.Notifs.dismiss(modelData) }
            }
            spacing: 6
            Text { anchors.centerIn: parent; visible: parent.count===0; text: "No new notifications"; color: root.colors.muted; font.pixelSize: 13 }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.border }
        Text { text: Qt.formatDate(clock.date,"dddd, d MMMM"); color: root.colors.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: Qt.formatDate(root.month,"MMMM yyyy"); color: root.colors.ink; font.pixelSize: 13 }
            Tile { colors: root.colors; glyph: "chevron_left"; onClicked: root.shift(-1) }
            Tile { colors: root.colors; glyph: "chevron_right"; onClicked: root.shift(1) }
        }
        GridLayout {
            Layout.fillWidth: true; columns: 7; rowSpacing: 4; columnSpacing: 3
            Repeater {
                model: ["Mo","Tu","We","Th","Fr","Sa","Su"]
                delegate: Text { required property string modelData; Layout.fillWidth: true; text: modelData; color: root.colors.muted; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 11 }
            }
            Repeater {
                model: 42
                delegate: Rectangle {
                    required property int index
                    readonly property date day: new Date(root.month.getFullYear(),root.month.getMonth(),index-((root.month.getDay()+6)%7)+1)
                    readonly property bool today: day.toDateString()===clock.date.toDateString()
                    Layout.fillWidth: true; Layout.preferredHeight: 34; radius: 17
                    color: today ? root.colors.accent : "transparent"
                    Text { anchors.centerIn: parent; text: parent.day.getDate(); color: parent.today ? root.colors.accentText : parent.day.getMonth()===root.month.getMonth() ? root.colors.ink : root.colors.muted; font.pixelSize: 12 }
                }
            }
        }
    }
    Component.onCompleted: R.Notifs.markSeen(R.Notifs.newestArrivalMs)
}
