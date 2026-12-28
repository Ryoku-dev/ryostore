pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 26
    pageTitle: Translation.tr("Fonts")
    pageIcon: "text-font"
    pageDescription: Translation.tr("Font family and scale")

    // Waffle Typography card
    WSettingsCard {
        title: Translation.tr("Waffle Typography")
        icon: "auto"

        WText {
            Layout.fillWidth: true
            Layout.leftMargin: 0
            Layout.rightMargin: 0
            text: Translation.tr("These settings only affect the Windows 11 (Waffle) style panels.")
            font.pixelSize: Looks.font.pixelSize.small
            color: Looks.colors.subfg
            wrapMode: Text.WordWrap
        }

        WSettingsDropdown {
            label: Translation.tr("Font family")
            icon: "auto"
            description: Translation.tr("Font used in Waffle panels")
            currentValue: Config.options?.waffles?.theming?.font?.family ?? "Noto Sans"
            options: [
                {
                    value: "Segoe UI Variable",
                    displayName: "Segoe UI"
                },
                {
                    value: "Inter",
                    displayName: "Inter"
                },
                {
                    value: "Roboto",
                    displayName: "Roboto"
                },
                {
                    value: "Noto Sans",
                    displayName: "Noto Sans"
                },
                {
                    value: "Ubuntu",
                    displayName: "Ubuntu"
                }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.theming.font.family", newValue)
        }

        WSettingsSwitch {
            setting: "appearance.typography.syncWithSystem" // Ryoku: see WSettingsRow
            label: Translation.tr("Apps use this font")
            icon: "apps"
            description: Translation.tr("Your apps' text follows the font the shell shows.")
            checked: Config.options?.appearance?.typography?.syncWithSystem ?? true
            onToggled: checked => Config.setNestedValue("appearance.typography.syncWithSystem", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Font scale")
            icon: "auto"
            description: Translation.tr("Scale all text in Waffle panels")
            suffix: "%"
            from: 80
            to: 150
            stepSize: 5
            value: Math.round((Config.options?.waffles?.theming?.font?.scale ?? 1.0) * 100)
            onValueChanged: Config.setNestedValue("waffles.theming.font.scale", value / 100.0)
        }
    }
}
