pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

// How long the machine has been on: hours and minutes as the figure, when it started, and today's hours with the
// session drawn over them up to now. Large adds when it started, its hours today and the day of the session.
WaffleWidgetFace {
    id: root

    readonly property int seconds: root.widget.sessionSeconds ?? 0
    readonly property int days: Math.floor(root.seconds / 86400)
    readonly property int hours: Math.floor(root.seconds % 86400 / 3600)
    readonly property int minutes: Math.floor(root.seconds % 3600 / 60)
    readonly property real from: root.widget.sessionFrom ?? 0
    readonly property real to: root.widget.sessionTo ?? 0
    readonly property int sessionDay: root.widget.sessionDay ?? 1
    readonly property var facts: [
        { glyph: "power", name: Translation.tr("Started"), value: String(root.widget.startedText ?? "") },
        { glyph: "calendar", name: Translation.tr("On today"), value: String(root.widget.onTodayText ?? "") },
        root.sessionDay > 1 ? { glyph: "layers", name: Translation.tr("Session day"), value: String(root.sessionDay) }
            : { glyph: "desktop", name: Translation.tr("Machine"), value: SystemInfo.hostname || SystemInfo.distroName }
    ]

    FaceHead {
        id: head
        face: root
        glyph: "bolt"
        title: Translation.tr("Uptime")
        trailing: root.small ? "" : SystemInfo.hostname
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: head.bottom
        anchors.topMargin: root.dp(root.small ? 2 : 6)
        spacing: root.dp(2)

        Row {
            spacing: root.dp(3)
            FaceDisplay {
                id: lead
                visible: root.days > 0
                text: root.days
                color: root.foreground
                size: root.figureSize(root.days > 0 ? String(root.days) + String(root.hours) + (root.small ? "" : String(root.minutes)) : String(root.hours) + String(root.minutes), Math.max(1, root.contentWidth - root.dp(root.days > 0 && !root.small ? 90 : 62)), root.dp(root.small ? 46 : root.medium ? 52 : 62))
            }
            FaceText {
                anchors.baseline: lead.baseline
                visible: root.days > 0
                leftPadding: root.dp(2)
                rightPadding: root.dp(root.small ? 3 : 8)
                text: Translation.tr("d")
                font.pixelSize: root.dp(15)
                font.weight: Font.DemiBold
                color: root.accent
            }
            FaceDisplay {
                id: hourFigure
                text: root.hours
                color: root.foreground
                size: lead.size
            }
            FaceText {
                anchors.baseline: hourFigure.baseline
                leftPadding: root.dp(2)
                rightPadding: root.dp(root.small ? 3 : 8)
                text: Translation.tr("h")
                font.pixelSize: root.dp(15)
                font.weight: Font.DemiBold
                color: root.accent
            }
            FaceDisplay {
                id: minuteFigure
                visible: root.days === 0 || !root.small
                text: root.minutes
                color: root.foreground
                size: lead.size
            }
            FaceText {
                anchors.baseline: minuteFigure.baseline
                visible: minuteFigure.visible
                leftPadding: root.dp(2)
                text: Translation.tr("min")
                font.pixelSize: root.dp(15)
                font.weight: Font.DemiBold
                color: root.accent
            }
        }
        FaceText {
            width: parent.width
            visible: !root.large && (root.widget.showSince ?? true)
            text: Translation.tr("Since %1").arg(root.widget.startedText ?? "")
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: Math.max(1, root.dp(10))
            font.pixelSize: root.dp(13)
            color: root.foregroundSecondary
        }
    }

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: band.top
        anchors.bottomMargin: root.dp(18)
        visible: root.large
        spacing: root.dp(10)

        Repeater {
            model: root.large ? root.facts.filter(fact => fact.value.length > 0) : []
            delegate: Item {
                id: fact
                required property var modelData
                width: parent.width
                height: root.dp(22)
                FaceIcon {
                    id: factGlyph
                    anchors.verticalCenter: parent.verticalCenter
                    text: fact.modelData.glyph
                    size: root.dp(14)
                    color: root.accent
                }
                FaceText {
                    anchors.left: factGlyph.right
                    anchors.right: factValue.left
                    anchors.rightMargin: root.dp(8)
                    anchors.leftMargin: root.dp(10)
                    anchors.verticalCenter: parent.verticalCenter
                    text: fact.modelData.name
                    font.pixelSize: root.dp(13)
                    color: root.foregroundSecondary
                }
                FaceText {
                    id: factValue
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width * 0.52)
                    horizontalAlignment: Text.AlignRight
                    text: fact.modelData.value
                    figures: true
                    font.pixelSize: root.dp(13)
                    font.weight: Font.Medium
                    color: root.foreground
                }
            }
        }
    }

    Column {
        id: band
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        spacing: root.dp(5)

        FaceBar {
            width: parent.width
            height: root.dp(root.large ? 8 : 6)
            foreground: root.foreground
            tint: root.accent
            start: root.from
            level: root.to
            animated: false
        }
        Item {
            width: parent.width
            height: root.dp(14)
            visible: !root.small

            Repeater {
                model: ["0", "6", "12", "18", "24"]
                delegate: FaceText {
                    required property string modelData
                    required property int index
                    x: Math.round(Math.max(0, Math.min(parent.width - width, parent.width * index / 4 - width / 2)))
                    text: modelData
                    figures: true
                    font.pixelSize: root.dp(11)
                    color: root.foregroundTertiary
                }
            }
        }
    }
}
