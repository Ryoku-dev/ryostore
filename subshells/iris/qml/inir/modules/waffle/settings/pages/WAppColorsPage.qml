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
    settingsPageIndex: 25
    pageTitle: Translation.tr("App colors")
    pageIcon: "apps"
    pageDescription: Translation.tr("Apps, terminal and visualizer")

    property bool cavaControlsReady: false
    Component.onCompleted: Qt.callLater(() => root.cavaControlsReady = true)

    Timer {
        id: cavaConfigDebounce
        interval: 500
        repeat: false
        onTriggered: Quickshell.execDetached([
            ...Directories.wallpaperSwitchCommand, "--noswitch"])
    }

    function setCavaValue(path, value, regenerateStandalone): void {
        if (!root.cavaControlsReady)
            return
        Config.setNestedValue(path, value)
        if (regenerateStandalone)
            cavaConfigDebounce.restart()
    }

    function resetCavaDefaults(): void {
        if (!root.cavaControlsReady)
            return
        Config.setNestedValues({
            "appearance.cava.colorSource": "theme",
            "appearance.cava.gradientCount": 8,
            "appearance.cava.sensitivity": 100,
            "appearance.cava.bars": 0,
            "appearance.cava.framerate": 60,
            "appearance.cava.stereo": true,
            "appearance.cava.waveOpacity": 30,
            "appearance.cava.blockedApps": [],
        })
        cavaConfigDebounce.restart()
    }

    WSettingsCard {
        title: Translation.tr("Apps")
        icon: "apps"
        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableVesktop" // Ryoku: see WSettingsRow
            label: Translation.tr("Vesktop/Discord theming")
            icon: "people"
            description: Translation.tr("Generate Discord theme from wallpaper colors")
            checked: Config.options?.appearance?.wallpaperTheming?.enableVesktop ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableVesktop", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableSpicetify" // Ryoku: see WSettingsRow
            label: Translation.tr("Spotify theming")
            icon: "music-note-2"
            description: Translation.tr("Generate and apply Spicetify theme from wallpaper colors")
            checked: Config.options?.appearance?.wallpaperTheming?.enableSpicetify ?? true
            onToggled: checked => {
                Config.setNestedValue("appearance.wallpaperTheming.enableSpicetify", checked)
                Quickshell.execDetached([...Directories.wallpaperSwitchCommand, "--noswitch"])
            }
        }

        WSettingsDropdown {
            setting: "appearance.wallpaperTheming.spicetifyTheme" // Ryoku: see WSettingsRow
            visible: Config.options?.appearance?.wallpaperTheming?.enableSpicetify ?? true
            label: Translation.tr("Spotify theme")
            icon: "terminal"
            description: Translation.tr("Choose the Spicetify layout while keeping Shima wallpaper colors")
            currentValue: Config.options?.appearance?.wallpaperTheming?.spicetifyTheme ?? "Inir"
            options: [
                { value: "Inir", displayName: "Shima" },
                { value: "InirTUI", displayName: Translation.tr("Text (TUI)") }
            ]
            onSelected: newValue => {
                Config.setNestedValue("appearance.wallpaperTheming.spicetifyTheme", newValue)
                Quickshell.execDetached([...Directories.wallpaperSwitchCommand, "--noswitch"])
            }
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableSteam" // Ryoku: see WSettingsRow
            label: Translation.tr("Steam theming")
            icon: "gamepad"
            description: Translation.tr("Apply Material You colors to Steam via Millennium Material-Theme")
            checked: Config.options?.appearance?.wallpaperTheming?.enableSteam ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableSteam", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enablePearDesktop" // Ryoku: see WSettingsRow
            label: Translation.tr("Pear Desktop (YouTube Music)")
            icon: "music-note-2"
            description: Translation.tr("Apply Material You colors to YouTube Music Desktop App")
            checked: Config.options?.appearance?.wallpaperTheming?.enablePearDesktop ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enablePearDesktop", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableLimusic" // Ryoku: see WSettingsRow
            label: Translation.tr("LiMusic")
            icon: "headphones"
            description: Translation.tr("LiMusic follows your wallpaper colours, from the next time it opens")
            checked: Config.options?.appearance?.wallpaperTheming?.enableLimusic ?? false
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableLimusic", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableClaudeCode" // Ryoku: see WSettingsRow
            label: Translation.tr("Claude Code")
            icon: "terminal"
            description: Translation.tr("Adds Shima themes to Claude Code's theme list: two follow your wallpaper, two keep a fixed Monokai palette")
            checked: Config.options?.appearance?.wallpaperTheming?.enableClaudeCode ?? false
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableClaudeCode", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableZed" // Ryoku: see WSettingsRow
            label: Translation.tr("Zed editor")
            icon: "flash-on"
            description: Translation.tr("Generate Zed editor theme from wallpaper colors")
            checked: Config.options?.appearance?.wallpaperTheming?.enableZed ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableZed", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableVSCode" // Ryoku: see WSettingsRow
            label: Translation.tr("VSCode editors")
            icon: "window-console"
            description: Translation.tr("Generate theme for VSCode and its forks from wallpaper colors")
            checked: Config.options?.appearance?.wallpaperTheming?.enableVSCode ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableVSCode", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableChrome" // Ryoku: see WSettingsRow
            label: Translation.tr("Chrome / Chromium")
            icon: "globe-search"
            description: Translation.tr("Apply wallpaper-derived colors to Chrome and Chromium browser")
            checked: Config.options?.appearance?.wallpaperTheming?.enableChrome ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableChrome", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableFirefox" // Ryoku: see WSettingsRow
            label: Translation.tr("Firefox")
            icon: "globe-shield"
            description: Translation.tr("Follows the wallpaper from its next launch; LibreWolf, Floorp, Waterfox and Zen too.")
            checked: Config.options?.appearance?.wallpaperTheming?.enableFirefox ?? true
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableFirefox", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableOpenCode" // Ryoku: see WSettingsRow
            label: Translation.tr("OpenCode")
            icon: "wand"
            description: Translation.tr("Apply wallpaper-derived theme to OpenCode AI editor")
            checked: Config.options?.appearance?.wallpaperTheming?.enableOpenCode ?? false
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableOpenCode", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableNeovim" // Ryoku: see WSettingsRow
            label: Translation.tr("Neovim / LazyVim")
            icon: "text-font"
            description: Translation.tr("Generate inir.nvim theme plugin for Neovim/LazyVim from wallpaper colors (writes to ~/.config/nvim/lua/plugins/neovim.lua)")
            checked: Config.options?.appearance?.wallpaperTheming?.enableNeovim ?? false
            onToggled: checked => Config.setNestedValue("appearance.wallpaperTheming.enableNeovim", checked)
        }

        WSettingsSwitch {
            setting: "appearance.wallpaperTheming.enableCava" // Ryoku: see WSettingsRow
            id: waffleCavaSwitch
            label: Translation.tr("Theme standalone Cava")
            icon: "music-note-2"
            description: Translation.tr("Manage ~/.config/cava/config; internal visualizers always use the options below")
            checked: Config.options?.appearance?.wallpaperTheming?.enableCava ?? true
            onToggled: checked => root.setCavaValue(
                "appearance.wallpaperTheming.enableCava", checked, true)
        }

        WSettingsSwitch {
            visible: Looks.styleFromMaterial
            label: Translation.tr("Transparency")
            icon: "eye"
            description: Translation.tr("Enable transparent UI elements")
            checked: Config.options?.material?.style?.transparency?.enable ?? false
            onToggled: checked => Config.setNestedValue("material.style.transparency.enable", checked)
        }
    }

    // Cava visualizer options
    WSettingsCard {
        title: Translation.tr("Cava Options")
        icon: "music-note-2"

        WSettingsDropdown {
            label: Translation.tr("Color source")
            icon: "color"
            description: Translation.tr("Live palette for internal visualizers and standalone cava")
            options: [
                { displayName: Translation.tr("Theme palette"), value: "theme" },
                { displayName: Translation.tr("Vibrant (saturated)"), value: "vibrant" },
                { displayName: Translation.tr("Album cover"), value: "cover" },
            ]
            currentValue: Config.options?.appearance?.cava?.colorSource ?? "theme"
            onSelected: value => root.setCavaValue(
                "appearance.cava.colorSource", value, true)
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Looks.dp(4)

            Repeater {
                model: CavaTheme.visualizerColors

                Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: Looks.dp(8)
                    radius: Looks.radius.small
                    color: modelData
                }
            }
        }

        WSettingsSpinBox {
            label: Translation.tr("Gradient colors")
            icon: "paint-bucket"
            description: Translation.tr("One solid color or up to eight gradient stops")
            from: 1
            to: 8
            stepSize: 1
            value: Config.options?.appearance?.cava?.gradientCount ?? 8
            onValueChanged: root.setCavaValue(
                "appearance.cava.gradientCount", value, true)
        }

        WSettingsSlider {
            label: Translation.tr("Sensitivity")
            icon: "speaker"
            description: Translation.tr("Audio sensitivity (higher = more reactive)")
            from: 10
            to: 500
            stepSize: 10
            value: Config.options?.appearance?.cava?.sensitivity ?? 100
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready) return;
                root.setCavaValue("appearance.cava.sensitivity", value, true)
            }
        }

        WSettingsSpinBox {
            label: Translation.tr("Bars")
            icon: "device-eq"
            description: Translation.tr("Number of frequency data points (0 = auto)")
            from: 0
            to: 200
            stepSize: 8
            value: Config.options?.appearance?.cava?.bars ?? 0
            onValueChanged: root.setCavaValue(
                "appearance.cava.bars", value, true)
        }

        WSettingsSpinBox {
            label: Translation.tr("Framerate")
            icon: "video"
            description: Translation.tr("Target refresh rate")
            from: 30
            to: 165
            stepSize: 5
            value: Config.options?.appearance?.cava?.framerate ?? 60
            onValueChanged: root.setCavaValue(
                "appearance.cava.framerate", value, true)
        }

        WSettingsSwitch {
            label: Translation.tr("Stereo")
            icon: "headphones"
            description: Translation.tr("Split visualizer into left/right channels")
            checked: Config.options?.appearance?.cava?.stereo ?? true
            onToggled: checked => root.setCavaValue(
                "appearance.cava.stereo", checked, true)
        }

        WSettingsSwitch {
            label: Translation.tr("Hide repeated players")
            icon: "music-note-2"
            description: Translation.tr("A browser and its extension announce the same song twice")
            checked: Config.options?.media?.filterDuplicatePlayers ?? true
            onToggled: checked => Config.setNestedValue("media.filterDuplicatePlayers", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Wave opacity")
            icon: "eye"
            description: Translation.tr("Fill opacity for shared wave visualizers")
            from: 5
            to: 100
            stepSize: 5
            value: Config.options?.appearance?.cava?.waveOpacity ?? 30
            onValueChanged: root.setCavaValue(
                "appearance.cava.waveOpacity", value, false)
        }

        WSettingsTextField {
            label: Translation.tr("Blocked visualizer apps")
            icon: "music-note-2"
            description: Translation.tr("Comma-separated playback apps to exclude from visualizers. Empty keeps automatic active-player selection.")
            placeholderText: Translation.tr("Spotify, ncspot, ytmusic")
            text: (Config.options?.appearance?.cava?.blockedApps ?? []).join(", ")
            onEditingFinished: newText => {
                const seen = ({})
                const apps = newText.split(",").map(value => value.trim()).filter(value => {
                    const key = value.toLowerCase()
                    if (key.length === 0 || seen[key]) return false
                    seen[key] = true
                    return true
                })
                Config.setNestedValue("appearance.cava.blockedApps", apps)
                Config.flushWrites()
            }
        }

        WSettingsButton {
            label: Translation.tr("Reset to defaults")
            icon: "arrow-reset"
            description: Translation.tr("Restore all cava settings to defaults")
            buttonText: Translation.tr("Reset")
            buttonIcon: "arrow-reset"
            onButtonClicked: root.resetCavaDefaults()
        }
    }

    // Terminal color adjustment
    WSettingsCard {
        setting: "appearance.wallpaperTheming.terminalColorAdjustments.saturation" // Ryoku: see WSettingsCard
        title: Translation.tr("Terminal Colors")
        icon: "window-console"

        // Debounce timer for terminal color regeneration
        Timer {
            id: terminalColorDebounce
            interval: 300
            onTriggered: ThemeService.regenerateAutoTheme()
        }

        WSettingsSlider {
            setting: "appearance.wallpaperTheming.terminalColorAdjustments.saturation" // Ryoku: see WSettingsRow
            id: termSaturationSlider
            label: Translation.tr("Color saturation")
            icon: "dark-theme"
            description: Translation.tr("How vivid semantic terminal colors are")
            from: 10
            to: 80
            stepSize: 5
            suffix: "%"
            value: Math.round((Config.options?.appearance?.wallpaperTheming?.terminalColorAdjustments?.saturation ?? 0.65) * 100)
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready)
                    return;
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.saturation", value / 100);
                terminalColorDebounce.restart();
            }
        }

        WSettingsSlider {
            setting: "appearance.wallpaperTheming.terminalColorAdjustments.brightness" // Ryoku: see WSettingsRow
            id: termBrightnessSlider
            label: Translation.tr("Color brightness")
            icon: "brightness-high"
            description: Translation.tr("Lightness of terminal foreground colors")
            from: 35
            to: 75
            stepSize: 5
            suffix: "%"
            value: Math.round((Config.options?.appearance?.wallpaperTheming?.terminalColorAdjustments?.brightness ?? 0.60) * 100)
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready)
                    return;
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.brightness", value / 100);
                terminalColorDebounce.restart();
            }
        }

        WSettingsSlider {
            setting: "appearance.wallpaperTheming.terminalColorAdjustments.harmony" // Ryoku: see WSettingsRow
            id: termHarmonySlider
            label: Translation.tr("Theme harmony")
            icon: "color"
            description: Translation.tr("Shifts terminal hues towards the theme's primary color")
            from: 0
            to: 100
            stepSize: 5
            suffix: "%"
            value: Math.round((Config.options?.appearance?.wallpaperTheming?.terminalColorAdjustments?.harmony ?? 0.40) * 100)
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready)
                    return;
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.harmony", value / 100);
                terminalColorDebounce.restart();
            }
        }

        WSettingsSlider {
            setting: "appearance.wallpaperTheming.terminalColorAdjustments.backgroundBrightness" // Ryoku: see WSettingsRow
            id: termBgBrightnessSlider
            label: Translation.tr("Background brightness")
            icon: "border-none"
            description: Translation.tr("Terminal background darkness — lower is darker, 50% matches shell surfaces")
            from: 10
            to: 90
            stepSize: 5
            suffix: "%"
            value: Math.round((Config.options?.appearance?.wallpaperTheming?.terminalColorAdjustments?.backgroundBrightness ?? 0.50) * 100)
            property bool _ready: false
            Component.onCompleted: _ready = true
            onMoved: {
                if (!_ready)
                    return;
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.backgroundBrightness", value / 100);
                terminalColorDebounce.restart();
            }
        }

        WSettingsButton {
            label: Translation.tr("Reset to defaults")
            icon: "arrow-reset"
            description: Translation.tr("Restore all terminal color settings to defaults")
            buttonText: Translation.tr("Reset")
            buttonIcon: "arrow-reset"
            onButtonClicked: {
                termSaturationSlider.value = 65;
                termBrightnessSlider.value = 60;
                termHarmonySlider.value = 40;
                termBgBrightnessSlider.value = 50;
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.saturation", 0.65);
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.brightness", 0.60);
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.harmony", 0.40);
                Config.setNestedValue("appearance.wallpaperTheming.terminalColorAdjustments.backgroundBrightness", 0.50);
                terminalColorDebounce.restart();
            }
        }
    }
}
