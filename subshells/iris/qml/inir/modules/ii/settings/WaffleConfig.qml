import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.modules.common.functions

ContentPage {
    id: root
    settingsPageIndex: 11
    settingsPageName: Translation.tr("Waffle Style")

    property bool isWaffleActive: Config.options?.panelFamily === "waffle"

    // Helper to check if a module is enabled
    function isPanelEnabled(panelId: string): bool {
        return Config.options?.enabledPanels?.includes(panelId) ?? false
    }

    // Waffle's own surfaces only load under Waffle; until then the page says so once and offers the switch.
    // The family transition applies from any family, so it stays.
    SettingsCardSection {
        visible: !root.isWaffleActive
        expanded: true
        icon: "window"
        title: Translation.tr("Windows 11 style")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Waffle isn't your panel style")
                tooltip: Translation.tr("Its wallpaper, taskbar and style settings show here once it is. Your Material setup stays as it is.")
                RippleButton {
                    implicitHeight: 40
                    implicitWidth: switchLabel.implicitWidth + 40
                    buttonRadius: 20
                    colBackground: Appearance.colors.colPrimary
                    colBackgroundHover: Appearance.colors.colPrimaryHover
                    colRipple: Appearance.colors.colPrimaryActive
                    onClicked: ShellExec.ipc("panelFamily", "set", ["waffle"])
                    contentItem: StyledText {
                        id: switchLabel
                        horizontalAlignment: Text.AlignHCenter
                        text: Translation.tr("Switch to Waffle")
                        font.pixelSize: Math.round(14 * Appearance.fontSizeScale)
                        font.weight: Font.Medium
                        color: Appearance.colors.colOnPrimary
                    }
                }
            }
        }
    }

    // search writes it to open a section, so it is set, never bound
    property string activeSection: "wallpaper"

    SettingsTaskNavigator {
        visible: root.isWaffleActive
        icon: "window"
        title: Translation.tr("Waffle Style")
        description: Translation.tr("Tune the Windows 11 style surfaces in focused views: wallpaper, taskbar, theming and family switching.")
        summary: [Translation.tr("Wallpaper"), Translation.tr("Taskbar"), Translation.tr("Style")].join(" \u00b7 ")
        currentValue: root.activeSection
        onSelected: value => root.activeSection = value
        options: [
            { displayName: Translation.tr("Wallpaper"), icon: "wallpaper_slideshow", value: "wallpaper" },
            { displayName: Translation.tr("Taskbar"), icon: "toolbar", value: "taskbar" },
            { displayName: Translation.tr("Style"), icon: "palette", value: "style" }
        ]
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.isPanelEnabled("wBackground") && root.activeSection === "wallpaper"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "wallpaper"
        expanded: true
        title: Translation.tr("Wallpaper")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.background.useMainWallpaper"
                buttonIcon: "link"
                text: Translation.tr("Use main wallpaper")
                checked: Config.options?.waffles?.background?.useMainWallpaper ?? true
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.useMainWallpaper", checked);
                    if (checked) Config.setNestedValue("waffles.background.wallpaperPath", "");
                }
                StyledToolTip { text: Translation.tr("Share wallpaper with Material ii style") }
            }

            RippleButtonWithIcon {
                visible: Config.options?.waffles?.background?.useMainWallpaper ?? true
                Layout.fillWidth: true
                buttonRadius: Appearance.rounding.small
                materialIcon: "wallpaper"
                mainText: Translation.tr("Pick main wallpaper")
                onClicked: {
                    Config.setNestedValue("wallpaperSelector.selectionTarget", "main")
                    ShellExec.ipc("wallpaperSelector", "toggle");
                }
            }

            RippleButtonWithIcon {
                visible: !(Config.options?.waffles?.background?.useMainWallpaper ?? true)
                Layout.fillWidth: true
                buttonRadius: Appearance.rounding.small
                materialIcon: "wallpaper"
                mainText: Translation.tr("Pick Waffle wallpaper")
                onClicked: {
                    Config.setNestedValue("wallpaperSelector.selectionTarget", "waffle")
                    ShellExec.ipc("wallpaperSelector", "toggle");
                }
            }

            SettingsSwitch {
                setting: "waffles.background.hideWhenFullscreen"
                buttonIcon: "fullscreen_exit"
                text: Translation.tr("Hide main wallpaper in fullscreen")
                checked: Config.options?.waffles?.background?.hideWhenFullscreen ?? true
                onCheckedChanged: Config.setNestedValue("waffles.background.hideWhenFullscreen", checked)
                StyledToolTip {
                    text: Translation.tr("Hide the Waffle main wallpaper during fullscreen. The Task View backdrop remains available.")
                }
            }
            
            SettingsSwitch {
                setting: "waffles.background.enableAnimation"
                buttonIcon: "play_circle"
                text: Translation.tr("Enable animated wallpapers (videos/GIFs)")
                checked: Config.options?.waffles?.background?.enableAnimation ?? true
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.enableAnimation", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Play videos and GIFs as wallpaper. When disabled, shows thumbnail instead (better performance)")
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.isPanelEnabled("wBackground") && root.activeSection === "wallpaper"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "wallpaper"
        expanded: true
        title: Translation.tr("Wallpaper Effects")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.background.effects.enableBlur"
                buttonIcon: "blur_on"
                text: Translation.tr("Enable blur")
                checked: Config.options?.waffles?.background?.effects?.enableBlur ?? false
                onCheckedChanged: Config.setNestedValue("waffles.background.effects.enableBlur", checked)
            }

            ConfigSpinBox {
                setting: "waffles.background.effects.blurRadius"
                visible: Config.options?.waffles?.background?.effects?.enableBlur ?? false
                icon: "blur_medium"
                text: Translation.tr("Blur radius")
                unit: "px"
                from: 0; to: 64; stepSize: 2
                value: Config.options?.waffles?.background?.effects?.blurRadius ?? 32
                onValueModified: Config.setNestedValue("waffles.background.effects.blurRadius", value)
            }

            ConfigSpinBox {
                setting: "waffles.background.effects.dim"
                icon: "brightness_5"
                text: Translation.tr("Dim (%)")
                from: 0; to: 100; stepSize: 5
                value: Config.options?.waffles?.background?.effects?.dim ?? 0
                onValueModified: Config.setNestedValue("waffles.background.effects.dim", value)
            }

            ConfigSpinBox {
                setting: "waffles.background.effects.dynamicDim"
                icon: "brightness_auto"
                text: Translation.tr("Dynamic dim (%)")
                from: 0; to: 100; stepSize: 5
                value: Config.options?.waffles?.background?.effects?.dynamicDim ?? 0
                onValueModified: Config.setNestedValue("waffles.background.effects.dynamicDim", value)
                StyledToolTip { text: Translation.tr("Extra dim when windows are present on current workspace") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.activeSection === "wallpaper"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "wallpaper"
        expanded: true
        title: Translation.tr("Backdrop (Niri Overview)")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Backdrop is the wallpaper shown during Niri's native overview (Mod+Tab). It's always rendered in the background layer.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.small
                wrapMode: Text.WordWrap
            }

            SettingsSwitch {
                setting: "waffles.background.backdrop.enable"
                buttonIcon: "texture"
                text: Translation.tr("Enable backdrop layer for overview")
                checked: Config.options?.waffles?.background?.backdrop?.enable ?? true
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.backdrop.enable", checked)
                }
            }

            SettingsSwitch {
                setting: "waffles.background.backdrop.enableAnimation"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                buttonIcon: "play_circle"
                text: Translation.tr("Enable animated wallpapers (videos/GIFs)")
                checked: Config.options?.waffles?.background?.backdrop?.enableAnimation ?? false
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.backdrop.enableAnimation", checked);
                }
                StyledToolTip {
                    text: Translation.tr("Play videos and GIFs in backdrop (may impact performance)")
                }
            }

            SettingsSwitch {
                setting: "waffles.background.backdrop.hideWallpaper"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                buttonIcon: "visibility_off"
                text: Translation.tr("Hide main wallpaper (show only backdrop)")
                checked: Config.options?.waffles?.background?.backdrop?.hideWallpaper ?? false
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.backdrop.hideWallpaper", checked);
                }
                StyledToolTip { text: Translation.tr("Hides the desktop wallpaper, showing only the backdrop during Niri's overview") }
            }

            SettingsSwitch {
                setting: "waffles.background.backdrop.useMainWallpaper"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                buttonIcon: "link"
                text: Translation.tr("Use main wallpaper")
                checked: Config.options?.waffles?.background?.backdrop?.useMainWallpaper ?? true
                onCheckedChanged: {
                    Config.setNestedValue("waffles.background.backdrop.useMainWallpaper", checked)
                    if (checked) Config.setNestedValue("waffles.background.backdrop.wallpaperPath", "")
                }
            }

            RippleButtonWithIcon {
                visible: (Config.options?.waffles?.background?.backdrop?.enable ?? true) && !(Config.options?.waffles?.background?.backdrop?.useMainWallpaper ?? true)
                Layout.fillWidth: true
                buttonRadius: Appearance.rounding.small
                materialIcon: "wallpaper"
                mainText: Translation.tr("Pick backdrop wallpaper")
                onClicked: {
                    Config.setNestedValue("wallpaperSelector.selectionTarget", "waffle-backdrop")
                    ShellExec.ipc("wallpaperSelector", "toggle");
                }
            }

            ConfigSpinBox {
                setting: "waffles.background.backdrop.blurRadius"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                icon: "blur_on"
                text: Translation.tr("Blur radius")
                unit: "px"
                from: 0; to: 100; stepSize: 5
                value: Config.options?.waffles?.background?.backdrop?.blurRadius ?? 32
                onValueModified: Config.setNestedValue("waffles.background.backdrop.blurRadius", value)
            }

            ConfigSpinBox {
                setting: "waffles.background.backdrop.dim"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                icon: "brightness_5"
                text: Translation.tr("Dim (%)")
                from: 0; to: 100; stepSize: 5
                value: Config.options?.waffles?.background?.backdrop?.dim ?? 0
                onValueModified: Config.setNestedValue("waffles.background.backdrop.dim", value)
            }

            ConfigSpinBox {
                setting: "waffles.background.backdrop.saturation"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                icon: "contrast"
                text: Translation.tr("Saturation")
                unit: "%"
                from: 0; to: 200; stepSize: 10
                value: Math.round((Config.options?.waffles?.background?.backdrop?.saturation ?? 1.0) * 100)
                onValueModified: Config.setNestedValue("waffles.background.backdrop.saturation", value / 100.0)
            }

            ConfigSpinBox {
                setting: "waffles.background.backdrop.contrast"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                icon: "exposure"
                text: Translation.tr("Contrast")
                unit: "%"
                from: 0; to: 200; stepSize: 10
                value: Math.round((Config.options?.waffles?.background?.backdrop?.contrast ?? 1.0) * 100)
                onValueModified: Config.setNestedValue("waffles.background.backdrop.contrast", value / 100.0)
            }

            SettingsSwitch {
                setting: "waffles.background.backdrop.vignetteEnabled"
                visible: Config.options?.waffles?.background?.backdrop?.enable ?? true
                buttonIcon: "vignette"
                text: Translation.tr("Vignette")
                checked: Config.options?.waffles?.background?.backdrop?.vignetteEnabled ?? false
                onCheckedChanged: Config.setNestedValue("waffles.background.backdrop.vignetteEnabled", checked)
            }

            ConfigSpinBox {
                setting: "waffles.background.backdrop.vignetteIntensity"
                visible: (Config.options?.waffles?.background?.backdrop?.enable ?? true) && (Config.options?.waffles?.background?.backdrop?.vignetteEnabled ?? false)
                icon: "opacity"
                text: Translation.tr("Vignette intensity")
                unit: "%"
                from: 0; to: 100; stepSize: 5
                value: Math.round((Config.options?.waffles?.background?.backdrop?.vignetteIntensity ?? 0.5) * 100)
                onValueModified: Config.setNestedValue("waffles.background.backdrop.vignetteIntensity", value / 100.0)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.isPanelEnabled("wBar") && root.activeSection === "taskbar"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "taskbar"
        expanded: true
        title: Translation.tr("Taskbar")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.bar.bottom"
                buttonIcon: "vertical_align_bottom"
                text: Translation.tr("Bottom position")
                checked: Config.options?.waffles?.bar?.bottom ?? true
                onCheckedChanged: Config.setNestedValue("waffles.bar.bottom", checked)
            }

            SettingsSwitch {
                setting: "waffles.bar.leftAlignApps"
                buttonIcon: "format_align_left"
                text: Translation.tr("Left-align apps")
                checked: Config.options?.waffles?.bar?.leftAlignApps ?? false
                onCheckedChanged: Config.setNestedValue("waffles.bar.leftAlignApps", checked)
            }

            SettingsSwitch {
                setting: "waffles.bar.monochromeIcons"
                buttonIcon: "palette"
                text: Translation.tr("Tint app icons")
                checked: Config.options?.waffles?.bar?.monochromeIcons ?? false
                onCheckedChanged: Config.setNestedValue("waffles.bar.monochromeIcons", checked)
            }

            SettingsSwitch {
                setting: "waffles.bar.tintTrayIcons"
                buttonIcon: "more_horiz"
                text: Translation.tr("Tint tray icons")
                checked: Config.options?.waffles?.bar?.tintTrayIcons ?? false
                onCheckedChanged: Config.setNestedValue("waffles.bar.tintTrayIcons", checked)
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.activeSection === "style"
        sourceComponent: Component {
    SettingsCardSection {
        id: themingSection
        settingsTaskSection: "style"
        expanded: true
        title: Translation.tr("Theming")

        property string currentFontFamily: Config.options?.waffles?.theming?.font?.family ?? "Noto Sans"
        property string defaultFont: "Noto Sans"

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.theming.useMaterialColors"
                buttonIcon: "format_color_fill"
                text: Translation.tr("Use Material colors")
                enabled: !Appearance.editorialEverywhere
                checked: Appearance.editorialEverywhere || (Config.options?.waffles?.theming?.useMaterialColors ?? false)
                onCheckedChanged: {
                    if (!Appearance.editorialEverywhere) Config.setNestedValue("waffles.theming.useMaterialColors", checked)
                }
                StyledToolTip { text: Translation.tr("Apply the Material ii color scheme instead of Windows 11 grey") }
            }

            ConfigSelectionArray {
                setting: "waffles.theming.font.family"
                options: [
                    { displayName: "Segoe UI", icon: "window", value: "Segoe UI Variable" },
                    { displayName: "Inter", icon: "text_fields", value: "Inter" },
                    { displayName: "Roboto", icon: "android", value: "Roboto" },
                    { displayName: "Noto Sans", icon: "translate", value: "Noto Sans" },
                    { displayName: "Ubuntu", icon: "terminal", value: "Ubuntu" }
                ]
                currentValue: themingSection.currentFontFamily
                onSelected: newValue => Config.setNestedValue("waffles.theming.font.family", newValue)
            }

            FontSelector {
                setting: "waffles.theming.font.family"
                label: Translation.tr("Custom font")
                icon: "font_download"
                selectedFont: themingSection.currentFontFamily
                onSelectedFontChanged: Config.setNestedValue("waffles.theming.font.family", selectedFont)
            }

            ConfigSpinBox {
                setting: "waffles.theming.font.scale"
                icon: "format_size"
                text: Translation.tr("Font scale (%)")
                from: 80; to: 150; stepSize: 5
                value: Math.round((Config.options?.waffles?.theming?.font?.scale ?? 1.0) * 100)
                onValueModified: Config.setNestedValue("waffles.theming.font.scale", value / 100.0)
                StyledToolTip { text: Translation.tr("Scale all Waffle UI text (80% - 150%)") }
            }

            RippleButton {
                visible: themingSection.currentFontFamily !== themingSection.defaultFont || (Config.options?.waffles?.theming?.font?.scale ?? 1.0) !== 1.0
                Layout.fillWidth: true
                implicitHeight: 36
                
                colBackground: Appearance.colors.colLayer1
                colBackgroundHover: Appearance.colors.colLayer1Hover
                colRipple: Appearance.colors.colLayer1Active

                contentItem: Item {
                    implicitWidth: centredRow1.implicitWidth
                    implicitHeight: centredRow1.implicitHeight
                    RowLayout {
                        id: centredRow1
                        width: Math.min(implicitWidth, parent.width)
                        anchors.centerIn: parent
                        spacing: 8

                        MaterialSymbol {
                            text: "restart_alt"
                            iconSize: Appearance.font.pixelSize.normal
                            color: Appearance.colors.colOnSurface
                        }
                        StyledText {
                            text: Translation.tr("Reset to defaults")
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: Appearance.colors.colOnSurface
                        }
                    }
                }

                onClicked: {
                    Config.setNestedValue("waffles.theming.font.family", themingSection.defaultFont);
                    Config.setNestedValue("waffles.theming.font.scale", 1.0);
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: root.isWaffleActive && root.activeSection === "style"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "style"
        expanded: true
        title: Translation.tr("Behavior")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.behavior.allowMultiplePanels"
                buttonIcon: "stacks"
                text: Translation.tr("Allow multiple panels open")
                checked: Config.options?.waffles?.behavior?.allowMultiplePanels ?? false
                onCheckedChanged: Config.setNestedValue("waffles.behavior.allowMultiplePanels", checked)
            }
        }
    }
        }
    }

    SettingsCardSection {
        visible: root.isWaffleActive && root.isPanelEnabled("wStartMenu")
        expanded: false
        icon: "grid_view"
        title: Translation.tr("Start Menu")

        SettingsGroup {
            ConfigSelectionArray {
                setting: "waffles.startMenu.sizePreset"
                options: [
                    { displayName: Translation.tr("Mini"), icon: "crop_square", value: "mini" },
                    { displayName: Translation.tr("Compact"), icon: "view_compact", value: "compact" },
                    { displayName: Translation.tr("Normal"), icon: "grid_view", value: "normal" },
                    { displayName: Translation.tr("Large"), icon: "grid_on", value: "large" },
                    { displayName: Translation.tr("Wide"), icon: "view_week", value: "wide" }
                ]
                currentValue: Config.options?.waffles?.startMenu?.sizePreset ?? "normal"
                onSelected: (newValue) => Config.setNestedValue("waffles.startMenu.sizePreset", newValue)
            }

            ConfigSpinBox {
                setting: "waffles.startMenu.scale"
                icon: "format_size"
                text: Translation.tr("Text scale (%)")
                from: 80; to: 150; stepSize: 5
                value: Math.round((Config.options?.waffles?.startMenu?.scale ?? 1.0) * 100)
                onValueModified: Config.setNestedValue("waffles.startMenu.scale", value / 100.0)
                StyledToolTip { text: Translation.tr("Scale text in the start menu (80% - 150%)") }
            }
        }
    }

    SettingsCardSection {
        visible: root.isWaffleActive
        expanded: false
        icon: "tune"
        title: Translation.tr("Tweaks")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.tweaks.smootherMenuAnimations"
                buttonIcon: "animation"
                text: Translation.tr("Smoother menu animations")
                checked: Config.options?.waffles?.tweaks?.smootherMenuAnimations ?? true
                onCheckedChanged: Config.setNestedValue("waffles.tweaks.smootherMenuAnimations", checked)
            }

            SettingsSwitch {
                setting: "waffles.tweaks.switchHandlePositionFix"
                buttonIcon: "toggle_on"
                text: Translation.tr("Switch handle position fix")
                checked: Config.options?.waffles?.tweaks?.switchHandlePositionFix ?? true
                onCheckedChanged: Config.setNestedValue("waffles.tweaks.switchHandlePositionFix", checked)
            }
        }
    }

    SettingsCardSection {
        visible: root.isWaffleActive && root.isPanelEnabled("wNotificationCenter")
        expanded: false
        icon: "calendar_month"
        title: Translation.tr("Calendar")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.calendar.force2CharDayOfWeek"
                buttonIcon: "calendar_today"
                text: Translation.tr("Force 2-character day of week")
                checked: Config.options?.waffles?.calendar?.force2CharDayOfWeek ?? true
                onCheckedChanged: Config.setNestedValue("waffles.calendar.force2CharDayOfWeek", checked)
            }
        }
    }

    SettingsCardSection {
        visible: root.isWaffleActive
        expanded: false
        icon: "swap_horiz"
        title: Translation.tr("Alt+Tab Switcher")

        SettingsGroup {
            ConfigSelectionArray {
                visible: false // Ryoku binds Alt+Tab
                options: [
                    { displayName: Translation.tr("Niri's Recent Windows"), icon: "view_carousel", value: "niri" },
                    { displayName: Translation.tr("Shima switcher"), icon: "keyboard_tab", value: "inir" }
                ]
                currentValue: NiriKeybinds.altTabSource
                onSelected: newValue => NiriKeybinds.setAltTabSource(newValue)
            }
            SettingsSwitch {
                setting: "waffles.altSwitcher.noVisualUi"
                enabled: {
                    const preset = Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
                    return preset !== "skew" && preset !== "none"
                }
                buttonIcon: "visibility_off"
                text: Translation.tr("No visual UI (cycle windows only)")
                checked: {
                    const preset = Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
                    if (preset === "none")
                        return true
                    if (preset === "skew")
                        return false
                    return Config.options?.waffles?.altSwitcher?.noVisualUi ?? false
                }
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.noVisualUi", checked)
                StyledToolTip { text: Translation.tr("Use Alt+Tab to switch windows without showing the switcher overlay") }
            }

            ConfigSelectionArray {
                setting: ["waffles.altSwitcher.noVisualUi", "waffles.altSwitcher.preset"]
                options: [
                    { displayName: Translation.tr("Thumbnails"), icon: "grid_view", value: "thumbnails" },
                    { displayName: Translation.tr("Cards"), icon: "view_carousel", value: "cards" },
                    { displayName: Translation.tr("Compact"), icon: "view_module", value: "compact" },
                    { displayName: Translation.tr("List"), icon: "view_list", value: "list" },
                    { displayName: Translation.tr("Skew previews"), icon: "view_in_ar", value: "skew" },
                    { displayName: Translation.tr("None (no UI)"), icon: "visibility_off", value: "none" }
                ]
                currentValue: Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
                onSelected: (newValue) => {
                    Config.setNestedValue("waffles.altSwitcher.preset", newValue)
                    Config.setNestedValue("waffles.altSwitcher.noVisualUi", newValue === "none")
                }
            }

            SettingsSwitch {
                setting: "waffles.altSwitcher.quickSwitch"
                buttonIcon: "bolt"
                text: Translation.tr("Quick switch (Alt+Tab once to switch)")
                checked: Config.options?.waffles?.altSwitcher?.quickSwitch ?? true
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.quickSwitch", checked)
                StyledToolTip { text: Translation.tr("Single Alt+Tab switches to previous window without showing the switcher") }
            }

            SettingsSwitch {
                setting: "waffles.altSwitcher.autoHide"
                buttonIcon: "timer"
                text: Translation.tr("Auto-hide after delay")
                checked: Config.options?.waffles?.altSwitcher?.autoHide ?? true
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.autoHide", checked)
            }

            ConfigSpinBox {
                setting: "waffles.altSwitcher.autoHideDelayMs"
                visible: Config.options?.waffles?.altSwitcher?.autoHide ?? true
                icon: "hourglass_empty"
                text: Translation.tr("Auto-hide delay (ms)")
                from: 100; to: 5000; stepSize: 100
                value: Config.options?.waffles?.altSwitcher?.autoHideDelayMs ?? 500
                onValueModified: Config.setNestedValue("waffles.altSwitcher.autoHideDelayMs", value)
            }

            SettingsSwitch {
                setting: "waffles.altSwitcher.closeOnFocus"
                buttonIcon: "close"
                text: Translation.tr("Close on window focus")
                checked: Config.options?.waffles?.altSwitcher?.closeOnFocus ?? true
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.closeOnFocus", checked)
            }

            SettingsSwitch {
                setting: "waffles.altSwitcher.useMostRecentFirst"
                buttonIcon: "history"
                text: Translation.tr("Most recent first")
                checked: Config.options?.waffles?.altSwitcher?.useMostRecentFirst ?? true
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.useMostRecentFirst", checked)
            }

            ConfigSpinBox {
                setting: "waffles.altSwitcher.thumbnailWidth"
                visible: (Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails") === "thumbnails"
                icon: "width"
                text: Translation.tr("Thumbnail width")
                unit: "px"
                from: 150; to: 500; stepSize: 20
                value: Config.options?.waffles?.altSwitcher?.thumbnailWidth ?? 280
                onValueModified: Config.setNestedValue("waffles.altSwitcher.thumbnailWidth", value)
            }

            ConfigSpinBox {
                setting: "waffles.altSwitcher.thumbnailHeight"
                visible: (Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails") === "thumbnails"
                icon: "height"
                text: Translation.tr("Thumbnail height")
                unit: "px"
                from: 100; to: 400; stepSize: 20
                value: Config.options?.waffles?.altSwitcher?.thumbnailHeight ?? 180
                onValueModified: Config.setNestedValue("waffles.altSwitcher.thumbnailHeight", value)
            }

            // List width option disabled - WPane doesn't support dynamic width properly
            // ConfigSpinBox {
            //     visible: (Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails") === "list"
            //     icon: "width"
            //     text: Translation.tr("List width")
            //     from: 350; to: 800; stepSize: 25
            //     value: Config.options?.waffles?.altSwitcher?.listWidth ?? 500
            //     onValueModified: Config.options.waffles.altSwitcher.listWidth = value
            // }

            ConfigSpinBox {
                setting: "waffles.altSwitcher.scrimOpacity"
                icon: "opacity"
                text: Translation.tr("Scrim opacity")
                unit: "%"
                from: 0; to: 100; stepSize: 5
                value: Math.round((Config.options?.waffles?.altSwitcher?.scrimOpacity ?? 0.4) * 100)
                onValueModified: Config.setNestedValue("waffles.altSwitcher.scrimOpacity", value / 100.0)
            }

            SettingsSwitch {
                setting: "waffles.altSwitcher.showOverviewWhileSwitching"
                buttonIcon: "grid_view"
                text: Translation.tr("Show Niri overview while switching")
                checked: Config.options?.waffles?.altSwitcher?.showOverviewWhileSwitching ?? false
                onCheckedChanged: Config.setNestedValue("waffles.altSwitcher.showOverviewWhileSwitching", checked)
                StyledToolTip { text: Translation.tr("Opens Niri's native overview alongside the switcher for window previews") }
            }
        }
    }

    SettingsCardSection {
        visible: root.isWaffleActive && root.isPanelEnabled("wWidgets")
        expanded: false
        icon: "widgets"
        title: Translation.tr("Widgets Panel")

        SettingsGroup {
            SettingsSwitch {
                setting: "waffles.widgetsPanel.showDateTime"
                buttonIcon: "schedule"
                text: Translation.tr("Date & Time")
                checked: Config.options?.waffles?.widgetsPanel?.showDateTime ?? true
                onCheckedChanged: Config.setNestedValue("waffles.widgetsPanel.showDateTime", checked)
            }

            SettingsSwitch {
                setting: "waffles.widgetsPanel.showWeather"
                buttonIcon: "cloud"
                text: Translation.tr("Weather")
                checked: Config.options?.waffles?.widgetsPanel?.showWeather ?? true
                onCheckedChanged: Config.setNestedValue("waffles.widgetsPanel.showWeather", checked)
            }

            SettingsSwitch {
                setting: "waffles.widgetsPanel.showSystem"
                buttonIcon: "memory"
                text: Translation.tr("System Resources")
                checked: Config.options?.waffles?.widgetsPanel?.showSystem ?? true
                onCheckedChanged: Config.setNestedValue("waffles.widgetsPanel.showSystem", checked)
            }

            SettingsSwitch {
                setting: "waffles.widgetsPanel.showMedia"
                buttonIcon: "music_note"
                text: Translation.tr("Media Player")
                checked: Config.options?.waffles?.widgetsPanel?.showMedia ?? true
                onCheckedChanged: Config.setNestedValue("waffles.widgetsPanel.showMedia", checked)
            }

            SettingsSwitch {
                setting: "waffles.widgetsPanel.showQuickActions"
                buttonIcon: "bolt"
                text: Translation.tr("Quick Actions")
                checked: Config.options?.waffles?.widgetsPanel?.showQuickActions ?? true
                onCheckedChanged: Config.setNestedValue("waffles.widgetsPanel.showQuickActions", checked)
            }
        }
    }
}
