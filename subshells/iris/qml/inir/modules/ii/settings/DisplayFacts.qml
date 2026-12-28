pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit

ColumnLayout {
    id: root

    required property var out
    readonly property var facts: CompositorConfig.displayFacts(root.out)
    readonly property real inches: CompositorConfig.inchesOf(root.out)
    readonly property string subtitle: [CompositorConfig.screenName(root.out) === String(root.out?.name ?? "") ? "" : String(root.out?.name ?? ""),
        root.inches > 0 ? `${root.inches.toFixed(1)}″` : ""].filter(part => part.length > 0).join(" · ")

    Layout.fillWidth: true
    visible: root.out !== null
    spacing: SettingsMaterialPreset.tilePaddingY

    Timer {
        interval: CompositorConfig.watchEvery
        repeat: true
        triggeredOnStart: true
        running: root.visible && root.out !== null
        onTriggered: CompositorConfig.watchDisplays()
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: SettingsMaterialPreset.tilePaddingX

        MaterialSymbol {
            Layout.preferredWidth: SettingsMaterialPreset.iconSize
            text: "monitor"
            iconSize: SettingsMaterialPreset.iconSize
            color: SettingsMaterialPreset.supportingColor
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: CompositorConfig.screenName(root.out)
                font.pixelSize: SettingsMaterialPreset.labelSize
                color: SettingsMaterialPreset.labelColor
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                visible: text.length > 0
                text: root.subtitle
                font.pixelSize: SettingsMaterialPreset.supportingSize
                color: SettingsMaterialPreset.supportingColor
                elide: Text.ElideRight
            }
        }
    }

    GridLayout {
        id: grid
        Layout.fillWidth: true
        Layout.leftMargin: SettingsMaterialPreset.iconSize + SettingsMaterialPreset.tilePaddingX
        visible: root.facts.length > 0
        columns: Math.max(1, Math.min(3, Math.floor(grid.width / Math.round(180 * Appearance.fontSizeScale))))
        columnSpacing: SettingsMaterialPreset.tilePaddingX
        rowSpacing: SettingsMaterialPreset.tilePaddingY

        Repeater {
            model: ScriptModel { values: root.facts; objectProp: "key" }
            ColumnLayout {
                id: fact
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.alignment: Qt.AlignTop
                spacing: 2
                StyledText {
                    Layout.fillWidth: true
                    text: fact.modelData.label
                    font.pixelSize: SettingsMaterialPreset.supportingSize
                    color: SettingsMaterialPreset.supportingColor
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    text: fact.modelData.value
                    font.pixelSize: SettingsMaterialPreset.labelSize
                    font.features: ({ "tnum": 1 })
                    color: SettingsMaterialPreset.labelColor
                    wrapMode: Text.WordWrap
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: fact.modelData.status
                    font.pixelSize: SettingsMaterialPreset.supportingSize
                    color: fact.modelData.state === "active" ? SettingsMaterialPreset.accentColor
                        : fact.modelData.state === "refused" ? Appearance.colors.colTertiary : SettingsMaterialPreset.supportingColor
                    elide: Text.ElideRight
                }
            }
        }
    }

    Repeater {
        model: ScriptModel { values: root.facts.filter(fact => fact.note.length > 0); objectProp: "key" }
        SettingsNote {
            required property var modelData
            Layout.leftMargin: SettingsMaterialPreset.iconSize + SettingsMaterialPreset.tilePaddingX
            text: modelData.note
        }
    }
}
