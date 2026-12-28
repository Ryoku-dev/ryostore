pragma ComponentBehavior: Bound
import QtQuick
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// What the desktop is made of, drawn: its mode, its material and its accent. Personalization opens with it and Colors
// keeps it, so the same rows are in both places.
WSettingsCard {
    id: root
    /// Off where the mode already stands above (a head with the desktop in it).
    property bool mode: true
    title: Translation.tr("Look")
    icon: "paint-bucket"

    WSettingsDrawn {
        visible: root.mode
        label: Translation.tr("Mode")
        art: "scheme"
        currentValue: Lattice.dark ? "dark" : "light"
        options: [
            { value: "light", displayName: Translation.tr("Light mode") },
            { value: "dark", displayName: Translation.tr("Dark mode") }
        ]
        onSelected: value => MaterialThemeLoader.setDarkMode(value === "dark")
    }
    WSettingsDrawn {
        label: Translation.tr("Material")
        description: Lattice.inheritedGlass ? Translation.tr("Take style from Material") : ""
        art: "material"
        enabled: !Lattice.inheritedGlass
        currentValue: Lattice.material
        options: [
            { value: "mica", displayName: "Mica" },
            { value: "acrylic", displayName: "Acrylic" },
            { value: "solid", displayName: Translation.tr("Solid") }
        ]
        onSelected: value => Config.setNestedValue("waffles.theming.material", value)
    }
    WSettingsDrawn {
        label: Translation.tr("Accent")
        art: "accent"
        currentValue: Lattice.accentSource
        options: [
            { value: "wallpaper", displayName: Translation.tr("Theme palette"), tone: Lattice.themeAccent },
            { value: "syrup", displayName: "Syrup", tone: Lattice.syrup },
            { value: "custom", displayName: Translation.tr("Custom"), tone: Lattice.customAccent }
        ]
        onSelected: value => Config.setNestedValue("waffles.theming.accent", value)
    }
    WSettingsTextField {
        visible: Lattice.accentSource === "custom"
        label: Translation.tr("Accent color")
        icon: "eyedropper"
        text: Config.options?.waffles?.theming?.customAccent ?? ""
        onEditingFinished: value => {
            if (/^#[0-9a-fA-F]{6}$/.test(value.trim()))
                Config.setNestedValue("waffles.theming.customAccent", value.trim())
        }
    }
}
