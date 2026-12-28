pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.common
import inir.modules.common.glyph
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 16
    pageTitle: Translation.tr("Effects")
    pageIcon: "eye"
    pageDescription: Translation.tr("Blur, glass, motion and rendering policy")

    readonly property var backendOptions: [
        { displayName: Translation.tr("Style default"), value: "auto" },
        { displayName: Translation.tr("Wallpaper glass"), value: "wallpaper" },
        { displayName: Translation.tr("Compositor blur"), value: "compositor" },
        { displayName: Translation.tr("Off"), value: "off" }
    ]
    readonly property var areaDescriptors: [
        { key: "bar", icon: "desktop", label: Translation.tr("Bars") },
        { key: "dock", icon: "apps", label: Translation.tr("Dock") },
        { key: "panels", icon: "panel-left-expand", label: Translation.tr("Panels and popups") },
        { key: "islands", icon: "paint-bucket", label: Translation.tr("Islands and Ricelin") },
        { key: "widgets", icon: "board", label: Translation.tr("Desktop widgets") }
    ]

    WSettingsCard {
        title: Translation.tr("Glyph effect")
        icon: "sparkle"
        WSettingsSwitch {
            label: Translation.tr("Illustrated empty states")
            icon: "image"
            checked: Config.options?.waffles?.tweaks?.illustratedEmptyStates ?? false
            onToggled: checked => Config.setNestedValue("waffles.tweaks.illustratedEmptyStates", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Glyphs under the pointer")
            description: Translation.tr("Pictures and covers come apart into glyphs where you point.")
            icon: "sparkle"
            checked: Config.options?.appearance?.imageDust ?? false
            onToggled: checked => Config.setNestedValue("appearance.imageDust", checked)
        }
        WSettingsDrawn {
            visible: Config.options?.appearance?.imageDust ?? false
            label: Translation.tr("Made of")
            description: Translation.tr("What a picture comes apart into.")
            art: "glyph"
            currentValue: Config.options?.appearance?.glyph?.hand ?? "auto"
            options: Glyph.choices.map(choice => ({ displayName: choice.name, value: choice.value }))
            onSelected: value => Config.setNestedValue("appearance.glyph.hand", value)
        }
        WSettingsSpinBox {
            visible: Config.options?.appearance?.imageDust ?? false
            label: Translation.tr("Reach")
            description: Translation.tr("How far the glyphs spread from the pointer.")
            icon: "options"
            from: 40
            to: 160
            stepSize: 10
            suffix: " %"
            value: Math.round((Config.options?.appearance?.glyph?.reach ?? 1) * 100)
            onValueChanged: if (value !== Math.round((Config.options?.appearance?.glyph?.reach ?? 1) * 100)) Config.setNestedValue("appearance.glyph.reach", value / 100)
        }
    }

    WSettingsCard {
        title: Translation.tr("Blur and glass")
        icon: "options"
        WSettingsDropdown {
            label: Translation.tr("Default blur backend")
            icon: "server"
            currentValue: Config.options?.performance?.blurBackend ?? "auto"
            options: root.backendOptions
            onSelected: value => Config.setNestedValue("performance.blurBackend", value)
        }
        WSettingsSwitch {
            visible: Appearance.nativeBlurSupported
            label: Translation.tr("Allow compositor blur")
            icon: "eye"
            checked: Config.options?.performance?.compositorBlur ?? true
            onToggled: checked => Config.setNestedValue("performance.compositorBlur", checked)
        }
    }

    WSettingsCard {
        title: Translation.tr("Per-area overrides")
        icon: "settings-cog-multiple"
        Repeater {
            model: root.areaDescriptors
            delegate: WSettingsDropdown {
                required property var modelData
                label: modelData.label
                icon: modelData.icon
                currentValue: Config.options?.performance?.blurAreas?.[modelData.key] ?? "inherit"
                options: [{ displayName: Translation.tr("Inherit"), value: "inherit" }].concat(root.backendOptions)
                onSelected: value => Config.setNestedValue("performance.blurAreas." + modelData.key, value)
            }
        }
    }

    WSettingsCard {
        title: Translation.tr("Motion and power")
        icon: "settings-cog-multiple"
        WSettingsSwitch {
            label: Translation.tr("Reduce animations")
            icon: "eye-off"
            checked: Config.options?.performance?.reduceAnimations ?? false
            onToggled: checked => Config.setNestedValue("performance.reduceAnimations", checked)
        }
        WSettingsSwitch {
            setting: "performance.lowPower" // Ryoku: see WSettingsRow
            label: Translation.tr("Low power effects")
            icon: "leaf-two"
            checked: Config.options?.performance?.lowPower ?? false
            onToggled: checked => Config.setNestedValue("performance.lowPower", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Notify when a restart would free memory")
            icon: "alert"
            checked: Config.options?.performance?.memoryWarningNotification ?? false
            onToggled: checked => Config.setNestedValue("performance.memoryWarningNotification", checked)
        }
    }
}
