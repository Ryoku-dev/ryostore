import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.glyph
import inir.modules.ii.kit

ContentPage {
    id: root
    settingsPageIndex: 25
    settingsPageName: Translation.tr("Effects")
    property string activeSection: "glass"

    SettingsTaskNavigator {
        icon: "blur_on"
        title: Translation.tr("Effects")
        description: Translation.tr("Choose the rendering policy first, then override only the areas that need different behavior.")
        summary: Translation.tr("Glass · per-area policy · motion")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        searchAliases: ({
            "motion and power": "motion",
            "blur and glass": "glass",
            "glyph effect": "glyphs"
        })
        options: [
            { displayName: Translation.tr("Glass"), icon: "blur_on", value: "glass" },
            { displayName: Translation.tr("Glyphs"), icon: "grain", value: "glyphs" },
            { displayName: Translation.tr("Areas"), icon: "tune", value: "areas" },
            { displayName: Translation.tr("Motion"), icon: "animation", value: "motion" }
        ]
    }

    readonly property var backendOptions: StyleChoices.blurBackends
    readonly property var areaDescriptors: [
        { key: "bar", icon: "toast", label: Translation.tr("Bars") },
        { key: "dock", icon: "dock_to_bottom", label: Translation.tr("Dock") },
        { key: "panels", icon: "side_navigation", label: Translation.tr("Panels and popups") },
        { key: "islands", icon: "blur_on", label: Translation.tr("Islands and Ricelin") },
        { key: "widgets", icon: "widgets", label: Translation.tr("Desktop widgets") }
    ]

    SettingsTaskLoader {
        requested: root.activeSection === "glass"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "glass"
        expanded: true
        icon: "blur_on"
        title: Translation.tr("Blur and glass")
        SettingsGroup {
            RowLayout {
                Layout.fillWidth: true
                spacing: Appearance.sizes.spacingMedium
                MaterialSymbol {
                    text: "auto_awesome"
                    iconSize: Appearance.font.pixelSize.larger
                    color: Appearance.colors.colPrimary
                }
                StyledText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: Translation.tr("Default blur backend")
                    wrapMode: Text.Wrap
                }
                SettingResetMark { setting: "performance.blurBackend" }
                StyledComboBox {
                    // Keep the selector readable at the Settings minimum width
                    // while letting it breathe in the normal window size.
                    Layout.preferredWidth: Math.min(210, Math.max(140, root.width * 0.38))
                    model: root.backendOptions
                    textRole: "displayName"
                    currentIndex: Math.max(0, root.backendOptions.findIndex(o => o.value === (Config.options?.performance?.blurBackend ?? "auto")))
                    onActivated: index => Config.setNestedValue("performance.blurBackend", root.backendOptions[index].value)
                }
            }
            SettingsSwitch {
                setting: "performance.compositorBlur"
                visible: Appearance.nativeBlurSupported
                buttonIcon: "blur_on"
                text: Translation.tr("Allow compositor blur")
                checked: Config.options?.performance?.compositorBlur ?? true
                onCheckedChanged: Config.setNestedValue("performance.compositorBlur", checked)
            }
            ConfigSpinBox {
                setting: "material.glassOpacity"
                icon: "opacity"
                text: Translation.tr("Background opacity (%)")
                description: Translation.tr("How solid the glass tint is. Text and icons stay fully opaque.")
                from: 15; to: 100; stepSize: 5
                value: Config.options.material.glassOpacity
                enabled: Appearance.nativeBlurSupported
                    && (Config.options?.performance?.compositorBlur ?? true)
                onValueModified: Config.setNestedValue("material.glassOpacity", value)
            }
            ConfigSpinBox {
                setting: "material.glassEdge"
                icon: "border_outer"
                text: Translation.tr("Edge light (%)")
                description: Translation.tr("How bright the thin line around glass surfaces is.")
                from: 0; to: 60; stepSize: 2
                value: Config.options.material.glassEdge
                enabled: Appearance.nativeBlurSupported
                    && (Config.options?.performance?.compositorBlur ?? true)
                onValueModified: Config.setNestedValue("material.glassEdge", value)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "areas"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "areas"
        expanded: true
        icon: "tune"
        title: Translation.tr("Per-area overrides")
        SettingsGroup {
            Repeater {
                model: root.areaDescriptors
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Appearance.sizes.spacingMedium
                    MaterialSymbol {
                        text: modelData.icon
                        iconSize: Appearance.font.pixelSize.larger
                        color: Appearance.colors.colPrimary
                    }
                    StyledText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: modelData.label
                        wrapMode: Text.Wrap
                    }
                    SettingResetMark { setting: "performance.blurAreas." + modelData.key }
                    StyledComboBox {
                        Layout.preferredWidth: Math.min(210, Math.max(140, root.width * 0.38))
                        readonly property var options: [{ displayName: Translation.tr("Inherit"), value: "inherit" }].concat(root.backendOptions)
                        model: options
                        textRole: "displayName"
                        currentIndex: Math.max(0, options.findIndex(o => o.value === (Config.options?.performance?.blurAreas?.[modelData.key] ?? "inherit")))
                        onActivated: index => Config.setNestedValue("performance.blurAreas." + modelData.key, options[index].value)
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "motion"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "motion"
        expanded: true
        icon: "animation"
        title: Translation.tr("Motion and power")
        SettingsGroup {
            SettingsSwitch {
                setting: "performance.reduceAnimations"
                buttonIcon: "animation"
                text: Translation.tr("Reduce animations")
                checked: Config.options?.performance?.reduceAnimations ?? false
                onCheckedChanged: Config.setNestedValue("performance.reduceAnimations", checked)
            }
            SettingsSwitch {
                setting: "performance.lowPower"
                buttonIcon: "energy_savings_leaf"
                text: Translation.tr("Low power effects")
                checked: Config.options?.performance?.lowPower ?? false
                onCheckedChanged: Config.setNestedValue("performance.lowPower", checked)
            }
            SettingsSwitch {
                setting: "performance.memoryWarningNotification"
                buttonIcon: "memory"
                text: Translation.tr("Notify when a restart would free memory")
                checked: Config.options?.performance?.memoryWarningNotification ?? false
                onCheckedChanged: Config.setNestedValue("performance.memoryWarningNotification", checked)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.activeSection === "glyphs"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "glyphs"
        expanded: true
        icon: "grain"
        title: Translation.tr("Glyph effect")
        SettingsGroup {
            SettingsSwitch {
                setting: "appearance.imageDust"
                buttonIcon: "grain"
                text: Translation.tr("Glyphs under the pointer")
                description: Translation.tr("Pictures and covers come apart into glyphs where you point.")
                checked: Config.options?.appearance?.imageDust ?? false
                onCheckedChanged: Config.setNestedValue("appearance.imageDust", checked)
            }
            ContentSubsection {
                visible: Config.options?.appearance?.imageDust ?? false
                title: Translation.tr("Made of")
                GlyphHandPicker {
                    setting: "appearance.glyph.hand"
                    currentValue: Config.options?.appearance?.glyph?.hand ?? "auto"
                    onSelected: value => Config.setNestedValue("appearance.glyph.hand", value)
                }
            }
            ConfigSpinBox {
                visible: Config.options?.appearance?.imageDust ?? false
                setting: "appearance.glyph.reach"
                icon: "open_in_full"
                text: Translation.tr("Reach") + " (%)"
                description: Translation.tr("How far the glyphs spread from the pointer.")
                from: 40; to: 160; stepSize: 10
                value: Math.round((Config.options?.appearance?.glyph?.reach ?? 1) * 100)
                onValueModified: Config.setNestedValue("appearance.glyph.reach", value / 100)
            }
        }
    }
        }
    }
}
