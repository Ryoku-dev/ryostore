pragma Singleton

import QtQuick
import Quickshell
import inir.services
import inir.modules.common

// What the shell's look can be, for every place that offers it (Settings' home, Effects, Edit Mode's panel).
Singleton {
    id: root

    readonly property var styles: [
        { value: "material", name: Translation.tr("Material"), line: Translation.tr("Tonal, soft, expressive") },
        { value: "cards", name: Translation.tr("Cards"), line: Translation.tr("Material in separate cards") },
        { value: "aurora", name: Translation.tr("Aurora"), line: Translation.tr("Frosted glass panels") },
        { value: "liquid", name: Translation.tr("Liquid"), line: Translation.tr("A lens over the wallpaper") },
        { value: "inir", name: Translation.tr("Shima"), line: Translation.tr("Terminal calm, lines and type") },
        { value: "angel", name: Translation.tr("Angel"), line: Translation.tr("Glass, offset shadows, gold") },
        { value: "regalia", name: Translation.tr("Regalia"), line: Translation.tr("Dark, ivory and gold") },
        { value: "zzz", name: Translation.tr("ZZZ"), line: Translation.tr("Poster plates, cut corners") },
        { value: "cookie", name: Translation.tr("Cookie"), line: Translation.tr("Expressive at its loudest") },
        { value: "editorial", name: Translation.tr("Editorial"), line: Translation.tr("Paper, ink and strong type") }
    ]

    readonly property var schemes: [
        { displayName: Translation.tr("Auto"), value: "auto" },
        { displayName: Translation.tr("Tonal"), value: "scheme-tonal-spot" },
        { displayName: Translation.tr("Vibrant"), value: "scheme-vibrant" },
        { displayName: Translation.tr("Expressive"), value: "scheme-expressive" },
        { displayName: Translation.tr("Neutral"), value: "scheme-neutral" },
        { displayName: Translation.tr("Mono"), value: "scheme-monochrome" }
    ]
    function wearScheme(type: string): void {
        Config.setNestedValue("appearance.palette.type", type)
        if (!ThemeService.isAutoTheme)
            MaterialThemeLoader.applySchemeVariant(MaterialThemeLoader.colorToHex(Appearance.m3colors.m3primary), type,
                Appearance.m3colors.darkmode ? "dark" : "light")
    }

    readonly property var blurBackends: [
        { displayName: Translation.tr("Style default"), value: "auto" },
        { displayName: Translation.tr("Wallpaper glass"), value: "wallpaper" },
        { displayName: Translation.tr("Compositor blur"), value: "compositor" },
        { displayName: Translation.tr("Off"), value: "off" }
    ]
}
