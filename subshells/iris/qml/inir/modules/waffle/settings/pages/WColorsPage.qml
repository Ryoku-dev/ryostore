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
    settingsPageIndex: 24
    pageTitle: Translation.tr("Colors")
    pageIcon: "color"
    pageDescription: Translation.tr("Mode, accent and wallpaper palette")

    WSettingsRow {
        icon: "dark-theme"
        label: Translation.tr("Themes")
        description: ThemePresets.getPreset(ThemeService.currentTheme)?.name ?? ""
        clickable: true
        showChevron: true
        onClicked: root.navigateRequested(4)
        control: Component {
            Row {
                spacing: Lattice.space2
                Repeater {
                    model: [Lattice.accent, Appearance.m3colors.m3secondary, Appearance.m3colors.m3tertiary, Lattice.panel, Lattice.text]
                    Rectangle {
                        required property color modelData
                        width: Lattice.s(24)
                        height: width
                        radius: Lattice.radiusControl
                        color: modelData
                        border.width: 1
                        border.color: Lattice.strokeSurface
                    }
                }
            }
        }
    }

    WSettingsSwitch {
        setting: "appearance.wallpaperTheming.enableAppsAndShell" // Ryoku: see WSettingsRow
        label: Translation.tr("Generate colors from wallpaper")
        icon: "image"
        checked: ThemeService.isAutoTheme && (Config.options?.appearance?.wallpaperTheming?.enableAppsAndShell ?? true)
        description: Translation.tr("Turn on Auto to use wallpaper colors for the shell and supported apps.")
        onToggled: checked => {
            Config.setNestedValue("appearance.wallpaperTheming.enableAppsAndShell", checked)
            if (checked && !ThemeService.isAutoTheme) ThemeService.setTheme("auto")
        }
    }

    WLookCard {}

    // Global Style card
    WSettingsCard {
        id: globalStyleCard
        title: Translation.tr("Global Style")
        icon: "eyedropper"

        readonly property bool cardsEverywhere: (Config.options?.material?.dock?.cardStyle ?? false) && (Config.options?.material?.sidebar?.cardStyle ?? false) && (Config.options?.material?.bar?.cornerStyle === 3)

        readonly property string derivedStyle: cardsEverywhere ? "cards" : "material"
        readonly property string currentStyle: (Config.options?.material?.style?.globalStyle ?? "").length > 0 ? Config.options?.material?.style?.globalStyle ?? "material" : derivedStyle

        WSettingsSwitch {
            label: Translation.tr("Take style from Material")
            icon: "link"
            description: Translation.tr("Waffle wears Material's global style and transparency. Off: its own Fluent look.")
            checked: Looks.styleFromMaterial
            onToggled: checked => { if (checked !== Looks.styleFromMaterial) Config.setNestedValue("waffles.theming.styleFromMaterial", checked) }
        }

        WSettingsDropdown {
            visible: Looks.styleFromMaterial
            label: Translation.tr("Style")
            icon: "eyedropper"
            description: globalStyleCard.currentStyle === "editorial"
                ? Translation.tr("Choose the visual language used across the shell. Editorial composition is refined in ii Settings → Themes → Style.")
                : Translation.tr("Choose the visual language used across the shell")
            currentValue: globalStyleCard.currentStyle
            options: [
                {
                    value: "material",
                    displayName: Translation.tr("Material")
                },
                {
                    value: "cards",
                    displayName: Translation.tr("Cards")
                },
                {
                    value: "aurora",
                    displayName: Translation.tr("Aurora")
                },
                {
                    value: "liquid",
                    displayName: Translation.tr("Liquid")
                },
                {
                    value: "inir",
                    displayName: Translation.tr("Shima")
                },
                {
                    value: "angel",
                    displayName: Translation.tr("Angel")
                },
                {
                    value: "regalia",
                    displayName: Translation.tr("Regalia")
                },
                {
                    value: "zzz",
                    displayName: Translation.tr("ZZZ")
                },
                {
                    value: "cookie",
                    displayName: Translation.tr("Cookie Shapes")
                },
                {
                    value: "editorial",
                    displayName: Translation.tr("Editorial")
                }
            ]
            onSelected: newValue => {
                ThemeService.setGlobalStyle(newValue);
            }
        }
    }

    // Appearance card
    WSettingsCard {
        title: Translation.tr("Palette")
        icon: "dark-theme"

        WSettingsDropdown {
            setting: "appearance.palette.type" // Ryoku: see WSettingsRow
            label: Translation.tr("Palette type")
            icon: "dark-theme"
            description: Translation.tr("How colors are generated from wallpaper")
            currentValue: Config.options?.appearance?.palette?.type ?? "auto"
            options: [
                {
                    value: "auto",
                    displayName: Translation.tr("Auto")
                },
                {
                    value: "scheme-content",
                    displayName: Translation.tr("Content")
                },
                {
                    value: "scheme-expressive",
                    displayName: Translation.tr("Expressive")
                },
                {
                    value: "scheme-fidelity",
                    displayName: Translation.tr("Fidelity")
                },
                {
                    value: "scheme-fruit-salad",
                    displayName: Translation.tr("Fruit Salad")
                },
                {
                    value: "scheme-monochrome",
                    displayName: Translation.tr("Monochrome")
                },
                {
                    value: "scheme-neutral",
                    displayName: Translation.tr("Neutral")
                },
                {
                    value: "scheme-rainbow",
                    displayName: Translation.tr("Rainbow")
                },
                {
                    value: "scheme-tonal-spot",
                    displayName: Translation.tr("Tonal Spot")
                }
            ]
            onSelected: newValue => {
                Config.setNestedValue("appearance.palette.type", newValue);
                if (!ThemeService.isAutoTheme) {
                    // Manual preset: apply variant immediately via MaterialThemeLoader
                    const hex = MaterialThemeLoader.colorToHex(Appearance.m3colors.m3primary);
                    const mode = Appearance.m3colors.darkmode ? "dark" : "light";
                    MaterialThemeLoader.applySchemeVariant(hex, newValue, mode);
                }
            // Auto theme: ThemeService detects palette type change in
            // liveRegenSignature and runs regenerateAutoTheme automatically.
            }
        }

        WSettingsSwitch {
            setting: "appearance.colorInvert" // Ryoku: see WSettingsRow
            label: Translation.tr("Invert colors (complementary)")
            icon: "dark-theme"
            description: Translation.tr("Rotate every color 180° on the color wheel. Shell-only: external apps keep their original colors.")
            checked: Config.options?.appearance?.colorInvert ?? false
            onToggled: checked => Config.setNestedValue("appearance.colorInvert", checked)
        }

        WSettingsSwitch {
            setting: "appearance.palette.swapAccents" // Ryoku: see WSettingsRow
            label: Translation.tr("Swap accent colours")
            icon: "arrow-sync"
            description: Translation.tr("The scheme's third colour leads, and the accent takes its place. Shell only: apps keep the scheme as generated.")
            checked: Config.options?.appearance?.palette?.swapAccents ?? false
            onToggled: checked => Config.setNestedValue("appearance.palette.swapAccents", checked)
        }
    }

    // Theming options
    WSettingsCard {
        title: Translation.tr("Theming")
        icon: "eyedropper"

        WSettingsSwitch {
            label: Translation.tr("Use Material colors")
            icon: "color"
            description: Translation.tr("Use the palette’s original surface colors without a neutral tint")
            enabled: !Looks.editorialEverywhere
            checked: Lattice.materialColors
            onToggled: checked => {
                if (!Looks.editorialEverywhere) Config.setNestedValue("waffles.theming.useMaterialColors", checked)
            }
        }

        WSettingsSlider {
            setting: "appearance.wallpaperTheming.colorStrength" // Ryoku: see WSettingsRow
            label: Translation.tr("Color strength")
            icon: "eyedropper"
            description: Translation.tr("Controls how vivid wallpaper-derived accent colors are")
            from: 60
            to: 180
            stepSize: 5
            suffix: "%"
            value: Math.round((Config.options?.appearance?.wallpaperTheming?.colorStrength ?? 1.0) * 100)
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready)
                    return;
                Config.setNestedValue("appearance.wallpaperTheming.colorStrength", value / 100);
                colorStrengthRegenTimer.restart();
            }
        }

        Timer {
            id: colorStrengthRegenTimer
            interval: 300
            onTriggered: {
                if (ThemeService.isAutoTheme)
                    ThemeService.regenerateAutoTheme();
            }
        }

        WSettingsSwitch {
            label: Translation.tr("Soften colors")
            icon: "paint-bucket"
            description: Translation.tr("Subtly soften theme colors for a more natural look")
            checked: Config.options?.appearance?.softenColors ?? true
            onToggled: checked => {
                Config.setNestedValue("appearance.softenColors", checked);
                ThemeService.regenerateAutoTheme();
            }
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.autoDarkLightMode" // Ryoku: see WSettingsRow
            label: Translation.tr("Auto light/dark from wallpaper")
            icon: "auto"
            description: Translation.tr("Pick the light or dark scheme from each wallpaper's brightness so text stays readable")
            checked: Config.options?.appearance?.wallpaperTheming?.autoDarkLightMode ?? false
            onToggled: checked => {
                Config.setNestedValue("appearance.wallpaperTheming.autoDarkLightMode", checked);
                ThemeService.regenerateAutoTheme();
            }
        }

    }
}
