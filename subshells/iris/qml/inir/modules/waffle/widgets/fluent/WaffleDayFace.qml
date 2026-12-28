pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// How much of the span has gone: the share as the figure, what is left under it, the bar; large lists the other spans.
WaffleWidgetFace {
    id: root

    readonly property string span: root.widget.progressSpan ?? "day"
    readonly property real share: root.widget.activeFraction ?? 0
    readonly property var others: ["day", "week", "month", "year"].filter(kind => kind !== root.span)
    readonly property string sunLine: String(root.widget.sunLine ?? "")

    FaceHead {
        id: head
        face: root
        glyph: root.widget.isDaytime ? "sun" : "moon"
        title: root.widget.titleOf(root.span)
        trailing: root.small ? "" : root.sunLine
    }

    Column {
        id: lead
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(root.small ? 6 : 8)
        spacing: root.dp(2)

        Row {
            spacing: root.dp(2)
            FaceDisplay {
                id: percent
                text: Math.floor(root.share * 100)
                color: root.foreground
                size: root.dp(root.small ? 52 : root.medium ? 56 : 76)
            }
            FaceText {
                anchors.baseline: percent.baseline
                text: "%"
                font.pixelSize: root.dp(16)
                font.weight: Font.DemiBold
                color: root.accent
            }
        }
        FaceText {
            width: parent.width
            text: root.widget.remainingOf(root.span)
            font.pixelSize: root.dp(13)
            color: root.foregroundSecondary
        }
    }

    FaceBar {
        id: bar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: root.large ? lead.bottom : undefined
        anchors.topMargin: root.dp(12)
        anchors.bottom: root.large ? undefined : parent.bottom
        implicitHeight: root.dp(root.large ? 8 : 6)
        level: root.share
        foreground: root.foreground
        tint: root.accent
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: root.large
        spacing: root.dp(14)

        Repeater {
            model: root.large ? root.others : []

            delegate: Column {
                id: other
                required property string modelData
                readonly property real level: root.widget.fractionOf(other.modelData)

                width: parent.width
                spacing: root.dp(4)

                Item {
                    width: parent.width
                    height: name.implicitHeight
                    FaceText {
                        id: name
                        text: root.widget.titleOf(other.modelData)
                        font.pixelSize: root.dp(13)
                        color: root.foregroundSecondary
                    }
                    FaceText {
                        anchors.right: parent.right
                        text: Math.floor(other.level * 100) + "%"
                        figures: true
                        font.pixelSize: root.dp(13)
                        font.weight: Font.DemiBold
                        color: root.foreground
                    }
                }
                FaceBar {
                    width: parent.width
                    implicitHeight: root.dp(5)
                    level: other.level
                    foreground: root.foreground
                    tint: Qt.alpha(root.accent, 0.72)
                }
            }
        }
    }
}
