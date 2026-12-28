import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.ii.dashboard

ContentPage {
    id: root
    settingsPageIndex: 16
    settingsPageName: Translation.tr("Dashboard")

    property bool isIiActive: (Config.options?.panelFamily ?? "ii") === "ii"
    property string activeSection: "general"

    SettingsTaskNavigator {
        visible: root.isIiActive
        icon: "space_dashboard"
        title: Translation.tr("Dashboard")
        description: Translation.tr("Set the dashboard behavior first, then tune its visual density or arrange its cards.")
        summary: Translation.tr("Behavior · appearance · layout")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        options: [
            { displayName: Translation.tr("General"), icon: "tune", value: "general" },
            { displayName: Translation.tr("Appearance"), icon: "palette", value: "appearance" },
            { displayName: Translation.tr("Layout"), icon: "widgets", value: "layout" }
        ]
    }

    SettingsCardSection {
        visible: !root.isIiActive
        expanded: true
        icon: "info"
        title: Translation.tr("Not Active")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("The dashboard only applies when using the Material (ii) panel style. Go to Modules → Panel Style to switch.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.small
                wrapMode: Text.WordWrap
            }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && root.activeSection === "general"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "general"
        expanded: true
        icon: "space_dashboard"
        title: Translation.tr("General")

        SettingsGroup {
            ConfigSwitch {
                setting: "material.dashboard.enable"
                text: Translation.tr("Enable dashboard")
                description: Translation.tr("Centered hub with clock, notifications, media, weather and more")
                checked: Config.options?.material?.dashboard?.enable ?? true
                onCheckedChanged: Config.setNestedValue("material.dashboard.enable", checked)
            }
            ConfigSwitch {
                setting: "material.dashboard.showHeader"
                text: Translation.tr("Show header")
                description: Translation.tr("Uptime chip and quick action buttons at the top")
                checked: Config.options?.material?.dashboard?.showHeader ?? true
                onCheckedChanged: Config.setNestedValue("material.dashboard.showHeader", checked)
            }
            ConfigSwitch {
                setting: "material.dashboard.showPowerButtons"
                text: Translation.tr("Show power buttons")
                description: Translation.tr("Lock and session buttons in the header")
                enabled: Config.options?.material?.dashboard?.showHeader ?? true
                checked: Config.options?.material?.dashboard?.showPowerButtons ?? true
                onCheckedChanged: Config.setNestedValue("material.dashboard.showPowerButtons", checked)
            }
            ConfigSwitch {
                setting: "material.dashboard.keepLoaded"
                text: Translation.tr("Keep loaded in memory")
                description: Translation.tr("Faster opening at the cost of RAM")
                checked: Config.options?.material?.dashboard?.keepLoaded ?? false
                onCheckedChanged: Config.setNestedValue("material.dashboard.keepLoaded", checked)
            }
            ConfigSpinBox {
                setting: "material.dashboard.widthRatio"
                text: Translation.tr("Panel width (% of screen)")
                value: Math.round((Config.options?.material?.dashboard?.widthRatio ?? 0.62) * 100)
                from: 40
                to: 90
                stepSize: 2
                onValueModified: Config.setNestedValue("material.dashboard.widthRatio", value / 100)
            }
        }

        ContentSubsection {
            title: Translation.tr("Welcome subtitle")
            MaterialTextField {
                setting: "material.dashboard.subtitle"
                Layout.fillWidth: true
                placeholderText: Translation.tr("Custom phrase under the greeting (optional)")
                text: Config.options?.material?.dashboard?.subtitle ?? ""
                onTextChanged: {
                    Qt.callLater(() => {
                        Config.setNestedValue("material.dashboard.subtitle", text)
                    });
                }
            }
        }

        ContentSubsection {
            title: Translation.tr("GitHub username")
            MaterialTextField {
                setting: "material.dashboard.github.username"
                Layout.fillWidth: true
                placeholderText: Translation.tr("e.g. octocat")
                text: Config.options?.material?.dashboard?.github?.username ?? ""
                onTextChanged: {
                    Qt.callLater(() => {
                        Config.setNestedValue("material.dashboard.github.username", text)
                    });
                }
            }
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Powers the “GitHub activity” widget above. Leave empty to disable the contribution graph.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }
        }

        SettingsGroup {
            RowLayout {
                spacing: 6
                Layout.fillWidth: true
                MaterialSymbol {
                    text: "keyboard_command_key"
                    iconSize: Appearance.font.pixelSize.small
                    color: Appearance.colors.colSubtext
                }
                StyledText {
                    Layout.fillWidth: true
                    text: Translation.tr("Toggle with a keybinding running: %1").arg("ryoku-shell ipc call dashboard toggle") // Ryoku
                    color: Appearance.colors.colSubtext
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && root.activeSection === "appearance"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "appearance"
        expanded: true
        icon: "palette"
        title: Translation.tr("Appearance")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Responsive layout")
                ConfigSelectionArray {
                    setting: "material.dashboard.appearance.layout"
                    currentValue: Config.options?.material?.dashboard?.appearance?.layout ?? "auto"
                    options: [
                        { displayName: Translation.tr("Automatic"), icon: "fit_screen", value: "auto" },
                        { displayName: Translation.tr("Columns"), icon: "view_column", value: "columns" },
                        { displayName: Translation.tr("Stacked"), icon: "view_agenda", value: "stack" }
                    ]
                    onSelected: value => Config.setNestedValue("material.dashboard.appearance.layout", value)
                }
            }
            ContentSubsection {
                title: Translation.tr("Density")
                ConfigSelectionArray {
                    setting: "material.dashboard.appearance.density"
                    currentValue: Config.options?.material?.dashboard?.appearance?.density ?? "comfortable"
                    onSelected: newValue => Config.setNestedValue("material.dashboard.appearance.density", newValue)
                    options: [
                        { displayName: Translation.tr("Comfortable"), icon: "expand", value: "comfortable" },
                        { displayName: Translation.tr("Compact"), icon: "compress", value: "compact" }
                    ]
                }
            }
            ConfigSpinBox {
                setting: "material.dashboard.appearance.cardOpacity"
                text: Translation.tr("Card opacity (%)")
                value: Math.round((Config.options?.material?.dashboard?.appearance?.cardOpacity ?? 1) * 100)
                from: 30
                to: 100
                stepSize: 5
                onValueModified: Config.setNestedValue("material.dashboard.appearance.cardOpacity", value / 100)
            }
            ConfigSwitch {
                setting: "material.dashboard.appearance.showCardTitles"
                text: Translation.tr("Show card titles")
                description: Translation.tr("Icon and name header on each widget card")
                checked: Config.options?.material?.dashboard?.appearance?.showCardTitles ?? true
                onCheckedChanged: Config.setNestedValue("material.dashboard.appearance.showCardTitles", checked)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isIiActive && root.activeSection === "layout"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "layout"
        expanded: true
        icon: "widgets"
        title: Translation.tr("Widgets & layout")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Presets")
                DashLayoutPresets {}
            }
            DashLayoutEditor {
                Layout.fillWidth: true
            }
        }
    }
        }
    }
}
