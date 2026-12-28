import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.welcome
import inir.modules.iris.style
import inir.modules.iris.components as Iris

Flickable {
    id: page
    Iris.IrisScrollFeel {}
    readonly property var root: WelcomeHost.wizard
    readonly property bool narrow: width < 760
    readonly property int gap: root.compact ? 12 : 14
    width: root.stepWidth
    contentHeight: column.implicitHeight
    clip: true
    interactive: contentHeight > height
    topMargin: root.compact ? 8 : 12
    bottomMargin: 8

    ColumnLayout {
        id: column
        width: parent.width
        spacing: root.compact ? 12 : 16

        GridLayout {
            Layout.fillWidth: true
            columns: page.narrow ? 1 : 3
            columnSpacing: page.gap
            rowSpacing: page.gap
            uniformCellWidths: true

            Repeater {
                model: root.familyWelcome?.irisArrangements
                WelcomePoster {
                    id: choice
                    required property var modelData
                    Layout.preferredHeight: page.narrow ? 270 : Math.max(290, page.height - page.topMargin
                        - page.bottomMargin - effects.implicitHeight - column.spacing)
                    title: modelData.name
                    detail: modelData.description
                    badge: modelData.badge ?? ""
                    selected: root.familyWelcome?.effectiveIrisArrangement === modelData.id
                    onClicked: root.familyWelcome.applyIrisArrangement(modelData.id)
                    art: Component {
                        IrisArrangementArt {
                            values: choice.modelData.values
                            radius: choice.buttonRadius
                            head: page.headRoom
                            screen: page.root.focusedScreen
                        }
                    }
                    onWordsBottomChanged: page.measure()
                    Component.onCompleted: page.measure()
                }
                onItemAdded: page.measure()
                id: choices
            }
        }

        RowLayout {
            id: effects
            Layout.fillWidth: true
            spacing: 16
            WelcomeText {
                text: Translation.tr("Effects")
                font.pixelSize: root.welcomeFontBody
                font.weight: Font.DemiBold
                color: root.welcomeOnSurface
            }
            WelcomeSegmentedControl {
                Layout.fillWidth: true
                currentValue: root.effectivePerformancePreset
                options: root.performancePresets.map(preset => ({
                    displayName: preset.name, icon: preset.icon, value: preset.id
                }))
                onSelected: value => root.applyPerformancePreset(value)
            }
        }
    }

    property real headRoom: 104
    function measure(): void {
        let most = 0
        for (let i = 0; i < choices.count; i++)
            most = Math.max(most, choices.itemAt(i)?.wordsBottom ?? 0)
        if (most > 0) page.headRoom = Math.round(most + 18)
    }
}
