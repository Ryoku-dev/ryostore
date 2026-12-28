import QtQuick
import inir.services
import inir.modules.iris.widgets

// The date, with its month where there is room for it.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property string count: !page.face.widget.showOrdinal ? "" : Translation.tr("Week") + " " + page.face.week
        readonly property string month: Translation.locale.toString(page.face.today, page.face.small ? "MMMM" : "MMMM yyyy")
        Lead {
            id: lead
            leaf: sheet
            y: page.face.large ? Math.round(page.height * 0.42) - height : page.height - height
            width: page.face.medium ? Math.round(page.width * 0.42) : page.width
            text: page.face.today.getDate()
            size: page.face.large ? 96 : 76
            title: page.face.widget.showWeekday ? page.face.weekday : IrisFaceData.capitalized(page.month)
            detail: [page.face.widget.showWeekday ? IrisFaceData.capitalized(page.month) : "", page.face.medium ? "" : page.count].filter(part => part.length > 0).join(" · ")
        }
        Month {
            visible: !page.face.small
            leaf: sheet
            today: page.face.today
            size: page.face.large ? 14 : 11.5
            x: page.face.medium ? page.width - width : -Math.round((width - page.width) / 2)
            width: page.face.medium ? Math.round(page.width * 0.54) : page.width + page.face.dp(16)
            y: page.face.medium ? 0 : lead.y + lead.height + page.face.dp(16)
            height: page.height - y
        }
    }
}
