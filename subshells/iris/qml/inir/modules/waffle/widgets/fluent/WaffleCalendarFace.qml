pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// The month: its name in the accent, the days under it, today a round accent dot. The wheel or the
// arrows turn the months; a click on the name comes back to this one.
WaffleWidgetFace {
    id: root

    readonly property var viewing: root.widget.viewingDate
    readonly property bool browsing: root.widget.monthShift !== 0
    readonly property var cells: root.widget.monthCells()
    readonly property int rows: Math.ceil(root.cells.length / 7)

    function turn(step: int): void {
        root.widget.monthShift = step === 0 ? 0 : root.widget.monthShift + step
    }

    Item {
        id: head
        width: parent.width
        height: root.dp(root.large ? 34 : 26)

        FaceText {
            id: month
            anchors.left: parent.left
            anchors.right: arrows.left
            anchors.verticalCenter: parent.verticalCenter
            text: Translation.locale.toString(root.viewing, "MMMM")
            font.pixelSize: root.dp(root.small ? 14 : root.large ? 22 : 17)
            font.weight: Font.DemiBold
            color: root.accent

            MouseArea {
                anchors.fill: parent
                enabled: root.browsing
                cursorShape: Qt.PointingHandCursor
                onClicked: root.turn(0)
            }
        }
        Row {
            id: arrows
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.dp(2)

            FaceText {
                anchors.verticalCenter: parent.verticalCenter
                rightPadding: root.dp(6)
                visible: root.browsing && !root.medium
                text: Translation.locale.toString(root.viewing, "yyyy")
                font.pixelSize: root.dp(12)
                color: root.foregroundSecondary
            }
            Repeater {
                model: root.medium ? [] : [{ glyph: "chevron_left", shift: -1 }, { glyph: "chevron_right", shift: 1 }]
                delegate: MouseArea {
                    id: arrow
                    required property var modelData
                    width: root.dp(22)
                    height: root.dp(22)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.turn(arrow.modelData.shift)
                    FaceIcon {
                        anchors.centerIn: parent
                        text: arrow.modelData.glyph
                        size: root.dp(16)
                        color: arrow.containsMouse ? root.foreground : root.foregroundSecondary
                    }
                }
            }
        }
    }

    Item {
        id: table
        anchors.top: head.bottom
        anchors.topMargin: root.dp(6)
        anchors.bottom: pickedLine.visible ? pickedLine.top : parent.bottom
        anchors.bottomMargin: pickedLine.visible ? root.dp(4) : 0
        width: parent.width
        readonly property real cellW: width / 7
        readonly property real dayRowH: root.dp(root.large ? 23 : 18)
        readonly property real cellH: (height - dayRowH) / Math.max(1, root.rows)

        Repeater {
            model: 7
            delegate: FaceText {
                required property int index
                font.pixelSize: root.dp(root.large ? 13 : 10)
                font.weight: Font.Medium
                x: Math.round(index * table.cellW)
                width: table.cellW
                height: table.dayRowH
                horizontalAlignment: Text.AlignHCenter
                text: Translation.locale.dayName((root.widget.weekStart + index) % 7, Locale.NarrowFormat)
                color: root.foregroundSecondary
            }
        }

        Repeater {
            model: root.cells
            delegate: Item {
                id: cell
                required property var modelData
                required property int index
                x: Math.round((cell.index % 7) * table.cellW)
                y: Math.round(table.dayRowH + Math.floor(cell.index / 7) * table.cellH)
                width: table.cellW
                height: table.cellH
                visible: cell.modelData.currentMonth || root.widget.showAdjacentDays

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.max(0, Math.min(parent.width, parent.height) - root.dp(2))
                    height: width
                    radius: width / 2
                    color: cell.modelData.isToday ? root.accent : Qt.alpha(root.accent, 0.22)
                    visible: Boolean(cell.modelData.isToday) || (Boolean(cell.modelData.date) && root.widget.samePicked(cell.modelData.date))
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    width: root.dp(3)
                    height: width
                    radius: width / 2
                    color: cell.modelData.isToday ? root.accentForeground : root.accent
                    visible: Boolean(cell.modelData.marked) && parent.height >= root.dp(24)
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: root.widget.picks && Boolean(cell.modelData.date)
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.widget.pick(cell.modelData.date)
                }
                FaceText {
                    anchors.centerIn: parent
                    figures: true
                    text: cell.modelData.day
                    font.pixelSize: Math.max(1, Math.min(root.dp(root.small ? 12 : root.large ? 19 : 20), Math.floor(parent.height * 0.72), Math.floor(parent.width * 0.74)))
                    font.weight: cell.modelData.isToday ? Font.DemiBold : Font.Normal
                    color: cell.modelData.isToday ? root.accentForeground
                        : cell.modelData.currentMonth ? root.foreground : root.foregroundTertiary
                }
            }
        }
    }

    FaceText {
        id: pickedLine
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: !root.small && text.length > 0
        text: root.widget.pickedLine ?? ""
        font.pixelSize: root.dp(12)
        color: root.foregroundSecondary
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse
        enabled: !root.stacked && !root.medium
        onWheel: event => root.turn(event.angleDelta.y < 0 ? 1 : -1)
    }
}
