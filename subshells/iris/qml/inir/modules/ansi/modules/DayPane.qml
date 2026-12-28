pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.common
import inir.modules.ansi.style

// How much of the day, the week, the month and the year has gone.
Pane {
    id: root
    readonly property date now: DateTime.clock.date
    readonly property int year: root.now.getFullYear()
    readonly property int month: root.now.getMonth()
    readonly property int day: root.now.getDate()
    readonly property var spans: {
        const monday = root.day - (root.now.getDay() - Number(Config.options?.background?.widgets?.monthCalendar?.weekStart ?? 1) % 7 + 7) % 7
        return [
            { name: Translation.tr("Day"), from: new Date(root.year, root.month, root.day), to: new Date(root.year, root.month, root.day + 1) },
            { name: Translation.tr("Week"), from: new Date(root.year, root.month, monday), to: new Date(root.year, root.month, monday + 7) },
            { name: Translation.tr("Month"), from: new Date(root.year, root.month, 1), to: new Date(root.year, root.month + 1, 1) },
            { name: Translation.tr("Year"), from: new Date(root.year, 0, 1), to: new Date(root.year + 1, 0, 1) }
        ].map(span => ({ name: span.name, share: (root.now - span.from) / (span.to - span.from), left: Math.floor((span.to - root.now) / 60000) }))
    }
    function leftOf(minutes: int): string {
        return minutes < 60 ? Translation.tr("%1 min left").arg(minutes)
            : minutes < 1440 ? Translation.tr("%1 h %2 min left").arg(Math.floor(minutes / 60)).arg(minutes % 60)
            : minutes < 2880 ? Translation.tr("%1 day left").arg(1) : Translation.tr("%1 days left").arg(Math.floor(minutes / 1440))
    }
    status: Tui.say(Translation.tr("Day %1 of %2")).arg(Math.floor((new Date(root.year, root.month, root.day) - new Date(root.year, 0, 1)) / 86400000 + 1.5)).arg(new Date(root.year, 1, 29).getMonth() === 1 ? 366 : 365)
    readonly property bool tall: root.rows >= 7
    readonly property int nameCols: root.spans.reduce((most, span) => Math.max(most, span.name.length), 3)
    readonly property bool said: root.cols >= 38

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        Item {
            visible: root.tall
            width: parent.width
            height: Tui.ch * (root.rows >= 9 ? 4 : 3)
            TBig {
                id: figure
                text: Math.floor(root.spans[0].share * 100) + "%"
            }
            TText {
                visible: root.said
                x: figure.width + Tui.cw * 2
                y: Tui.ch
                width: parent.width - x
                label: true
                say: root.leftOf(root.spans[0].left)
                color: Tui.soft
            }
        }
        Repeater {
            model: root.spans
            Item {
                id: span
                required property var modelData
                required property int index
                width: root.width
                height: Tui.ch
                TText { label: true; say: span.modelData.name; color: span.index === 0 ? Tui.fg : Tui.soft }
                TGauge {
                    x: Tui.cw * (root.nameCols + 1)
                    width: Math.max(3, root.cols - root.nameCols - 1 - (root.said ? 14 : 4)) * Tui.cw
                    value: span.modelData.share
                    tone: span.index === 0 ? Tui.accent : Tui.soft
                    end: tone
                }
                TText {
                    anchors.right: parent.right
                    label: true
                    say: root.said && span.index > 0 ? root.leftOf(span.modelData.left) : Math.floor(span.modelData.share * 100) + "%"
                    color: Tui.dim
                }
            }
        }
    }
}
