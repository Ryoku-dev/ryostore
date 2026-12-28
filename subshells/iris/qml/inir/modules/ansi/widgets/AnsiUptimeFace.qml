pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

// How long the machine has been on, and its hours of today.
AnsiFace {
    id: root
    readonly property int seconds: root.widget.sessionSeconds ?? 0
    readonly property int days: Math.floor(root.seconds / 86400)
    readonly property string clock: Math.floor(root.seconds % 86400 / 3600) + ":" + String(Math.floor(root.seconds % 3600 / 60)).padStart(2, "0")
    readonly property bool since: root.widget.showSince ?? true
    title: Translation.tr("Uptime")
    status: SystemInfo.hostname
    readonly property var facts: root.large ? [
        [Translation.tr("Started"), String(root.widget.startedText ?? "")],
        [Translation.tr("On today"), String(root.widget.onTodayText ?? "")],
        ["os", SystemInfo.distroName]
    ].filter(fact => String(fact[1]).length > 0) : []

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        Row {
            spacing: Tui.cw * 2
            TBig {
                id: figure
                text: root.clock
                size: figure.fit(root.width - Tui.cw * (root.days > 0 ? 14 : 4), Tui.ch * (root.large ? 6 : 3))
            }
            TText { visible: root.days > 0; anchors.bottom: figure.bottom; say: "+" + root.days + Translation.tr("d"); color: Tui.accent; font.bold: true }
        }
        Item { width: 1; height: Math.round(Tui.ch / 2) }
        TText {
            visible: root.since && !root.large
            width: parent.width
            say: Tui.say(Translation.tr("Since %1")).arg(root.widget.startedText ?? "")
            color: Tui.soft
        }
        Item { width: 1; height: Tui.ch; visible: root.large }
        Repeater {
            model: root.facts
            Item {
                id: fact
                required property var modelData
                width: parent.width
                height: Tui.ch
                TText { width: Tui.cw * 14; label: true; say: fact.modelData[0]; color: Tui.accent }
                TText { x: Tui.cw * 15; width: parent.width - x; say: String(fact.modelData[1]) }
            }
        }
        Item { width: 1; height: Tui.ch; visible: root.large }
        // Today from midnight to midnight, lit while it was on.
        Item {
            id: today
            width: parent.width
            height: Tui.ch
            readonly property int from: Math.floor((root.widget.sessionFrom ?? 0) * root.cols)
            readonly property int to: Math.max(today.from + 1, Math.round((root.widget.sessionTo ?? 0) * root.cols))
            TGauge { width: parent.width; value: 0 }
            Item {
                x: today.from * Tui.cw
                width: (today.to - today.from) * Tui.cw
                height: parent.height
                clip: true
                TGauge { x: -parent.x; width: today.width; value: 1; end: tone }
            }
        }
        Item {
            width: parent.width
            height: Tui.ch
            visible: root.rows >= 6
            Repeater {
                model: ["0", "6", "12", "18", "24"]
                TText {
                    required property string modelData
                    required property int index
                    x: Math.round(Math.max(0, Math.min(parent.width - implicitWidth, parent.width * index / 4 - implicitWidth / 2)) / Tui.cw) * Tui.cw
                    say: modelData
                    color: Tui.dim
                }
            }
        }
    }
}
