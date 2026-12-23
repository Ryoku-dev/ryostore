/* SPDX-License-Identifier: GPL-3.0-only */
import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../../primitives"
import "../../services"

// Authentic Windose 20 Calendar & Clock Window (Ref Image 2 design + interactive month grid)
WindoseWindow {
    id: cal

    property bool closable: false
    signal closeWindowRequested()

    title: "Calendar"
    showMinimize: false
    showMaximize: false
    showClose: closable
    statusText: "DAY " + Settings.dayCounter

    implicitWidth: 312
    implicitHeight: 268
    onCloseClicked: cal.closeWindowRequested()

    readonly property var nowDate: new Date()
    readonly property int curYear: nowDate.getFullYear()
    readonly property int curMonth: nowDate.getMonth()
    readonly property int curDay: nowDate.getDate()
    readonly property int firstWeekday: new Date(curYear, curMonth, 1).getDay()
    readonly property int daysInMonth: new Date(curYear, curMonth + 1, 0).getDate()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Top Time-of-Day Badge + Big Date & Time
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 54
                Layout.preferredHeight: 54
                color: WindosePalette.toastBg
                border.width: 2
                border.color: WindosePalette.ink

                Image {
                    anchors.fill: parent
                    anchors.margins: 3
                    source: AmeStateService.timePeriod === "night"
                        ? Qt.resolvedUrl("../../assets/icons/Time_Night.png")
                        : (AmeStateService.timePeriod === "evening"
                            ? Qt.resolvedUrl("../../assets/icons/Time_Yuu.png")
                            : Qt.resolvedUrl("../../assets/icons/Time_Afternoon.png"))
                    smooth: false
                    fillMode: Image.PreserveAspectFit
                }
            }

            Column {
                Layout.fillWidth: true
                spacing: 2
                Text {
                    text: AmeStateService.clockDate
                    color: WindosePalette.ink
                    font.family: Typography.pixelBold
                    font.pixelSize: Typography.md
                    font.bold: true
                    renderType: Text.NativeRendering
                }
                Text {
                    text: AmeStateService.clockTime + " · " + AmeStateService.clockDayShort
                    color: WindosePalette.ink
                    font.family: Typography.display
                    font.pixelSize: 16
                    renderType: Text.NativeRendering
                }
            }
        }

        PixelDivider { vertical: false; Layout.fillWidth: true }

        // Weekday headers
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 2
            rowSpacing: 2

            Repeater {
                model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                delegate: Text {
                    required property string modelData
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: WindosePalette.inkMuted
                    font.family: Typography.pixelBold
                    font.pixelSize: Typography.xs
                    font.bold: true
                    renderType: Text.NativeRendering
                }
            }

            Repeater {
                model: 42
                delegate: Rectangle {
                    required property int index
                    readonly property int dayNum: index - cal.firstWeekday + 1
                    readonly property bool valid: dayNum >= 1 && dayNum <= cal.daysInMonth
                    readonly property bool isToday: valid && dayNum === cal.curDay

                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    color: isToday ? WindosePalette.menuSelected : "transparent"
                    border.width: isToday ? 2 : 0
                    border.color: WindosePalette.ink

                    Text {
                        visible: parent.valid
                        anchors.centerIn: parent
                        text: String(parent.dayNum)
                        color: parent.isToday ? WindosePalette.textOnSelected : WindosePalette.ink
                        font.family: parent.isToday ? Typography.pixelBold : Typography.pixel
                        font.pixelSize: Typography.xs
                        font.bold: parent.isToday
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
