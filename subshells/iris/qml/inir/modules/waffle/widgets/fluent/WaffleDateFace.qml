import QtQuick
import inir.services
import inir.modules.waffle.looks

// The month in the accent, the day of the month large, its weekday beside it and, with room, how far the year has gone.
WaffleWidgetFace {
    id: root

    readonly property date today: root.widget.today
    readonly property real yearGone: root.widget.dayOfYear / Math.max(1, root.widget.daysInYear)

    FaceText {
        anchors.left: parent.left
        anchors.top: parent.top
        width: parent.width
        text: Translation.locale.toString(root.today, root.widget.showYear ? "MMMM yyyy" : "MMMM")
        font.pixelSize: root.dp(13)
        font.weight: Font.DemiBold
        color: root.accent
    }

    FaceDisplay {
        color: root.foreground
        id: day
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.small ? -root.dp(7) : -root.dp(12)
        text: root.today.getDate()
        size: Math.min(root.contentHeight * (root.small ? 0.52 : 0.43), root.contentWidth * 0.44)
    }
    FaceText {
        anchors.left: root.small ? parent.left : day.right
        anchors.leftMargin: root.small ? 0 : root.dp(12)
        anchors.right: parent.right
        y: root.small ? parent.height - height : Math.round(day.y + day.baselineOffset - baselineOffset)
        visible: root.widget.showWeekday
        text: Translation.locale.toString(root.today, "dddd")
        font.pixelSize: root.dp(root.small ? 14 : root.large ? 24 : 18)
        font.weight: Font.DemiBold
        color: root.foregroundSecondary
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: !root.small
        spacing: root.dp(7)

        Item {
            width: parent.width
            height: gone.implicitHeight
            FaceText {
                id: gone
                width: parent.width - progressValue.implicitWidth - root.dp(8)
                text: Translation.tr("Day %1 of %2").arg(root.widget.dayOfYear).arg(root.widget.daysInYear)
                font.pixelSize: root.dp(12)
                color: root.foregroundSecondary
            }
            FaceText {
                id: progressValue
                color: root.foreground
                anchors.right: parent.right
                text: Math.round(root.yearGone * 100) + "%"
                figures: true
                font.pixelSize: root.dp(12)
                font.weight: Font.DemiBold
            }
        }
        FaceBar {
            foreground: root.foreground
            tint: root.accent
            width: parent.width
            level: root.yearGone
        }
    }
}
