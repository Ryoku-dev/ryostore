import QtQuick
import inir.services
import inir.modules.iris.widgets

// The time, as a dial or in figures; wide, the day beside or under it.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var parts: IrisFaceData.clockParts(page.face.timeText)
        readonly property string month: Translation.locale.toString(page.face.now, "d MMMM")

        Dial {
            id: dial
            visible: page.face.analog
            leaf: sheet
            time: page.face.now
            seconds: page.face.seconds
            width: page.face.large ? page.height - (week.visible ? week.height + page.face.dp(18) : 0) : page.height
            height: width
            x: page.face.large ? Math.round((page.width - width) / 2) : 0
        }
        Lead {
            visible: page.face.analog && page.face.medium
            leaf: sheet
            x: dial.width + page.face.dp(26)
            y: page.height - height
            width: page.width - x
            text: page.face.now.getDate()
            size: 60
            title: page.face.weekday
            detail: IrisFaceData.capitalized(Translation.locale.standaloneMonthName(page.face.now.getMonth())) + " " + page.face.now.getFullYear()
        }
        Lead {
            visible: !page.face.analog
            leaf: sheet
            y: page.height - height - (week.visible ? week.height + page.face.dp(16) : 0)
            width: page.width
            parts: [{ value: page.parts.hours + ":" + page.parts.minutes, unit: page.parts.period }]
            size: page.face.small ? (page.parts.period.length > 0 ? 38 : 47) : page.face.medium ? 80 : page.parts.period.length > 0 ? 88 : 112
            title: page.face.weekday
            detail: page.month
        }
        Week {
            id: week
            leaf: sheet
            today: page.face.now
            visible: page.face.week && page.face.large
            width: parent.width
            y: page.height - height
        }
    }
}
