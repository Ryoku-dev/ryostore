import QtQuick
import inir.services
import inir.modules.waffle.looks

// The charge as a number over its line. The line turns to the error colour only when the battery is low and not charging.
WaffleWidgetFace {
    id: root

    readonly property int charge: Math.round(Battery.percentage * 100)
    readonly property bool warned: Battery.isLowAndNotCharging
    readonly property color tint: root.warned ? root.danger : root.accent
    readonly property string saying: String(root.widget.timeLabel ?? "").length > 0 ? root.widget.timeLabel
        : Battery.isCharging ? Translation.tr("Charging")
        : Battery.isFull ? Translation.tr("Fully charged") : Translation.tr("On battery")

    FaceBlank {
        visible: !Battery.available
        face: root
        glyph: "power"
        title: Translation.tr("On power")
        detail: Translation.tr("This computer has no battery")
    }

    Item {
        anchors.fill: parent
        visible: Battery.available

        FaceHead {
            id: head
            face: root
            glyph: Battery.isCharging ? "bolt" : "battery"
            title: Translation.tr("Battery")
            trailing: !root.small && root.widget.showEnergyRate && Battery.energyRate > 0 ? Battery.energyRate.toFixed(1) + " W" : ""
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: root.dp(root.large ? 12 : 6)

            Row {
                spacing: root.dp(2)

                FaceText {
                    id: figure
                    figures: true
                    text: root.charge
                    font.weight: Font.Light
                    font.pixelSize: Math.min(root.contentHeight * (root.large ? 0.48 : 0.43), root.contentWidth * 0.37)
                    color: root.warned ? root.tint : root.foreground
                }
                FaceText {
                    anchors.baseline: figure.baseline
                    text: "%"
                    font.pixelSize: figure.font.pixelSize * 0.36
                    color: root.foregroundSecondary
                }
            }
            FaceText {
                width: parent.width
                text: root.saying
                elide: Text.ElideRight
                font.pixelSize: root.dp(13)
                color: root.foregroundSecondary
            }
            FaceBar {
                foreground: root.foreground
                width: parent.width
                implicitHeight: root.dp(root.large ? 10 : 7)
                level: Battery.percentage
                tint: root.tint
            }
        }
    }
}
