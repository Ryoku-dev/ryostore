import QtQuick
import inir.services
import inir.modules.ansi.style

// Today, tall, with its weekday and how far the year has gone.
AnsiFace {
    id: root
    readonly property date today: root.widget.today
    readonly property real gone: root.widget.dayOfYear / Math.max(1, root.widget.daysInYear)
    readonly property bool counted: root.widget.showOrdinal && root.rows >= 6
    readonly property bool beside: root.cols >= 30 && !root.large
    readonly property int figureRows: Math.max(3, root.rows - (root.beside ? 0 : root.widget.showWeekday ? 1 : 0) - (root.counted ? 2 : 0))
    title: Translation.locale.toString(root.today, "MMMM")
    status: root.widget.showYear ? String(root.today.getFullYear()) : ""

    Column {
        anchors.centerIn: parent
        width: parent.width
        Row {
            x: root.beside ? 0 : Math.round((parent.width - width) / 2)
            spacing: Tui.cw * 3
            TBig {
                id: day
                text: String(root.today.getDate())
                size: day.fit(root.beside ? root.cols * Tui.cw * 0.45 : root.cols * Tui.cw, root.figureRows * Tui.ch)
            }
            Column {
                visible: root.beside
                anchors.verticalCenter: parent.verticalCenter
                TText { visible: root.widget.showWeekday; label: true; say: Translation.locale.toString(root.today, "dddd"); font.bold: true }
                TText { visible: root.counted; label: true; say: Translation.tr("Day %1 of %2").arg(root.widget.dayOfYear).arg(root.widget.daysInYear); color: Tui.dim }
                TGauge { visible: root.counted; width: Tui.cw * 16; value: root.gone; end: tone }
            }
        }
        Item { width: 1; height: Math.round(Tui.ch / 2); visible: !root.beside }
        TText {
            visible: !root.beside && root.widget.showWeekday
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            label: true
            say: Translation.locale.toString(root.today, "dddd")
            font.bold: true
        }
        TText {
            visible: !root.beside && root.counted
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            say: (root.large ? Tui.say(Translation.tr("Day %1 of %2")) : "%1/%2").arg(root.widget.dayOfYear).arg(root.widget.daysInYear)
            color: Tui.dim
        }
    }
}
