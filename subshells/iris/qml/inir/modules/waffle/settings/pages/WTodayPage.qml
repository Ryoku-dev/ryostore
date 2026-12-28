pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 23
    pageTitle: Translation.tr("Today")
    pageIcon: "schedule"
    readonly property bool isWaffleActive: Config.options?.panelFamily === "waffle"

    function isPanelEnabled(id: string): bool { return (Config.options?.enabledPanels ?? []).includes(id) }
    function disabledModuleDescription(name: string): string {
        return name + " " + Translation.tr("is currently disabled in Modules. These settings will apply when you enable it.")
    }

    WSettingsCard {
        WSettingsSwitch {
            label: Translation.tr("Compact")
            icon: "panel-left-contract"
            checked: Config.options?.waffles?.widgetsPanel?.compact ?? false
            onToggled: value => Config.setNestedValue("waffles.widgetsPanel.compact", value)
        }
    }
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Today")
        icon: "apps"

        WSettingsRow {
            visible: !root.isPanelEnabled("wWidgets")
            label: Translation.tr("Module currently disabled")
            icon: "info"
            description: root.disabledModuleDescription(Translation.tr("Today"))
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show date & time")
            icon: "schedule"
            description: Translation.tr("Display date and time widget")
            checked: Config.options?.waffles?.widgetsPanel?.showDateTime ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showDateTime", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show weather")
            icon: "weather-sunny"
            description: Translation.tr("Display weather conditions widget")
            checked: Config.options?.waffles?.widgetsPanel?.showWeather ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showWeather", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Hide weather location")
            icon: "eye-off"
            description: Translation.tr("Hide the city/location name in the weather widget and taskbar button")
            checked: Config.options?.weather?.hideLocation ?? false
            onToggled: checked => Config.setNestedValue("weather.hideLocation", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show system info")
            icon: "pulse"
            description: Translation.tr("Display CPU, RAM, and disk usage")
            checked: Config.options?.waffles?.widgetsPanel?.showSystem ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showSystem", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show media controls")
            icon: "music-note-2"
            description: Translation.tr("Display now playing and media controls")
            checked: Config.options?.waffles?.widgetsPanel?.showMedia ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showMedia", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show your widgets")
            icon: "apps"
            description: Translation.tr("Cards from widgets you installed, from the Hub or your own")
            checked: Config.options?.waffles?.widgetsPanel?.showCustom ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showCustom", checked)
        }
    }

    WSettingsCard {
        collapsible: true
        expanded: false
        title: Translation.tr("Show quick actions")
        icon: "flash-on"
        description: Translation.tr("Display quick action buttons")
        toggle: true
        checked: Config.options?.waffles?.widgetsPanel?.showQuickActions ?? true
        onToggled: on => Config.setNestedValue("waffles.widgetsPanel.showQuickActions", on)

        WSettingsSwitch {
            label: Translation.tr("Files shortcut")
            icon: "folder"
            checked: Config.options?.waffles?.widgetsPanel?.showFiles ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showFiles", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Terminal shortcut")
            icon: "terminal"
            checked: Config.options?.waffles?.widgetsPanel?.showTerminal ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showTerminal", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Settings shortcut")
            icon: "settings"
            checked: Config.options?.waffles?.widgetsPanel?.showSettings ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showSettings", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Wallpaper shortcut")
            icon: "image"
            checked: Config.options?.waffles?.widgetsPanel?.showWallpaper ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showWallpaper", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Screenshot shortcut")
            icon: "screenshot"
            checked: Config.options?.waffles?.widgetsPanel?.showScreenshot ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showScreenshot", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Screen Record shortcut")
            icon: "record"
            checked: Config.options?.waffles?.widgetsPanel?.showScreenRecord ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showScreenRecord", checked)
        }
        WSettingsSwitch {
            label: Translation.tr("Session shortcut")
            icon: "power"
            checked: Config.options?.waffles?.widgetsPanel?.showSession ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showSession", checked)
        }
    }

    WSettingsCard {
        WSettingsSwitch {
            label: Translation.tr("Color Scheme selector")
            icon: "color"
            checked: Config.options?.waffles?.widgetsPanel?.showColorScheme ?? true
            onToggled: checked => Config.setNestedValue("waffles.widgetsPanel.showColorScheme", checked)
        }
    }

}
