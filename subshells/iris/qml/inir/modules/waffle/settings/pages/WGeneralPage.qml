pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 1
    pageTitle: Translation.tr("General")
    pageIcon: "settings"
    pageDescription: Translation.tr("System behavior and preferences")
    
    WSettingsCard {
        section: Translation.tr("Keyboard indicators")
        collapsible: true
        expanded: false
        title: Translation.tr("Keyboard popups")
        icon: "keyboard"
        description: Translation.tr("Show a popup when Caps Lock, Num Lock, or the keyboard layout changes")
        toggle: true
        checked: Config.options?.keyboardIndicators?.showPopup ?? true
        onToggled: on => Config.setNestedValue("keyboardIndicators.showPopup", on)

        WSettingsSwitch {
            label: Translation.tr("Layout popup")
            checked: Config.options?.keyboardIndicators?.popup?.layout ?? true
            onToggled: checked => Config.setNestedValue("keyboardIndicators.popup.layout", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Caps Lock popup")
            checked: Config.options?.keyboardIndicators?.popup?.caps ?? true
            onToggled: checked => Config.setNestedValue("keyboardIndicators.popup.caps", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Num Lock popup")
            checked: Config.options?.keyboardIndicators?.popup?.num ?? false
            onToggled: checked => Config.setNestedValue("keyboardIndicators.popup.num", checked)
        }
    }

    WSettingsCard {
        collapsible: true
        expanded: false
        title: Translation.tr("Keyboard panel indicators")
        icon: "keyboard-dock"
        description: Translation.tr("Show layout and lock state indicators in the bar or taskbar")
        toggle: true
        checked: Config.options?.keyboardIndicators?.showPanel ?? true
        onToggled: on => Config.setNestedValue("keyboardIndicators.showPanel", on)

        WSettingsSwitch {
            label: Translation.tr("Layout indicator")
            checked: Config.options?.keyboardIndicators?.panel?.layout ?? true
            onToggled: checked => Config.setNestedValue("keyboardIndicators.panel.layout", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Caps Lock indicator")
            checked: Config.options?.keyboardIndicators?.panel?.caps ?? true
            onToggled: checked => Config.setNestedValue("keyboardIndicators.panel.caps", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Num Lock indicator")
            checked: Config.options?.keyboardIndicators?.panel?.num ?? false
            onToggled: checked => Config.setNestedValue("keyboardIndicators.panel.num", checked)
        }
    }

    WSettingsCard {
        visible: CompositorService.isNiri
        title: Translation.tr("Window animations")
        icon: "wand"

        WSettingsRow {
            icon: "play"
            label: Translation.tr("Animation style")
            description: Translation.tr("How windows open, close and slide between columns")
        }

        WNiriAnimationPresets {}
    }

    WSettingsCard {
        title: Translation.tr("Windows")
        icon: "app-generic"
        
        WSettingsSwitch {
            setting: "reloadToasts.enable" // Ryoku: see WSettingsRow
            label: Translation.tr("Show reload notifications")
            icon: "alert"
            description: Translation.tr("Toast when Quickshell or Niri config reloads")
            checked: Config.options?.reloadToasts?.enable ?? true
            onToggled: checked => Config.setNestedValue("reloadToasts.enable", checked)
        }
        WSettingsSwitch {
            visible: CompositorService.isNiri
            label: Translation.tr("Confirm before closing")
            icon: "shield"
            description: Translation.tr("Show dialog when closing windows with Super+Q")
            checked: Config.options?.closeConfirm?.enabled ?? false
            onToggled: checked => Config.setNestedValue("closeConfirm.enabled", checked)
        }

        WSettingsSwitch {
            setting: "compositor.autoExpandSingleTilingWindow" // Ryoku: see WSettingsRow
            visible: CompositorService.isNiri
            label: Translation.tr("Auto-expand a single tiling window")
            icon: "auto"
            description: Translation.tr("Automatically maximizes a single tiling window to fill the screen. When a second window appears, the first is restored to its normal width.")
            checked: Config.options?.compositor?.autoExpandSingleTilingWindow ?? false
            onToggled: checked => Config.setNestedValue("compositor.autoExpandSingleTilingWindow", checked)
        }
    }

    WSettingsCard {
        title: Translation.tr("Welcome and rest")
        icon: "desktop"

        WSettingsSwitch {
            label: Translation.tr("Welcome screen")
            icon: "emoji-add"
            description: Translation.tr("Your picture and name once at startup, then the desktop")
            checked: Config.options?.bootGreeting?.enable ?? true
            onToggled: checked => Config.setNestedValue("bootGreeting.enable", checked)
        }

        WSettingsSwitch {
            visible: Config.options?.bootGreeting?.enable ?? true
            label: Translation.tr("Date on the welcome screen")
            icon: "schedule"
            checked: Config.options?.bootGreeting?.showDate ?? true
            onToggled: checked => Config.setNestedValue("bootGreeting.showDate", checked)
        }

        WSettingsSwitch {
            visible: Config.options?.bootGreeting?.enable ?? true
            label: Translation.tr("Weather on the welcome screen")
            icon: "weather-sunny"
            checked: Config.options?.bootGreeting?.showWeather ?? true
            onToggled: checked => Config.setNestedValue("bootGreeting.showWeather", checked)
        }

        WSettingsButton {
            label: Translation.tr("See the welcome screen")
            icon: "eye"
            buttonText: Translation.tr("Preview")
            onButtonClicked: ShellExec.ipc("greeting", "show")
        }

        WSettingsSpinBox {
            label: Translation.tr("Rest screen")
            icon: "timer"
            description: Translation.tr("The time and what plays over your wallpaper after inactivity (0 = never)")
            suffix: "s"
            from: 0; to: 1800; stepSize: 30
            value: Config.options?.idle?.restTimeout ?? 120
            onValueChanged: Config.setNestedValue("idle.restTimeout", value)
        }

        WSettingsSwitch {
            label: Translation.tr("Show media on the rest screen")
            icon: "music-note-2"
            checked: Config.options?.idle?.restMedia ?? true
            onToggled: checked => Config.setNestedValue("idle.restMedia", checked)
        }

        WSettingsButton {
            label: Translation.tr("See the rest screen")
            icon: "eye"
            buttonText: Translation.tr("Preview")
            onButtonClicked: ShellExec.ipc("rest", "show")
        }
    }

    WSettingsCard {
        title: Translation.tr("Game Mode")
        icon: "games"
        
        WSettingsSwitch {
            label: Translation.tr("Auto-detect fullscreen")
            icon: "eye"
            description: Translation.tr("Enable game mode when apps go fullscreen")
            checked: Config.options?.gameMode?.autoDetect ?? true
            onToggled: checked => Config.setNestedValue("gameMode.autoDetect", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Disable animations")
            icon: "wand"
            description: Translation.tr("Turn off UI animations in game mode")
            checked: Config.options?.gameMode?.disableAnimations ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableAnimations", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Disable effects")
            icon: "eye-off"
            description: Translation.tr("Turn off blur and shadows in game mode")
            checked: Config.options?.gameMode?.disableEffects ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableEffects", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Disable audio visualizers")
            icon: "music-note-2"
            description: Translation.tr("Stop Cava and hide audio visualizers while game mode is active")
            checked: Config.options?.gameMode?.disableVisualizers ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableVisualizers", checked)
        }

        WSettingsSwitch {
            setting: "gameMode.disableNiriAnimations" // Ryoku: see WSettingsRow
            label: Translation.tr("Disable Niri animations")
            icon: "pulse"
            description: Translation.tr("Turn off compositor animations in game mode")
            checked: Config.options?.gameMode?.disableNiriAnimations ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableNiriAnimations", checked)
        }

        WSettingsSwitch {
            visible: GameMode.discoverOverlayInstalled
            label: Translation.tr("Disable Discover overlay")
            icon: "headphones"
            description: Translation.tr("Stop discover-overlay while game mode is active")
            checked: Config.options?.gameMode?.disableDiscoverOverlay ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableDiscoverOverlay", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Minimal mode")
            icon: "leaf-two"
            description: Translation.tr("Make shell surfaces lighter while game mode is active")
            checked: Config.options?.gameMode?.minimalMode ?? true
            onToggled: checked => Config.setNestedValue("gameMode.minimalMode", checked)
        }

        WSettingsSwitch {
            setting: "gameMode.suppressNotifications" // Ryoku: see WSettingsRow
            label: Translation.tr("Suppress notifications")
            icon: "alert-off"
            description: Translation.tr("Hide notification popups while game mode is active")
            checked: Config.options?.gameMode?.suppressNotifications ?? true
            onToggled: checked => Config.setNestedValue("gameMode.suppressNotifications", checked)
        }

        WSettingsSwitch {
            setting: "gameMode.disableReloadToasts" // Ryoku: see WSettingsRow
            label: Translation.tr("Hide reload toasts")
            icon: "alert-snooze"
            description: Translation.tr("Suppress reload notifications when Game Mode is active")
            checked: Config.options?.gameMode?.disableReloadToasts ?? true
            onToggled: checked => Config.setNestedValue("gameMode.disableReloadToasts", checked)
        }
    }
}
