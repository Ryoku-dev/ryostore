pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir.services
import inir.services.deferred
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 8
    pageTitle: Translation.tr("Waffle Style")
    pageIcon: "desktop"
    pageDescription: Translation.tr("Windows 11 style customization")
    
    property bool isWaffleActive: Config.options?.panelFamily === "waffle"
    // Helper to check if a module is enabled
    function isPanelEnabled(panelId: string): bool {
        return (Config.options?.enabledPanels ?? []).includes(panelId)
    }

    function disabledModuleDescription(moduleName: string): string {
        return moduleName + " " + Translation.tr("is currently disabled in Modules. These settings will apply when you enable it.")
    }
    
    WSettingsInfoBar {
        visible: !root.isWaffleActive
        severity: WSettingsInfoBar.Severity.Info
        message: Translation.tr("These settings only apply when using the Windows 11 (Waffle) panel style. Go to Modules to enable it.")
    }

    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Alt+Tab Switcher")
        icon: "apps"

        WSettingsDropdown {
            // Niri's own switcher is the choice here; under Umbriel Alt+Tab is iNiR's.
            visible: false // Ryoku binds Alt+Tab
            label: Translation.tr("Alt+Tab opens")
            icon: "keyboard"
            description: NiriKeybinds.altTabSource === "custom"
                ? Translation.tr("Alt+Tab is bound in your own Niri binds. Choosing here takes it over; your line stays as it is.")
                : Translation.tr("Niri's Recent Windows, or this switcher with the style below")
            currentValue: NiriKeybinds.altTabSource
            options: [
                { value: "niri", displayName: Translation.tr("Niri's Recent Windows") },
                { value: "inir", displayName: Translation.tr("Shima switcher") }
            ]
            onSelected: newValue => NiriKeybinds.setAltTabSource(newValue)
        }

        WSettingsDrawn {
            label: Translation.tr("Style")
            art: "switcher"
            description: Translation.tr("Visual layout of the window switcher")
            currentValue: Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
            options: [
                { value: "thumbnails", displayName: Translation.tr("Thumbnails") },
                { value: "cards", displayName: Translation.tr("Cards") },
                { value: "compact", displayName: Translation.tr("Compact") },
                { value: "list", displayName: Translation.tr("List") },
                { value: "skew", displayName: Translation.tr("Skew previews") },
                { value: "none", displayName: Translation.tr("Disabled") }
            ]
            onSelected: newValue => {
                Config.setNestedValue("waffles.altSwitcher.preset", newValue)
                Config.setNestedValue("waffles.altSwitcher.noVisualUi", newValue === "none")
            }
        }
        
        WSettingsSwitch {
            label: Translation.tr("Quick switch")
            icon: "flash-on"
            description: Translation.tr("Single Alt+Tab switches instantly without UI")
            checked: Config.options?.waffles?.altSwitcher?.quickSwitch ?? false
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.quickSwitch", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("No visual UI")
            icon: "eye-off"
            description: Translation.tr("Switch windows without showing overlay")
            enabled: {
                const preset = Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
                return preset !== "skew" && preset !== "none"
            }
            checked: {
                const preset = Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails"
                if (preset === "none")
                    return true
                if (preset === "skew")
                    return false
                return Config.options?.waffles?.altSwitcher?.noVisualUi ?? false
            }
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.noVisualUi", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Most recent first")
            icon: "arrow-counterclockwise"
            description: Translation.tr("Order windows by most recently used")
            checked: Config.options?.waffles?.altSwitcher?.useMostRecentFirst ?? true
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.useMostRecentFirst", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Auto-hide")
            icon: "eye-off"
            description: Translation.tr("Switches to the pick after the delay, even with Alt still held")
            checked: Config.options?.waffles?.altSwitcher?.autoHide ?? true
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.autoHide", checked)
        }
        
        WSettingsSpinBox {
            visible: Config.options?.waffles?.altSwitcher?.autoHide ?? true
            label: Translation.tr("Auto-hide delay")
            icon: "timer"
            suffix: "ms"
            from: 100; to: 2000; stepSize: 100
            value: Config.options?.waffles?.altSwitcher?.autoHideDelayMs ?? 500
            onValueChanged: Config.setNestedValue("waffles.altSwitcher.autoHideDelayMs", value)
        }

        WSettingsSwitch {
            label: Translation.tr("Close on window focus")
            icon: "dismiss"
            checked: Config.options?.waffles?.altSwitcher?.closeOnFocus ?? true
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.closeOnFocus", checked)
        }

        WSettingsSpinBox {
            visible: (Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails") === "thumbnails"
            label: Translation.tr("Thumbnail width")
            icon: "image-copy"
            suffix: "px"
            from: 150; to: 500; stepSize: 20
            value: Config.options?.waffles?.altSwitcher?.thumbnailWidth ?? 280
            onValueChanged: Config.setNestedValue("waffles.altSwitcher.thumbnailWidth", value)
        }

        WSettingsSpinBox {
            visible: (Config.options?.waffles?.altSwitcher?.preset ?? "thumbnails") === "thumbnails"
            label: Translation.tr("Thumbnail height")
            icon: "image"
            suffix: "px"
            from: 100; to: 400; stepSize: 20
            value: Config.options?.waffles?.altSwitcher?.thumbnailHeight ?? 180
            onValueChanged: Config.setNestedValue("waffles.altSwitcher.thumbnailHeight", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Background dim")
            icon: "dark-theme"
            description: Translation.tr("Scrim opacity behind the switcher")
            suffix: "%"
            from: 0; to: 100; stepSize: 5
            value: Math.round((Config.options?.waffles?.altSwitcher?.scrimOpacity ?? 0.4) * 100)
            onValueChanged: Config.setNestedValue("waffles.altSwitcher.scrimOpacity", value / 100.0)
        }

        WSettingsSwitch {
            label: Translation.tr("Show Niri overview while switching")
            icon: "open"
            description: Translation.tr("Open compositor overview alongside the switcher")
            checked: Config.options?.waffles?.altSwitcher?.showOverviewWhileSwitching ?? false
            onToggled: checked => Config.setNestedValue("waffles.altSwitcher.showOverviewWhileSwitching", checked)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Task View")
        icon: "task-view-dark"

        WSettingsRow {
            visible: !root.isPanelEnabled("wTaskView")
            label: Translation.tr("Module currently disabled")
            icon: "info"
            description: root.disabledModuleDescription(Translation.tr("Task View"))
        }
        
        WSettingsDrawn {
            label: Translation.tr("View mode")
            art: "desktops"
            description: Translation.tr("Carousel shows desktops equally. Centered highlights the active one.")
            currentValue: Config.options?.waffles?.taskView?.mode ?? "centered"
            options: [
                { value: "carousel", displayName: Translation.tr("Carousel") },
                { value: "centered", displayName: Translation.tr("Centered focus") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.taskView.mode", newValue)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Close on window select")
            icon: "dismiss"
            description: Translation.tr("Exit Task View when clicking a window")
            checked: Config.options?.waffles?.taskView?.closeOnSelect ?? false
            onToggled: checked => Config.setNestedValue("waffles.taskView.closeOnSelect", checked)
        }
    }

    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Behavior")
        icon: "settings"
        
        WSettingsSwitch {
            label: Translation.tr("Allow multiple panels open")
            icon: "panel-left-expand"
            description: Translation.tr("Keep start menu open when opening action center")
            checked: Config.options?.waffles?.behavior?.allowMultiplePanels ?? false
            onToggled: checked => Config.setNestedValue("waffles.behavior.allowMultiplePanels", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Smoother menu animations")
            icon: "wand"
            description: Translation.tr("Use smoother closing animations for popups")
            checked: Config.options?.waffles?.tweaks?.smootherMenuAnimations ?? true
            onToggled: checked => Config.setNestedValue("waffles.tweaks.smootherMenuAnimations", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Switch handle position fix")
            icon: "settings"
            description: Translation.tr("Fix toggle switch handle alignment")
            checked: Config.options?.waffles?.tweaks?.switchHandlePositionFix ?? true
            onToggled: checked => Config.setNestedValue("waffles.tweaks.switchHandlePositionFix", checked)
        }
    }

    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Settings UI")
        icon: "settings"
        WSettingsDropdown {
            label: Translation.tr("Navigation")
            icon: "panel-left-expand"
            currentValue: Config.options?.waffles?.settings?.navigation ?? "auto"
            options: [
                { value: "auto", displayName: Translation.tr("Automatic") },
                { value: "expanded", displayName: Translation.tr("Expanded") },
                { value: "compact", displayName: Translation.tr("Compact") }
            ]
            onSelected: value => Config.setNestedValue("waffles.settings.navigation", value)
        }
    }

    WSettingsCard {
        title: Translation.tr("Family Transition")
        icon: "arrow-sync"

        WSettingsSwitch {
            label: Translation.tr("Animated transition")
            icon: "wand"
            description: Translation.tr("Smooth animated overlay when switching between panel families")
            checked: Config.options?.familyTransitionAnimation ?? true
            onToggled: checked => Config.setNestedValue("familyTransitionAnimation", checked)
        }
    }
    
    // Weather configuration - shared with ii family
    WSettingsCard {
        title: Translation.tr("Weather")
        icon: "weather-sunny"
        
        WSettingsSwitch {
            label: Translation.tr("Weather")
            icon: "weather-sunny"
            checked: Config.options?.weather?.enable ?? true
            onToggled: checked => Config.setNestedValue("weather.enable", checked)
        }

        WSettingsTextField {
            label: Translation.tr("City")
            icon: "globe-search"
            description: Translation.tr("Leave empty to auto-detect from IP")
            placeholderText: Translation.tr("e.g. Buenos Aires, London, Tokyo")
            text: Config.options?.weather?.city ?? ""
            onTextEdited: newText => Config.setNestedValue("weather.city", newText)
        }
        
        WSettingsTextField {
            setting: "weather.manualLat" // Ryoku: see WSettingsRow
            label: Translation.tr("Latitude")
            icon: "globe-search"
            description: Translation.tr("Manual latitude (overrides city). e.g. -34.6037")
            placeholderText: Translation.tr("e.g. -34.6037")
            text: {
                const v = Config.options?.weather?.manualLat ?? 0;
                return v !== 0 ? String(v) : "";
            }
            onTextEdited: newText => {
                const num = parseFloat(newText);
                Config.setNestedValue("weather.manualLat", isNaN(num) ? 0 : num);
            }
        }
        
        WSettingsTextField {
            setting: "weather.manualLon" // Ryoku: see WSettingsRow
            label: Translation.tr("Longitude")
            icon: "globe-search"
            description: Translation.tr("Manual longitude (overrides city). e.g. -58.3816")
            placeholderText: Translation.tr("e.g. -58.3816")
            text: {
                const v = Config.options?.weather?.manualLon ?? 0;
                return v !== 0 ? String(v) : "";
            }
            onTextEdited: newText => {
                const num = parseFloat(newText);
                Config.setNestedValue("weather.manualLon", isNaN(num) ? 0 : num);
            }
        }
        
        WSettingsSwitch {
            setting: "weather.enableGPS" // Ryoku: see WSettingsRow
            label: Translation.tr("Use GPS location")
            icon: "globe-search"
            description: Translation.tr("Uses GPS when no manual location is set (requires geoclue)")
            checked: Config.options?.weather?.enableGPS ?? false
            onToggled: checked => Config.setNestedValue("weather.enableGPS", checked)
        }
        
        // Current detected location
        WSettingsRow {
            visible: Weather.location.valid && !Weather.hideLocation
            label: Translation.tr("Detected location")
            icon: "pin"
            description: Weather.location.name || (Weather.location.lat + ", " + Weather.location.lon)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Use Fahrenheit")
            icon: "weather-sunny"
            description: Translation.tr("Display temperature in °F instead of °C")
            checked: Config.options?.weather?.useUSCS ?? false
            onToggled: checked => Config.setNestedValue("weather.useUSCS", checked)
        }
        
        WSettingsSpinBox {
            setting: "weather.fetchInterval" // Ryoku: see WSettingsRow
            label: Translation.tr("Update interval")
            icon: "arrow-sync"
            description: Translation.tr("How often to refresh weather data")
            suffix: " min"
            from: 5; to: 60; stepSize: 5
            value: Config.options?.weather?.fetchInterval ?? 10
            onValueChanged: Config.setNestedValue("weather.fetchInterval", value)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Calendar")
        icon: "news"

        WSettingsRow {
            visible: !root.isPanelEnabled("wNotificationCenter")
            label: Translation.tr("Module currently disabled")
            icon: "info"
            description: root.disabledModuleDescription(Translation.tr("Calendar / Notification Center"))
        }
        
        WSettingsSwitch {
            label: Translation.tr("Force 2-char day names")
            icon: "news"
            description: Translation.tr("Use Mo, Tu, We instead of Mon, Tue, Wed")
            checked: Config.options?.waffles?.calendar?.force2CharDayOfWeek ?? true
            onToggled: checked => Config.setNestedValue("waffles.calendar.force2CharDayOfWeek", checked)
        }
    }
}
