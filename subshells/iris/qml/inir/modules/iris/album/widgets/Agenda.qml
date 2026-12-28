import QtQuick
import inir.services
import inir.modules.iris.widgets

// What comes next: its hour as the figure, the rest of the week a line each. A free week is today, and its days.
Print {
    id: sheet
    body: Item {
        id: page
        readonly property var face: sheet.face
        readonly property var next: page.face.next
        readonly property bool free: page.next === null
        readonly property var rest: page.face.small ? [] : page.face.shown.slice(1, page.face.large ? 4 : undefined)
        readonly property real line: page.face.dp(page.face.large ? 44 : 40)
        readonly property real side: page.face.medium ? Math.round(page.width * 0.42) : page.width
        function place(event: var): string { return page.face.widget.showLocation ? String(event?.location ?? "") : "" }
        Mark { visible: page.face.small; leaf: sheet; flush: true; text: page.free ? "event_available" : "event"; size: 28 }
        Lead {
            id: lead
            leaf: sheet
            y: (page.face.large ? page.free ? page.height : page.height - page.rest.length * page.line - page.face.dp(18) : page.height) - height
            width: page.side
            parts: page.free ? [{ value: page.face.today.getDate(), unit: "" }] : [{ value: page.face.nextFigure.main, unit: page.face.nextFigure.suffix }]
            size: page.face.large ? (page.rest.length > 2 ? 68 : 88) : page.free ? 56 : page.face.nextFigure.main.length > 3 ? 42 : 52
            title: page.free ? IrisFaceData.capitalized(Translation.locale.toString(page.face.today, "dddd")) : IrisFaceData.eventTitle(page.next)
            detail: page.free ? Translation.tr("Nothing scheduled") : [page.face.dayLabel(page.next, true), page.place(page.next)].filter(part => part.length > 0).join(" · ")
        }
        // The week, today on its disc and a mark under the days that hold something.
        Item {
            id: week
            visible: !page.face.small && (page.free || page.face.large)
            // The first day starts on the margin and the last ends on the other, as the words under them do.
            readonly property real cell: page.face.dp(28)
            implicitHeight: page.face.dp(58)
            readonly property var busy: page.face.events.map(event => IrisFaceData.eventDate(event).toDateString())
            x: page.width - width
            y: page.face.large ? 0 : page.height - height
            width: page.face.medium ? Math.round(page.width * 0.54) : page.width
            Repeater {
                model: page.face.week
                Item {
                    id: day
                    required property var modelData
                    required property int index
                    x: Math.round(day.index * (week.width - week.cell) / 6)
                    readonly property bool now: day.modelData.toDateString() === page.face.today.toDateString()
                    readonly property bool past: !day.now && day.modelData < page.face.today
                    width: week.cell
                    height: page.face.dp(58)
                    FaceText { face: page.face; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Translation.locale.dayName(day.modelData.getDay(), Locale.NarrowFormat); size: 12; weight: Font.DemiBold; color: sheet.ink2 }
                    Rectangle { x: Math.round((parent.width - width) / 2); y: page.face.dp(21); width: Math.min(page.face.dp(28), parent.width); height: width; radius: width / 2; visible: day.now; color: sheet.ink }
                    FaceText { face: page.face; width: parent.width; y: page.face.dp(35) - Math.round(height / 2); horizontalAlignment: Text.AlignHCenter; text: day.modelData.getDate(); size: 14; weight: Font.DemiBold; font.features: ({ "tnum": 1 }); color: day.now ? sheet.knock : day.past ? sheet.ink3 : sheet.ink }
                    Rectangle { visible: week.busy.includes(day.modelData.toDateString()); x: Math.round((parent.width - width) / 2); y: page.face.dp(53); width: page.face.dp(4); height: width; radius: width / 2; color: sheet.ink }
                }
            }
        }
        Repeater {
            model: page.rest
            Item {
                id: row
                required property var modelData
                required property int index
                readonly property var when: page.face.daysTo(row.modelData)
                x: page.width - width
                y: page.height - (page.rest.length - row.index) * page.line
                width: page.face.medium ? Math.round(page.width * 0.52) : page.width
                height: page.line
                Foot { leaf: sheet; y: parent.height - height; width: parent.width - hour.width - page.face.dp(8); size: 14; title: IrisFaceData.eventTitle(row.modelData); detail: [page.face.dayLabel(row.modelData, false), page.place(row.modelData)].filter(part => part.length > 0).join(" · ") }
                FaceText { id: hour; face: page.face; anchors.right: parent.right; y: parent.height - height - page.face.dp(16); text: row.modelData.allDay ? "" : IrisFaceData.clockText(IrisFaceData.eventDate(row.modelData)); size: 14; weight: Font.DemiBold; font.features: ({ "tnum": 1 }); color: sheet.ink }
            }
        }
    }
}
