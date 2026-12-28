pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit

// The look the whole shell wears, seen on the desktop while it changes: light or dark, its colours, its style, its glass.
StyledFlickable {
    id: root

    contentWidth: width
    contentHeight: column.implicitHeight + 12
    clip: true

    readonly property bool glassLive: Appearance.nativeBlurSupported && (Config.options?.performance?.compositorBlur ?? true)

    ColumnLayout {
        id: column
        width: root.width
        spacing: 16

        SettingsCardSection {
            enableSettingsSearch: false
            icon: "palette"
            title: Translation.tr("Style")
            SettingsGroup {
                MaterialEditTile {
                    icon: "contrast"
                    text: Translation.tr("Mode")
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: Appearance.m3colors.darkmode ? "dark" : "light"
                        options: [
                            { displayName: Translation.tr("Light"), icon: "light_mode", value: "light" },
                            { displayName: Translation.tr("Dark"), icon: "dark_mode", value: "dark" }
                        ]
                        onSelected: next => MaterialThemeLoader.setDarkMode(next === "dark")
                    }
                }
                MaterialEditTile {
                    icon: "colorize"
                    text: Translation.tr("Color")
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: Config.options?.appearance?.palette?.type ?? "auto"
                        options: StyleChoices.schemes
                        onSelected: next => StyleChoices.wearScheme(next)
                    }
                }
                MaterialEditTile {
                    icon: "style"
                    text: Translation.tr("Style")
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: Config.options?.material?.style?.globalStyle ?? "material"
                        options: StyleChoices.styles.map(style => ({ displayName: style.name, value: style.value }))
                        onSelected: next => ThemeService.setGlobalStyle(next)
                    }
                }
            }
        }

        SettingsCardSection {
            enableSettingsSearch: false
            icon: "blur_on"
            visible: Appearance.nativeBlurSupported
            title: Translation.tr("Blur and glass")
            SettingsGroup {
                SettingsSwitch {
                    setting: "performance.compositorBlur"
                    enableSettingsSearch: false
                    autoToggle: false
                    visible: Appearance.nativeBlurSupported
                    buttonIcon: "blur_on"
                    text: Translation.tr("Allow compositor blur")
                    checked: Config.options?.performance?.compositorBlur ?? true
                    onToggledByUser: next => Config.setNestedValue("performance.compositorBlur", next)
                }
                MaterialEditRange {
                    visible: root.glassLive
                    icon: "opacity"
                    text: Translation.tr("Background opacity (%)")
                    from: 15; to: 100; stepSize: 5
                    value: Config.options.material.glassOpacity
                    onPicked: next => Config.setNestedValue("material.glassOpacity", Math.round(next))
                }
                MaterialEditRange {
                    visible: root.glassLive
                    icon: "border_outer"
                    text: Translation.tr("Edge light (%)")
                    from: 0; to: 60; stepSize: 2
                    value: Config.options.material.glassEdge
                    onPicked: next => Config.setNestedValue("material.glassEdge", Math.round(next))
                }
            }
        }
    }
}
