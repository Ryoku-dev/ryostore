pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.settings
import inir.modules.shared.background.edit
import inir.modules.shared.background.widgets
import inir.host

WSettingsPage {
    id: root
    settingsPageIndex: 22
    pageTitle: Translation.tr("Desktop widgets")
    pageIcon: "board"

    readonly property var legacy: ({ clock: "waffle.clock", monthCalendar: "waffle.calendar", weather: "waffle.weather" })
    readonly property var entries: DesktopWidgetRegistry.entriesFor("waffle")
    function ownOn(key: string): bool {
        return root.legacy[key] ? DesktopWidgetLayout.effectiveEnabled(root.legacy[key], false) : false
    }
    function toggle(key: string, on: bool): void {
        if (on && root.ownOn(key)) DesktopWidgetLayout.setGloballyEnabled(root.legacy[key], false)
        DesktopWidgetLayout.setGloballyEnabled(key, !on)
    }

    WidgetPortraits {
        id: portraits
        running: root.visible
        keys: root.entries.map(entry => entry.key)
        screenWidth: root.Screen.width
        screenHeight: root.Screen.height
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.bottomMargin: Lattice.space2
        spacing: Lattice.space4
        WText {
            Layout.fillWidth: true
            text: Translation.tr("Available") + "  ·  " + root.entries.length
            font.pixelSize: Lattice.bodyLarge
            font.weight: Looks.font.weight.strong
            elide: Text.ElideRight
            Accessible.role: Accessible.Heading
        }
        WButton {
            text: Translation.tr("Edit widgets")
            icon.name: "pen"
            colBackground: Looks.colors.accent
            colBackgroundHover: Looks.colors.accentHover
            colBackgroundActive: Looks.colors.accentActive
            colForeground: Looks.colors.accentFg
            onClicked: {
                ShellExec.ipc("waffleDesktop", "arrange")
                Host.closeSettings()
            }
        }
    }
    GridLayout {
        id: gallery
        Layout.fillWidth: true
        columns: Math.max(2, Math.floor((width + columnSpacing) / (Lattice.s(200) + columnSpacing)))
        uniformCellWidths: true
        columnSpacing: Looks.dp(8)
        rowSpacing: Looks.dp(8)
        Repeater {
            model: root.entries
            WWidgetPoster {
                required property var modelData
                Layout.fillWidth: true
                title: Translation.tr(modelData.name)
                picture: portraits.url(modelData.key)
                on: root.ownOn(modelData.key) || DesktopWidgetLayout.effectiveEnabled(modelData.key, modelData.defaultOn ?? false)
                onToggled: root.toggle(modelData.key, on)
            }
        }
    }
    WSettingsSection { title: Translation.tr("Windows 11"); icon: "desktop" }
    WSettingsCard {
        WSettingsSwitch {
            label: Translation.tr("Shima's own desktop")
            description: Translation.tr("Off leaves the widgets and the desktop menu to Ryoku's stage.")
            icon: "desktop"
            checked: Config.options?.ownDesktop ?? true
            onToggled: value => Config.setNestedValue("ownDesktop", value)
        }
        WSettingsSwitch {
            label: Translation.tr("Desktop Clock")
            icon: "timer"
            checked: Config.options?.waffles?.background?.widgets?.clock?.enable ?? false
            onToggled: value => Config.setNestedValue("waffles.background.widgets.clock.enable", value)
        }
        WSettingsDropdown {
            label: Translation.tr("Clock style")
            icon: "timer"
            visible: Config.options?.waffles?.background?.widgets?.clock?.enable ?? false
            currentValue: Config.options?.waffles?.background?.widgets?.clock?.style ?? "hero"
            options: [
                { value: "hero", displayName: Translation.tr("Hero") },
                { value: "balanced", displayName: Translation.tr("Balanced") },
                { value: "minimal", displayName: Translation.tr("Minimal") },
                { value: "card", displayName: Translation.tr("Card") }
            ]
            onSelected: value => Config.setNestedValue("waffles.background.widgets.clock.style", value)
        }
        WSettingsSwitch {
            label: Translation.tr("Calendar")
            icon: "schedule"
            checked: Config.options?.waffles?.background?.widgets?.calendar?.enable ?? false
            onToggled: value => Config.setNestedValue("waffles.background.widgets.calendar.enable", value)
        }
        WSettingsSwitch {
            label: Translation.tr("Weather")
            icon: "weather-sunny"
            checked: Config.options?.waffles?.background?.widgets?.weather?.enable ?? false
            onToggled: value => Config.setNestedValue("waffles.background.widgets.weather.enable", value)
        }
    }
}
