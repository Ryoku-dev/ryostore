pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.shared.background.widgets

// How every widget looks, at once, and the wallpaper under them: the rows that mean something on the desktop as it is.
StyledFlickable {
    id: root

    contentWidth: width
    contentHeight: column.implicitHeight + 12
    clip: true

    readonly property var borrowed: DesktopWidgetOptions.batchRows(["iris.material", "iris.opacity", ...DesktopWidgetOptions.batchPrism])

    function option(path: string, fallback: var): var {
        void Config.revision
        return Config.getNestedValue(path, fallback)
    }

    component EverySwitch: SettingsSwitch {
        id: everySwitch
        property string key
        readonly property string shared: DesktopWidgetOptions.everyState(everySwitch.key)
        enableSettingsSearch: false
        autoToggle: false
        visible: everySwitch.shared !== ""
        checked: everySwitch.shared === "true"
        description: everySwitch.shared === "mixed" ? Translation.tr("Mixed") : ""
        onToggledByUser: next => DesktopWidgetOptions.setEvery(everySwitch.key, next)
    }
    component EveryRange: MaterialEditRange {
        id: everyRange
        property string key
        property real factor: 1
        property real fallback: 0
        readonly property string shared: DesktopWidgetOptions.everyState(everyRange.key)
        visible: everyRange.shared !== ""
        revertPath: DesktopWidgetOptions.batchId(everyRange.key)
        applyOnRelease: true
        mixed: everyRange.shared === "mixed"
        value: everyRange.mixed || everyRange.shared === "" ? everyRange.fallback : Math.round(Number(everyRange.shared) * everyRange.factor)
        onPicked: next => DesktopWidgetOptions.setEvery(everyRange.key, next / everyRange.factor)
    }
    component PathSwitch: SettingsSwitch {
        id: pathSwitch
        property string path
        setting: pathSwitch.path
        enableSettingsSearch: false
        autoToggle: false
        checked: Boolean(root.option(pathSwitch.path, false))
        onToggledByUser: next => {
            DesktopEditHistory.trackBasePaths([pathSwitch.path])
            Config.setNestedValue(pathSwitch.path, next)
        }
    }
    component PathRange: MaterialEditRange {
        id: pathRange
        property string path
        property real fallback: 0
        value: Number(root.option(pathRange.path, pathRange.fallback))
        revertPath: pathRange.path
        onPicked: next => {
            DesktopEditHistory.rememberOption(pathRange.path, "", "", [pathRange.path], pathRange.path)
            Config.setNestedValue(pathRange.path, Math.round(next))
        }
    }

    readonly property string palette: {
        let common = ""
        for (const key of DesktopWidgetRegistry.paletteKeys) {
            const roles = ["primary", "secondary", "tertiary"].map(role => String(root.option("background.widgets." + key + ".palette." + role, role)))
            const worn = roles.join() === "primary,secondary,tertiary" ? "balanced" : roles.every(role => role === roles[0]) ? roles[0] : "mixed"
            if (common.length > 0 && worn !== common) return "mixed"
            common = worn
        }
        return common
    }
    function wearPalette(preset: string): void {
        const values = {}
        for (const key of DesktopWidgetRegistry.paletteKeys) {
            for (const role of ["primary", "secondary", "tertiary"])
                values["background.widgets." + key + ".palette." + role] = preset === "balanced" ? role : preset
            values["background.widgets." + key + ".palette.signal"] = "signal"
            values["background.widgets." + key + ".palette.surface"] = "surface"
        }
        DesktopEditHistory.trackBasePaths(Object.keys(values))
        Config.setNestedValues(values)
    }

    ColumnLayout {
        id: column
        width: root.width
        spacing: 16

        SettingsCardSection {
            enableSettingsSearch: false
            icon: "widgets"
            title: Translation.tr("Every widget")
            SettingsGroup {
                MaterialEditTile {
                    icon: "palette"
                    text: Translation.tr("Design")
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: DesktopWidgetDesign.shared
                        options: DesktopWidgetDesign.choices.map(choice => ({ displayName: Translation.tr(choice.label), icon: choice.icon, value: choice.value }))
                        onSelected: next => DesktopWidgetDesign.apply(next)
                    }
                }
                MaterialEditTile {
                    icon: "colors"
                    text: Translation.tr("Colors")
                    valueText: root.palette === "mixed" ? Translation.tr("Mixed") : ""
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: root.palette
                        options: [
                            { displayName: Translation.tr("Default"), value: "balanced" },
                            { displayName: Translation.tr("Primary"), value: "primary" },
                            { displayName: Translation.tr("Secondary"), value: "secondary" },
                            { displayName: Translation.tr("Tertiary"), value: "tertiary" }
                        ]
                        onSelected: next => root.wearPalette(next)
                    }
                }
                MaterialEditTile {
                    id: ink
                    readonly property string shared: DesktopWidgetOptions.everyState("colorMode")
                    visible: ink.shared !== ""
                    icon: "format_color_text"
                    text: Translation.tr("Ink")
                    valueText: ink.shared === "mixed" ? Translation.tr("Mixed") : ""
                    ConfigSelectionArray {
                        enableSettingsSearch: false
                        currentValue: ink.shared
                        options: [
                            { displayName: Translation.tr("Auto"), icon: "contrast", value: "auto" },
                            { displayName: Translation.tr("Light ink"), icon: "light_mode", value: "light" },
                            { displayName: Translation.tr("Dark ink"), icon: "dark_mode", value: "dark" }
                        ]
                        onSelected: next => DesktopWidgetOptions.setEvery("colorMode", next)
                    }
                }
            }
            SettingsGroup {
                visible: ["showBackground", "cornerRadius", "showBorder"].some(key => DesktopWidgetOptions.everyState(key) !== "")
                EverySwitch { key: "showBackground"; buttonIcon: "crop_square"; text: Translation.tr("Background") }
                EveryRange { key: "backgroundOpacity"; factor: 100; fallback: 16; stepSize: 2; icon: "opacity"; text: Translation.tr("Background strength") }
                EverySwitch { key: "useBlur"; buttonIcon: "blur_on"; text: Translation.tr("Blur background") }
                EveryRange { key: "blurStrength"; fallback: 100; to: 150; stepSize: 5; icon: "blur_medium"; text: Translation.tr("Blur strength") }
                EveryRange { key: "cornerRadius"; fallback: -1; from: -1; to: 48; unit: "px"; lowLabel: Translation.tr("Theme"); icon: "rounded_corner"; text: Translation.tr("Corners") }
                EverySwitch { key: "showBorder"; buttonIcon: "border_style"; text: Translation.tr("Outline") }
                EveryRange { key: "borderOpacity"; factor: 100; fallback: 8; stepSize: 2; icon: "border_color"; text: Translation.tr("Outline strength") }
                EveryRange { key: "borderWidth"; fallback: 1; to: 8; unit: "px"; icon: "line_weight"; text: Translation.tr("Outline width") }
            }
            SettingsGroup {
                EveryRange { key: "widgetOpacity"; fallback: 100; from: 10; stepSize: 5; icon: "visibility"; text: Translation.tr("Opacity") }
                EveryRange { key: "dim"; stepSize: 5; icon: "brightness_6"; text: Translation.tr("Dimming") }
                PathRange { path: "background.widgets.dynamicOpacity"; stepSize: 10; icon: "visibility_off"; text: Translation.tr("Fade with windows"); lowLabel: Translation.tr("Off") }
                EveryRange { key: "widgetScale"; fallback: 100; from: 50; to: 200; stepSize: 10; icon: "aspect_ratio"; text: Translation.tr("Scale") }
                EverySwitch { key: "locked"; buttonIcon: "lock"; text: Translation.tr("Lock position") }
            }
        }

        SettingsCardSection {
            visible: root.borrowed.length > 0
            enableSettingsSearch: false
            icon: "blur_on"
            title: "Shima / Prism"
            WidgetOptionList { specs: root.borrowed }
        }

        SettingsCardSection {
            enableSettingsSearch: false
            icon: "wallpaper"
            title: Translation.tr("Wallpaper")
            SettingsGroup {
                PathSwitch { path: "background.effects.enableBlur"; buttonIcon: "blur_on"; text: Translation.tr("Enable wallpaper blur"); description: Translation.tr("Blur the wallpaper when windows are present") }
                PathRange { path: "background.effects.blurRadius"; visible: Boolean(root.option("background.effects.enableBlur", false)); stepSize: 2; unit: "px"; icon: "blur_medium"; text: Translation.tr("Blur radius") }
                PathRange { path: "background.effects.dim"; stepSize: 5; icon: "brightness_6"; text: Translation.tr("Dim overlay (%)") }
                PathRange { path: "background.effects.dynamicDim"; stepSize: 5; icon: "brightness_low"; text: Translation.tr("Extra dim when windows (%)") }
            }
        }
    }
}
