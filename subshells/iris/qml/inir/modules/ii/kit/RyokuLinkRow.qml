import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import "../../../services/ryoku/HiddenSettings.js" as Hidden

// Ryoku: the one row that stands where its own options were, found by their names too.
RippleButton {
    id: root

    property string page: ""
    property var names: []
    property string section: ""
    property int settingsSearchOptionId: -1

    Layout.fillWidth: true
    implicitHeight: Math.max(SettingsMaterialPreset.rowMinHeight, contentItem.implicitHeight + topPadding + bottomPadding)
    leftPadding: SettingsMaterialPreset.tilePaddingX
    rightPadding: SettingsMaterialPreset.tilePaddingX
    topPadding: SettingsMaterialPreset.tilePaddingY
    bottomPadding: SettingsMaterialPreset.tilePaddingY
    buttonRadius: SettingsMaterialPreset.rowOuterRadius
    colBackground: SettingsMaterialPreset.rowColor
    colBackgroundHover: SettingsMaterialPreset.rowHoverColor
    colRipple: SettingsMaterialPreset.rowPressColor
    pressScaleEnabled: false
    onClicked: Quickshell.execDetached(Hidden.command(root.page))

    function focusFromSettingsSearch(): void { root.forceActiveFocus() }

    Component.onCompleted: {
        let page = root.parent
        while (page && !page.hasOwnProperty("settingsPageIndex")) page = page.parent
        root.settingsSearchOptionId = SettingsSearchRegistry.registerOption({ control: root, pageIndex: page?.settingsPageIndex ?? -1,
            pageName: page?.settingsPageName ?? "", section: root.section, label: Translation.tr(Hidden.title(root.page)),
            description: Translation.tr("Set in Ryoku Settings"), keywords: root.names })
    }
    Component.onDestruction: SettingsSearchRegistry.unregisterControl(root)

    contentItem: RowLayout {
        spacing: SettingsMaterialPreset.tilePaddingX
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr(Hidden.title(root.page))
                wrapMode: Text.Wrap
                font.pixelSize: SettingsMaterialPreset.labelSize
                color: SettingsMaterialPreset.labelColor
            }
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Set in Ryoku Settings")
                wrapMode: Text.Wrap
                font.pixelSize: SettingsMaterialPreset.supportingSize
                color: SettingsMaterialPreset.supportingColor
            }
        }
        MaterialSymbol {
            text: "open_in_new"
            iconSize: SettingsMaterialPreset.iconSize
            color: SettingsMaterialPreset.supportingColor
        }
    }
}
