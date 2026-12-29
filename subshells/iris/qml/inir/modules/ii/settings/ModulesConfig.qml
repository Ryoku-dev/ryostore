import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.kit
import inir.host

ContentPage {
    id: modulesPage
    settingsPageIndex: 10
    settingsPageName: Translation.tr("Modules")

    readonly property string activeFamily: Config.options?.panelFamily ?? "ii"
    readonly property bool isIi: modulesPage.activeFamily === "ii"
    readonly property bool isWaffle: modulesPage.activeFamily === "waffle"
    readonly property bool isIris: modulesPage.activeFamily === "iris"

    readonly property var defaultPanels: ({
        // Material's are what a fresh install gets.
        "ii": ConfigFactory.value("enabledPanels"),
        "waffle": [
            "wBar", "wBackground", "wBackdrop", "wStartMenu", "wActionCenter", "wNotificationCenter", "wNotificationPopup", "wOnScreenDisplay", "wWidgets", "wTaskView", "wLock", "wPolkit", "wSessionScreen",
            "iiCheatsheet", "iiOnScreenKeyboard", "iiOverlay", "iiOverview",
            "iiRegionSelector", "iiScreenCorners", "iiWallpaperSelector", "iiWallpaperLauncher", "iiCoverflowSelector", "iiClipboard"
        ],
        "iris": [
            "irisBar", "irisBackground", "irisPalette", "irisControlCenter",
            "irisNotificationPopup", "irisOnScreenDisplay", "irisSessionScreen",
            "irisLock", "irisPolkit"
        ]
    })

    function isPanelEnabled(panelId: string): bool {
        return (Config.options?.enabledPanels ?? []).includes(panelId)
    }

    function setPanelEnabled(panelId: string, enabled: bool) {
        let panels = [...(Config.options?.enabledPanels ?? [])]
        const idx = panels.indexOf(panelId)
        
        if (enabled && idx === -1) {
            panels.push(panelId)
        } else if (!enabled && idx !== -1) {
            panels.splice(idx, 1)
        }
        
        Config.setNestedValue("enabledPanels", panels)
    }

    function isIiBarEnabled(): bool {
        const panels = Config.options?.enabledPanels ?? []
        return panels.includes("iiBar") || panels.includes("iiVerticalBar")
    }

    function setIiBarEnabled(enabled: bool) {
        let panels = [...(Config.options?.enabledPanels ?? [])]

        const hasBar = panels.includes("iiBar")
        const hasVerticalBar = panels.includes("iiVerticalBar")

        if (enabled) {
            if (!hasBar) panels.push("iiBar")
            if (!hasVerticalBar) panels.push("iiVerticalBar")
        } else {
            panels = panels.filter(panel => panel !== "iiBar" && panel !== "iiVerticalBar")
        }

        Config.setNestedValue("enabledPanels", panels)
    }

    function panelSetting(...panelIds): var {
        return ConfigFactory.member("enabledPanels", panelIds, modulesPage.defaultPanels[modulesPage.activeFamily])
    }

    function resetToDefaults() {
        const family = Config.options?.panelFamily ?? "ii"
        Config.setNestedValue("enabledPanels", [...(defaultPanels[family] ?? [])])
    }

    property string activeSection: "panels"

    function activateSettingsSearchSection(section: string): bool {
        const label = String(section || "").toLowerCase().trim()
        const sections = {
            "shell modules": "modules",
            "panel style": "panels",
            "default terminal": "terminal",
            "modules": "modules",
            "core": "modules",
            "feedback": "modules",
            "utilities": "modules",
            "optional": "modules",
            "waffle core": "modules",
            "shared modules": "modules",
            "display scaling": "interface",
            "wallpaper selector": "interface",
            "settings ui": "interface"
        }
        const target = sections[label] ?? ""
        if (!target)
            return false
        modulesPage.activeSection = target
        return true
    }

    SettingsTaskNavigator {
        icon: "extension"
        title: Translation.tr("Modules")
        description: Translation.tr("Choose which shell modules run, pick your default terminal and tune interface behavior in focused views.")
        summary: Translation.tr("Panels \u00b7 Terminal \u00b7 Modules \u00b7 Interface")
        currentValue: modulesPage.activeSection
        onSelected: value => modulesPage.activeSection = value
        options: [
            { displayName: Translation.tr("Panels"), icon: "extension", value: "panels" },
            { displayName: Translation.tr("Terminal"), icon: "terminal", value: "terminal" },
            { displayName: Translation.tr("Modules"), icon: "dashboard", value: "modules" },
            { displayName: Translation.tr("Interface"), icon: "tune", value: "interface" }
        ]
    }

    // Sat alone in Panels, a promise ("enable or disable shell modules") over nothing but a reset: it heads the tab
    // whose switches it speaks of.
    SettingsTaskLoader {
        requested: modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: true
        icon: "extension"
        title: Translation.tr("Shell Modules")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Enable or disable shell modules. Changes apply live.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 36
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    colBackground: Appearance.colors.colLayer1
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    colRipple: Appearance.colors.colLayer1Active

                    RowLayout {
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
                        }
                    }

                    onClicked: modulesPage.resetToDefaults()
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.activeSection === "panels"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "panels"
        expanded: true
        icon: "style"
        title: Translation.tr("Panel Style")

        SettingsGroup {
            FamilyPicker {}

            ConfigSwitch {
                setting: "familyTransitionAnimation"
                Layout.fillWidth: true
                buttonIcon: "animation"
                text: Translation.tr("Animated switch")
                checked: Config.options?.familyTransitionAnimation ?? true
                onCheckedChanged: Config.setNestedValue("familyTransitionAnimation", checked)
            }
        }
    }
        }
    }

    // ==================== DEFAULT TERMINAL ====================
    SettingsTaskLoader {
        requested: modulesPage.activeSection === "terminal"
        sourceComponent: Component {
    SettingsCardSection {
        id: terminalSection
        settingsTaskSection: "terminal"
        expanded: true
        icon: "terminal"
        title: Translation.tr("Default Terminal")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Terminal used by shell actions, tools, keybinds, and package commands.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }

            readonly property var terminalOptions: [
                { name: "Foot", value: "foot" },
                { name: "Kitty", value: "kitty" },
                { name: "Ghostty", value: "ghostty" },
                { name: "Alacritty", value: "alacritty" },
                { name: "WezTerm", value: "wezterm" },
                { name: "Konsole", value: "konsole" },
            ]

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Foot
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "foot"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Foot"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "foot")
                    }
                }

                // Kitty
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "kitty"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Kitty"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "kitty")
                    }
                }

                // Ghostty
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "ghostty"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Ghostty"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "ghostty")
                    }
                }

                // Alacritty
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "alacritty"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Alacritty"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "alacritty")
                    }
                }

                // WezTerm
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "wezterm"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "WezTerm"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "wezterm")
                    }
                }

                // Konsole
                RippleButton {
                    Layout.fillWidth: true
                    implicitHeight: 64
                    buttonRadius: Appearance.zzzEverywhere ? Appearance.zzz.controlRadius : Appearance.rounding.small
                    readonly property bool isSelected: (Config.options?.apps?.terminal ?? "kitty") === "konsole"
                    colBackground: isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.sticker : Appearance.colors.colPrimaryContainer) : Appearance.colors.colLayer1
                    colBackgroundHover: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimaryContainerHover) : Appearance.colors.colLayer1Hover
                    colRipple: isSelected ? (Appearance.zzzEverywhere ? Appearance.colors.colPrimaryActive : Appearance.colors.colPrimaryContainerActive) : Appearance.colors.colLayer1Active
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 4
                        MaterialSymbol {
                            Layout.alignment: Qt.AlignHCenter
                            text: "terminal"
                            iconSize: Appearance.font.pixelSize.larger
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: "Konsole"
                            font.pixelSize: Appearance.font.pixelSize.small
                            color: parent.parent.isSelected ? (Appearance.zzzEverywhere ? Appearance.zzz.inkOnSticker : Appearance.colors.colOnPrimaryContainer) : Appearance.colors.colOnSurface
                            Behavior on color {
                                enabled: Appearance.colourFades
                                ColorAnimation { duration: Appearance.animation.elementMoveFast.duration }
                            }
                        }
                    }
                    onClicked: {
                        AppLauncher.applyPreset("terminal", "konsole")
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                Layout.topMargin: 4
                text: Translation.tr("Mod+T and Mod+Return use this terminal.")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                font.italic: true
                wrapMode: Text.WordWrap
            }
        }
    }
        }
    }

    // ==================== MATERIAL II ====================
    SettingsTaskLoader {
        requested: modulesPage.isIi && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: true
        icon: "dashboard"
        title: Translation.tr("Core")

        SettingsGroup {
            SettingsSwitch {
                buttonIcon: "toolbar"
                text: Translation.tr("Bar")
                setting: modulesPage.panelSetting("iiBar", "iiVerticalBar")
                checked: modulesPage.isIiBarEnabled()
                onCheckedChanged: modulesPage.setIiBarEnabled(checked)
                StyledToolTip { text: Translation.tr("Main bar module. Orientation (horizontal/vertical) is configured in Bar settings.") }
            }

            SettingsSwitch {
                buttonIcon: "wallpaper"
                text: Translation.tr("Background")
                setting: modulesPage.panelSetting("iiBackground")
                checked: modulesPage.isPanelEnabled("iiBackground")
                onCheckedChanged: modulesPage.setPanelEnabled("iiBackground", checked)
                StyledToolTip { text: Translation.tr("Desktop wallpaper with parallax effect and widgets") }
            }

            SettingsSwitch {
                buttonIcon: "blur_on"
                text: Translation.tr("Niri Overview Backdrop")
                setting: modulesPage.panelSetting("iiBackdrop")
                checked: modulesPage.isPanelEnabled("iiBackdrop")
                onCheckedChanged: modulesPage.setPanelEnabled("iiBackdrop", checked)
                StyledToolTip { text: Translation.tr("Blurred wallpaper shown in Niri's native overview (Mod+Tab)") }
            }

            SettingsSwitch {
                buttonIcon: "search"
                text: Translation.tr("Overview")
                setting: modulesPage.panelSetting("iiOverview")
                checked: modulesPage.isPanelEnabled("iiOverview")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOverview", checked)
                StyledToolTip { text: Translation.tr("App launcher, search and workspace grid (Super+Space)") }
            }

            SettingsSwitch {
                buttonIcon: "view_sidebar"
                text: Translation.tr("Workspace Strip")
                setting: modulesPage.panelSetting("iiWorkspaceStrip")
                checked: modulesPage.isPanelEnabled("iiWorkspaceStrip")
                onCheckedChanged: modulesPage.setPanelEnabled("iiWorkspaceStrip", checked)
                StyledToolTip { text: Translation.tr("Hover a screen edge for visual workspace navigation") }
            }

            SettingsSwitch {
                buttonIcon: "widgets"
                text: Translation.tr("Floating tools (Super+G)")
                setting: modulesPage.panelSetting("iiOverlay")
                checked: modulesPage.isPanelEnabled("iiOverlay")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOverlay", checked)
                StyledToolTip { text: Translation.tr("Floating image and widgets panel (Super+G)") }
            }

            SettingsSwitch {
                buttonIcon: "left_panel_open"
                text: Translation.tr("Left Sidebar")
                setting: modulesPage.panelSetting("iiSidebarLeft")
                checked: modulesPage.isPanelEnabled("iiSidebarLeft")
                onCheckedChanged: modulesPage.setPanelEnabled("iiSidebarLeft", checked)
                StyledToolTip { text: Translation.tr("AI assistant, translator, image browser") }
            }

            SettingsSwitch {
                buttonIcon: "right_panel_open"
                text: Translation.tr("Right Sidebar")
                setting: modulesPage.panelSetting("iiSidebarRight")
                checked: modulesPage.isPanelEnabled("iiSidebarRight")
                onCheckedChanged: modulesPage.setPanelEnabled("iiSidebarRight", checked)
                StyledToolTip { text: Translation.tr("Quick settings, notifications, calendar, system info") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.isIi && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: false
        icon: "notifications"
        title: Translation.tr("Feedback")

        SettingsGroup {
            SettingsSwitch {
                buttonIcon: "notifications"
                text: Translation.tr("Notification Popups")
                setting: modulesPage.panelSetting("iiNotificationPopup")
                checked: modulesPage.isPanelEnabled("iiNotificationPopup")
                onCheckedChanged: modulesPage.setPanelEnabled("iiNotificationPopup", checked)
                StyledToolTip { text: Translation.tr("Toast notifications that appear on screen") }
            }

            SettingsSwitch {
                buttonIcon: "volume_up"
                text: Translation.tr("OSD")
                setting: modulesPage.panelSetting("iiOnScreenDisplay")
                checked: modulesPage.isPanelEnabled("iiOnScreenDisplay")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOnScreenDisplay", checked)
                StyledToolTip { text: Translation.tr("On-screen display for volume and brightness changes") }
            }

            SettingsSwitch {
                buttonIcon: "music_note"
                text: Translation.tr("Media Controls")
                setting: modulesPage.panelSetting("iiMediaControls")
                checked: modulesPage.isPanelEnabled("iiMediaControls")
                onCheckedChanged: modulesPage.setPanelEnabled("iiMediaControls", checked)
                StyledToolTip { text: Translation.tr("Floating media player controls") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.isIi && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: false
        icon: "build"
        title: Translation.tr("Utilities")

        SettingsGroup {
            SettingsSwitch {
                buttonIcon: "lock"
                text: Translation.tr("Lock Screen")
                setting: modulesPage.panelSetting("iiLock")
                checked: modulesPage.isPanelEnabled("iiLock")
                onCheckedChanged: modulesPage.setPanelEnabled("iiLock", checked)
                StyledToolTip { text: Translation.tr("Custom lock screen with clock and password input") }
            }

            SettingsSwitch {
                buttonIcon: "power_settings_new"
                text: Translation.tr("Session Screen")
                setting: modulesPage.panelSetting("iiSessionScreen")
                checked: modulesPage.isPanelEnabled("iiSessionScreen")
                onCheckedChanged: modulesPage.setPanelEnabled("iiSessionScreen", checked)
                StyledToolTip { text: Translation.tr("Power menu: lock, logout, suspend, reboot, shutdown") }
            }

            SettingsSwitch {
                buttonIcon: "admin_panel_settings"
                text: Translation.tr("Polkit Agent")
                setting: modulesPage.panelSetting("iiPolkit")
                checked: modulesPage.isPanelEnabled("iiPolkit")
                onCheckedChanged: modulesPage.setPanelEnabled("iiPolkit", checked)
                StyledToolTip { text: Translation.tr("Password prompt for administrative actions") }
            }

            SettingsSwitch {
                buttonIcon: "screenshot_region"
                text: Translation.tr("Region Selector")
                setting: modulesPage.panelSetting("iiRegionSelector")
                checked: modulesPage.isPanelEnabled("iiRegionSelector")
                onCheckedChanged: modulesPage.setPanelEnabled("iiRegionSelector", checked)
                StyledToolTip { text: Translation.tr("Screen capture, OCR text extraction, color picker") }
            }

            SettingsSwitch {
                buttonIcon: "image"
                text: Translation.tr("Wallpaper Selector")
                setting: modulesPage.panelSetting("iiWallpaperSelector")
                checked: modulesPage.isPanelEnabled("iiWallpaperSelector")
                onCheckedChanged: modulesPage.setPanelEnabled("iiWallpaperSelector", checked)
                StyledToolTip { text: Translation.tr("File picker for changing wallpaper") }
            }

            SettingsSwitch {
                buttonIcon: "keyboard"
                text: Translation.tr("Cheatsheet")
                setting: modulesPage.panelSetting("iiCheatsheet")
                checked: modulesPage.isPanelEnabled("iiCheatsheet")
                onCheckedChanged: modulesPage.setPanelEnabled("iiCheatsheet", checked)
                StyledToolTip { text: Translation.tr("Keyboard shortcuts reference overlay") }
            }

            SettingsSwitch {
                buttonIcon: "keyboard_alt"
                text: Translation.tr("On-Screen Keyboard")
                setting: modulesPage.panelSetting("iiOnScreenKeyboard")
                checked: modulesPage.isPanelEnabled("iiOnScreenKeyboard")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOnScreenKeyboard", checked)
                StyledToolTip { text: Translation.tr("Virtual keyboard for touch input") }
            }

            SettingsSwitch {
                buttonIcon: "tab"
                text: Translation.tr("Alt-Tab Switcher")
                checked: false
                enabled: false
                StyledToolTip { text: Translation.tr("Window switcher popup") }
            }

            SettingsSwitch {
                buttonIcon: "content_paste"
                text: Translation.tr("Clipboard History")
                setting: modulesPage.panelSetting("iiClipboard")
                checked: modulesPage.isPanelEnabled("iiClipboard")
                onCheckedChanged: modulesPage.setPanelEnabled("iiClipboard", checked)
                StyledToolTip { text: Translation.tr("Clipboard manager with history") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.isIi && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: false
        icon: "more_horiz"
        title: Translation.tr("Optional")

        SettingsGroup {
            SettingsSwitch {
                buttonIcon: "dock_to_bottom"
                text: Translation.tr("Dock")
                setting: modulesPage.panelSetting("iiDock")
                checked: modulesPage.isPanelEnabled("iiDock")
                onCheckedChanged: modulesPage.setPanelEnabled("iiDock", checked)
                StyledToolTip { text: Translation.tr("macOS-style dock with pinned and running apps") }
            }

            SettingsSwitch {
                buttonIcon: "rounded_corner"
                text: Translation.tr("Screen Corners")
                setting: modulesPage.panelSetting("iiScreenCorners")
                checked: modulesPage.isPanelEnabled("iiScreenCorners")
                onCheckedChanged: modulesPage.setPanelEnabled("iiScreenCorners", checked)
                StyledToolTip { text: Translation.tr("Rounded corner overlays for screens without hardware rounding") }
            }

            SettingsSwitch {
                buttonIcon: "center_focus_strong"
                text: Translation.tr("Crosshair")
                checked: false
                enabled: false
                StyledToolTip { text: Translation.tr("Gaming crosshair overlay for games without built-in crosshair") }
            }

            SettingsSwitch {
                buttonIcon: "graphic_eq"
                text: Translation.tr("EasyEffects Equalizer")
                setting: modulesPage.panelSetting("iiEqualizer")
                checked: modulesPage.isPanelEnabled("iiEqualizer")
                onCheckedChanged: modulesPage.setPanelEnabled("iiEqualizer", checked)
                StyledToolTip { text: Translation.tr("Load the native 10-band EasyEffects equalizer and its shell integration. Disabled means the equalizer panel and IPC owner are not constructed.") }
            }
        }
    }
        }
    }

    // ==================== WAFFLE ====================
    SettingsTaskLoader {
        requested: modulesPage.isWaffle && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: false
        icon: "window"
        title: Translation.tr("Waffle Core")

        SettingsGroup {
            SettingsSwitch {
                buttonIcon: "toolbar"
                text: Translation.tr("Taskbar")
                setting: modulesPage.panelSetting("wBar")
                checked: modulesPage.isPanelEnabled("wBar")
                onCheckedChanged: modulesPage.setPanelEnabled("wBar", checked)
                StyledToolTip { text: Translation.tr("Windows 11 style taskbar with app icons and system tray") }
            }

            SettingsSwitch {
                buttonIcon: "wallpaper"
                text: Translation.tr("Background")
                setting: modulesPage.panelSetting("wBackground")
                checked: modulesPage.isPanelEnabled("wBackground")
                onCheckedChanged: modulesPage.setPanelEnabled("wBackground", checked)
                StyledToolTip { text: Translation.tr("Desktop wallpaper") }
            }

            SettingsSwitch {
                buttonIcon: "grid_view"
                text: Translation.tr("Start Menu")
                setting: modulesPage.panelSetting("wStartMenu")
                checked: modulesPage.isPanelEnabled("wStartMenu")
                onCheckedChanged: modulesPage.setPanelEnabled("wStartMenu", checked)
                StyledToolTip { text: Translation.tr("Windows 11 style start menu with search and pinned apps (Super+Space)") }
            }

            SettingsSwitch {
                buttonIcon: "toggle_on"
                text: Translation.tr("Action Center")
                setting: modulesPage.panelSetting("wActionCenter")
                checked: modulesPage.isPanelEnabled("wActionCenter")
                onCheckedChanged: modulesPage.setPanelEnabled("wActionCenter", checked)
                StyledToolTip { text: Translation.tr("Quick settings panel with toggles and sliders") }
            }

            SettingsSwitch {
                buttonIcon: "notifications"
                text: Translation.tr("Notification Center")
                setting: modulesPage.panelSetting("wNotificationCenter")
                checked: modulesPage.isPanelEnabled("wNotificationCenter")
                onCheckedChanged: modulesPage.setPanelEnabled("wNotificationCenter", checked)
                StyledToolTip { text: Translation.tr("Notification panel with calendar") }
            }

            SettingsSwitch {
                buttonIcon: "notifications_active"
                text: Translation.tr("Notification Popups")
                setting: modulesPage.panelSetting("wNotificationPopup")
                checked: modulesPage.isPanelEnabled("wNotificationPopup")
                onCheckedChanged: modulesPage.setPanelEnabled("wNotificationPopup", checked)
                StyledToolTip { text: Translation.tr("Toast notifications that appear on screen (Windows 11 style)") }
            }

            SettingsSwitch {
                buttonIcon: "volume_up"
                text: Translation.tr("OSD")
                setting: modulesPage.panelSetting("wOnScreenDisplay")
                checked: modulesPage.isPanelEnabled("wOnScreenDisplay")
                onCheckedChanged: modulesPage.setPanelEnabled("wOnScreenDisplay", checked)
                StyledToolTip { text: Translation.tr("On-screen display for volume and brightness") }
            }

            SettingsSwitch {
                buttonIcon: "widgets"
                text: Translation.tr("Widgets Panel")
                setting: modulesPage.panelSetting("wWidgets")
                checked: modulesPage.isPanelEnabled("wWidgets")
                onCheckedChanged: modulesPage.setPanelEnabled("wWidgets", checked)
                StyledToolTip { text: Translation.tr("Windows 11 style widgets sidebar") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.isWaffle && modulesPage.activeSection === "modules"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "modules"
        expanded: false
        icon: "share"
        title: Translation.tr("Shared Modules")

        SettingsGroup {
            StyledText {
                Layout.fillWidth: true
                text: Translation.tr("Supporting modules used alongside Waffle")
                color: Appearance.colors.colSubtext
                font.pixelSize: Appearance.font.pixelSize.smaller
                wrapMode: Text.WordWrap
            }

            SettingsSwitch {
                buttonIcon: "blur_on"
                text: Translation.tr("Niri Overview Backdrop")
                setting: modulesPage.panelSetting("iiBackdrop")
                checked: modulesPage.isPanelEnabled("iiBackdrop")
                onCheckedChanged: modulesPage.setPanelEnabled("iiBackdrop", checked)
                StyledToolTip { text: Translation.tr("Blurred wallpaper shown in Niri's native overview (Mod+Tab)") }
            }

            SettingsSwitch {
                buttonIcon: "search"
                text: Translation.tr("Overview")
                setting: modulesPage.panelSetting("iiOverview")
                checked: modulesPage.isPanelEnabled("iiOverview")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOverview", checked)
                StyledToolTip { text: Translation.tr("Workspace grid (used by Start Menu)") }
            }

            SettingsSwitch {
                buttonIcon: "widgets"
                text: Translation.tr("Floating tools (Super+G)")
                setting: modulesPage.panelSetting("iiOverlay")
                checked: modulesPage.isPanelEnabled("iiOverlay")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOverlay", checked)
                StyledToolTip { text: Translation.tr("Floating image and widgets panel (Super+G)") }
            }

            SettingsSwitch {
                buttonIcon: "lock"
                text: Translation.tr("Lock Screen")
                setting: modulesPage.panelSetting("wLock")
                checked: modulesPage.isPanelEnabled("wLock")
                onCheckedChanged: modulesPage.setPanelEnabled("wLock", checked)
                StyledToolTip { text: Translation.tr("Custom lock screen with clock and password input") }
            }

            SettingsSwitch {
                buttonIcon: "power_settings_new"
                text: Translation.tr("Session Screen")
                setting: modulesPage.panelSetting("wSessionScreen")
                checked: modulesPage.isPanelEnabled("wSessionScreen")
                onCheckedChanged: modulesPage.setPanelEnabled("wSessionScreen", checked)
                StyledToolTip { text: Translation.tr("Power menu: lock, logout, suspend, reboot, shutdown") }
            }

            SettingsSwitch {
                buttonIcon: "admin_panel_settings"
                text: Translation.tr("Polkit Agent")
                setting: modulesPage.panelSetting("wPolkit")
                checked: modulesPage.isPanelEnabled("wPolkit")
                onCheckedChanged: modulesPage.setPanelEnabled("wPolkit", checked)
                StyledToolTip { text: Translation.tr("Password prompt for administrative actions") }
            }

            SettingsSwitch {
                buttonIcon: "screenshot_region"
                text: Translation.tr("Region Selector")
                setting: modulesPage.panelSetting("iiRegionSelector")
                checked: modulesPage.isPanelEnabled("iiRegionSelector")
                onCheckedChanged: modulesPage.setPanelEnabled("iiRegionSelector", checked)
                StyledToolTip { text: Translation.tr("Screen capture, OCR text extraction, color picker") }
            }

            SettingsSwitch {
                buttonIcon: "image"
                text: Translation.tr("Wallpaper Selector")
                setting: modulesPage.panelSetting("iiWallpaperSelector")
                checked: modulesPage.isPanelEnabled("iiWallpaperSelector")
                onCheckedChanged: modulesPage.setPanelEnabled("iiWallpaperSelector", checked)
                StyledToolTip { text: Translation.tr("File picker for changing wallpaper") }
            }

            SettingsSwitch {
                buttonIcon: "keyboard"
                text: Translation.tr("Cheatsheet")
                setting: modulesPage.panelSetting("iiCheatsheet")
                checked: modulesPage.isPanelEnabled("iiCheatsheet")
                onCheckedChanged: modulesPage.setPanelEnabled("iiCheatsheet", checked)
                StyledToolTip { text: Translation.tr("Keyboard shortcuts reference overlay") }
            }

            SettingsSwitch {
                buttonIcon: "keyboard_alt"
                text: Translation.tr("On-Screen Keyboard")
                setting: modulesPage.panelSetting("iiOnScreenKeyboard")
                checked: modulesPage.isPanelEnabled("iiOnScreenKeyboard")
                onCheckedChanged: modulesPage.setPanelEnabled("iiOnScreenKeyboard", checked)
                StyledToolTip { text: Translation.tr("Virtual keyboard for touch input") }
            }

            SettingsSwitch {
                buttonIcon: "tab"
                text: Translation.tr("Alt-Tab Switcher")
                checked: false
                enabled: false
                StyledToolTip { text: Translation.tr("Window switcher popup") }
            }

            SettingsSwitch {
                buttonIcon: "content_paste"
                text: Translation.tr("Clipboard History")
                setting: modulesPage.panelSetting("iiClipboard")
                checked: modulesPage.isPanelEnabled("iiClipboard")
                onCheckedChanged: modulesPage.setPanelEnabled("iiClipboard", checked)
                StyledToolTip { text: Translation.tr("Clipboard manager with history") }
            }

            SettingsSwitch {
                buttonIcon: "center_focus_strong"
                text: Translation.tr("Crosshair")
                checked: false
                enabled: false
                StyledToolTip { text: Translation.tr("Gaming crosshair overlay") }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.activeSection === "interface"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "interface"
        expanded: true
        icon: "aspect_ratio"
        title: Translation.tr("Display scaling")

        SettingsGroup {
            ConfigRow {
                uniform: true
                ConfigSpinBox {
                    setting: "appearance.typography.sizeScale"
                    icon: "zoom_in"
                    text: Translation.tr("UI scale (%)")
                    value: Math.round((Config.options?.appearance?.typography?.sizeScale ?? 1.0) * 100)
                    from: 50
                    to: 200
                    stepSize: 5
                    onValueModified: {
                        Config.setNestedValue("appearance.typography.sizeScale", value / 100)
                    }
                    StyledToolTip {
                        text: Translation.tr("Scale fonts and spacing throughout the shell. Takes effect immediately.")
                    }
                }
            }

            RowLayout {
                Layout.topMargin: 4
                visible: Math.abs((Config.options?.appearance?.typography?.sizeScale ?? 1.0) - 1.0) > 0.01

                RippleButtonWithIcon {
                    materialIcon: "zoom_out"
                    mainText: Translation.tr("Reset to 100%")
                    onClicked: {
                        Config.setNestedValue("appearance.typography.sizeScale", 1.0)
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.activeSection === "interface"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "interface"
        expanded: false
        icon: "wallpaper_slideshow"
        title: Translation.tr("Wallpaper selector")

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Selector style")

                ConfigSelectionArray {
                    setting: "wallpaperSelector.style"
                    currentValue: Config.options?.wallpaperSelector?.style ?? "grid"
                    options: [
                        { displayName: Translation.tr("Grid"), icon: "grid_view", value: "grid" },
                        { displayName: Translation.tr("Coverflow"), icon: "view_carousel", value: "coverflow" },
                        { displayName: Translation.tr("Launcher"), icon: "wallpaper_slideshow", value: "launcher" }
                    ]
                    onSelected: value => Config.setNestedValue("wallpaperSelector.style", value)
                }

                SettingsSwitch {
                    setting: "wallpaperSelector.coverflowView"
                    visible: (Config.options?.wallpaperSelector?.style ?? "grid") === "coverflow"
                    buttonIcon: "view_array"
                    text: Translation.tr("Skew view (parallelogram cards)")
                    checked: (Config.options?.wallpaperSelector?.coverflowView ?? "gallery") === "skew"
                    onCheckedChanged: Config.setNestedValue("wallpaperSelector.coverflowView", checked ? "skew" : "gallery")
                    StyledToolTip {
                        text: Translation.tr("Use tilted parallelogram cards instead of the hero + filmstrip layout.\nYou can also switch between views from the toolbar inside the coverflow.")
                    }
                }
            }

            ContentSubsection {
                title: Translation.tr("Behavior")

                SettingsSwitch {
                    setting: "wallpaperSelector.useSystemFileDialog"
                    buttonIcon: "open_in_new"
                    text: Translation.tr("Use system file picker")
                    checked: Config.options?.wallpaperSelector?.useSystemFileDialog ?? false
                    onCheckedChanged: Config.setNestedValue("wallpaperSelector.useSystemFileDialog", checked)
                    StyledToolTip {
                        text: Translation.tr("Use your system's native file picker instead of the built-in one")
                    }
                }
            }
        }
    }
        }
    }

    SettingsTaskLoader {
        requested: modulesPage.activeSection === "interface"
        sourceComponent: Component {
    SettingsCardSection {
        settingsTaskSection: "interface"
        expanded: false
        icon: "web_asset"
        title: Translation.tr("Settings UI")

        // The same switch sits in each design's own chrome; here it is found by search ("classic", "design").
        ContentSubsection {
            title: Translation.tr("Design")
            tooltip: Translation.tr("Classic is the Settings window of v2.33: a header with the search, a slim list of pages and every section in its own card. Every page and option is in both.")
            ConfigSelectionArray {
                setting: "material.settingsUi.design"
                currentValue: Config.options?.material?.settingsUi?.design ?? "expressive"
                onSelected: newValue => Config.setNestedValue("material.settingsUi.design", newValue)
                options: [
                    { displayName: Translation.tr("Expressive"), icon: "view_agenda", value: "expressive" },
                    { displayName: Translation.tr("Classic"), icon: "history", value: "classic" }
                ]
            }
        }

        SettingsGroup {
            ContentSubsection {
                title: Translation.tr("Settings density")
                ConfigSelectionArray {
                    setting: "material.settingsUi.density"
                    currentValue: Config.options?.material?.settingsUi?.density ?? "comfortable"
                    options: [
                        { displayName: Translation.tr("Comfortable"), icon: "expand", value: "comfortable" },
                        { displayName: Translation.tr("Compact"), icon: "compress", value: "compact" }
                    ]
                    onSelected: value => Config.setNestedValue("material.settingsUi.density", value)
                }
            }
            ContentSubsection {
                title: Translation.tr("Navigation width")
                ConfigSelectionArray {
                    setting: "material.settingsUi.navigationWidth"
                    currentValue: Config.options?.material?.settingsUi?.navigationWidth ?? "auto"
                    options: [
                        { displayName: Translation.tr("Automatic"), icon: "fit_screen", value: "auto" },
                        { displayName: Translation.tr("Narrow"), icon: "compress", value: "narrow" },
                        { displayName: Translation.tr("Wide"), icon: "expand", value: "wide" }
                    ]
                    onSelected: value => Config.setNestedValue("material.settingsUi.navigationWidth", value)
                }
            }
            SettingsSwitch {
                setting: "material.settingsUi.easyMode"
                buttonIcon: "school"
                text: Translation.tr("Easy mode (essentials only)")
                checked: Config.options?.material?.settingsUi?.easyMode ?? false
                onCheckedChanged: Config.setNestedValue("material.settingsUi.easyMode", checked)
                StyledToolTip {
                    text: Translation.tr("Show a curated set of essential settings and hide the more advanced pages and sections. Turn this off to see every page again.")
                }
            }

            SettingsSwitch {
                buttonIcon: "layers"
                text: Translation.tr("Overlay mode (live preview)")
                checked: Config.options?.material?.settingsUi?.overlayMode ?? false
                autoToggle: false
                onToggledByUser: enabled => {
                    const action = enabled ? "openOverlayAt" : "openWindowAt"
                    ShellExec.ipc("settings", action, [String(modulesPage.settingsPageIndex)])
                    if (enabled && !GlobalStates.settingsOverlayOpen)
                        Host.closeSettings()
                }
                StyledToolTip {
                    text: Translation.tr("Settings opens over the desktop, so each change shows on the bar, panels and wallpaper as you make it. Off opens it as a window.")
                }
            }

            ContentSubsection {
                title: Translation.tr("Overlay appearance")
                visible: Config.options?.material?.settingsUi?.overlayMode ?? false

                ConfigSpinBox {
                    setting: "material.settingsUi.overlayAppearance.backdropBlur"
                    icon: "blur_on"
                    text: Translation.tr("Backdrop blur (%)")
                    value: Config.options?.material?.settingsUi?.overlayAppearance?.backdropBlur ?? 0
                    from: 0
                    to: 100
                    stepSize: 10
                    onValueModified: Config.setNestedValue("material.settingsUi.overlayAppearance.backdropBlur", value)
                    StyledToolTip {
                        text: Translation.tr("Blur the wallpaper behind the Settings overlay while it is open, using the same glass the rest of the shell paints. 0 turns it off and costs nothing.")
                    }
                }

                ConfigSpinBox {
                    setting: "material.settingsUi.overlayAppearance.scrimDim"
                    icon: "water"
                    text: Translation.tr("Background dim (%)")
                    value: Config.options?.material?.settingsUi?.overlayAppearance?.scrimDim ?? 35
                    from: 0
                    to: 80
                    stepSize: 5
                    onValueModified: Config.setNestedValue("material.settingsUi.overlayAppearance.scrimDim", value)
                    StyledToolTip {
                        text: Translation.tr("How dark the backdrop behind the Settings panel should be (0 = transparent, 80 = very dark)")
                    }
                }

                // Floor is 60, not 20: the panel is a reading surface and the
                // solid styles carry no backdrop of their own, so anything lower
                // put the wallpaper straight behind the text. Both settings
                // hosts clamp on read too, so an older stored value cannot reach
                // the panel even if this page is never opened.
                ConfigSpinBox {
                    setting: "material.settingsUi.overlayAppearance.backgroundOpacity"
                    icon: "opacity"
                    text: Translation.tr("Panel background opacity (%)")
                    value: Math.round((Config.options?.material?.settingsUi?.overlayAppearance?.backgroundOpacity ?? 1.0) * 100)
                    from: 60
                    to: 100
                    stepSize: 5
                    onValueModified: Config.setNestedValue("material.settingsUi.overlayAppearance.backgroundOpacity", value / 100)
                    StyledToolTip {
                        text: Translation.tr("Opacity of the Settings panel background. Lower values let the shell show through; with a glass style it thins the frosted tint instead.")
                    }
                }
            }
        }
    }
        }
    }
}
