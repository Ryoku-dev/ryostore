pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

Rectangle {
    id: card

    readonly property real d: IrisStyle.settingsDensity
    readonly property bool on: GameMode.active
    readonly property var held: {
        Config.revision
        const game = Config.options?.gameMode ?? {}
        return [
            game.disableAnimations ?? true ? Translation.tr("animations") : "",
            game.disableEffects ?? true ? Translation.tr("blur") : "",
            game.suppressNotifications ?? true ? Translation.tr("banners") : "",
            game.disableNiriAnimations ?? true ? Translation.tr("Niri's motion") : "",
            game.disableVisualizers ?? true ? Translation.tr("visualizers") : ""
        ].filter(part => part.length > 0)
    }
    readonly property string state: GameMode.manuallyActivated ? Translation.tr("On until you turn it off")
        : GameMode.autoActivated ? Translation.tr("On while a window is fullscreen")
        : (Config.options?.gameMode?.autoDetect ?? true) ? Translation.tr("Off; it turns on by itself for fullscreen apps")
        : Translation.tr("Off")

    Layout.fillWidth: true
    // Its words set its height: a larger text scale ran them out of a fixed card and over the next group's head.
    implicitHeight: Math.max(Math.round(96 * card.d), Math.ceil(words.implicitHeight + 32 * card.d))
    radius: IrisStyle.radiusTile
    readonly property color plate: card.on ? IrisStyle.tintFill(IrisStyle.identity.green) : IrisStyle.readingCard
    color: card.plate
    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(220); easing.type: IrisStyle.feedbackEasing } }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 18 * card.d
        anchors.rightMargin: 18 * card.d
        spacing: 16 * card.d

        IrisSquircle {
            plain: IrisStyle.settingsPlainMarks
            implicitWidth: Math.round(52 * card.d)
            implicitHeight: implicitWidth
            tint: card.on ? IrisStyle.identity.green : IrisStyle.identity.purple
            glyph: "sports_esports"
            glyphShare: 0.6
        }
        ColumnLayout {
            id: words
            Layout.fillWidth: true
            spacing: 3 * card.d
            IrisText {
                Layout.fillWidth: true
                text: Translation.tr("Game mode")
                font.family: IrisStyle.fontTitle
                font.pixelSize: IrisStyle.typeTitle
                font.weight: IrisStyle.weight(Font.DemiBold)
            }
            IrisText {
                Layout.fillWidth: true
                text: card.state
                color: IrisStyle.subtext
                font.pixelSize: IrisStyle.typeLabel
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            IrisText {
                Layout.fillWidth: true
                visible: card.held.length > 0
                text: (card.on ? Translation.tr("Holding back %1") : Translation.tr("Holds back %1")).arg(card.held.join(", "))
                color: IrisStyle.muted
                font.pixelSize: IrisStyle.typeMeta
                // The list grows with what the person runs: cut mid-word on one line it read as broken (Pocket, 10-29).
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
        IrisButton {
            text: GameMode.manuallyActivated ? Translation.tr("Turn off") : GameMode.autoActivated ? Translation.tr("Keep it on") : Translation.tr("Turn on")
            emphasized: !GameMode.manuallyActivated
            quiet: GameMode.manuallyActivated
            buttonRadius: IrisStyle.capsule(height)
            onClicked: GameMode.manuallyActivated ? GameMode.deactivate() : GameMode.activate()
        }
    }
}
