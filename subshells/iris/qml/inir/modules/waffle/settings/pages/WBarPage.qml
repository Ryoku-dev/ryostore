pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 2
    pageTitle: Translation.tr("Taskbar")
    pageIcon: "desktop"
    pageDescription: Translation.tr("Taskbar appearance and behavior")
    
    property bool isWaffleActive: Config.options?.panelFamily === "waffle"
    
    WSettingsInfoBar {
        visible: !root.isWaffleActive
        severity: WSettingsInfoBar.Severity.Info
        message: Translation.tr("These settings only apply when using the Windows 11 (Waffle) panel style. Go to Modules to enable it.")
    }
    
    WTaskbarPreview {
        visible: root.isWaffleActive
        Layout.bottomMargin: Looks.dp(6)
    }

    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Position & Layout")
        icon: "panel-left-expand"
        
        WSettingsSwitch {
            label: Translation.tr("Bottom position")
            icon: "caret-down"
            description: Translation.tr("Place taskbar at bottom of screen")
            checked: Config.options?.waffles?.bar?.bottom ?? true
            onToggled: checked => Config.setNestedValue("waffles.bar.bottom", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Floating taskbar")
            icon: "border-outside"
            description: Translation.tr("Lift the taskbar off the screen edge, with rounded corners")
            checked: Lattice.barFloating
            onToggled: checked => Config.setNestedValue("waffles.bar.floating", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Left-align apps")
            icon: "chevron-left"
            description: Translation.tr("Align taskbar apps to the left instead of center")
            checked: Config.options?.waffles?.bar?.leftAlignApps ?? false
            onToggled: checked => Config.setNestedValue("waffles.bar.leftAlignApps", checked)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Icons")
        icon: "apps"
        
        WSettingsSwitch {
            label: Translation.tr("Tint app icons")
            icon: "dark-theme"
            description: Translation.tr("Apply accent color to taskbar app icons")
            checked: Config.options?.waffles?.bar?.monochromeIcons ?? false
            onToggled: checked => Config.setNestedValue("waffles.bar.monochromeIcons", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Tint tray icons")
            icon: "eyedropper"
            description: Translation.tr("Apply accent color to system tray icons")
            checked: Config.options?.waffles?.bar?.tintTrayIcons ?? false
            onToggled: checked => Config.setNestedValue("waffles.bar.tintTrayIcons", checked)
        }

        WSettingsSpinBox {
            label: Translation.tr("Taskbar icon size")
            icon: "apps"
            suffix: "px"
            from: 20; to: 40; stepSize: 1
            value: Config.options?.waffles?.bar?.iconSize ?? 26
            onValueChanged: Config.setNestedValue("waffles.bar.iconSize", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Search app icon size")
            icon: "search"
            suffix: "px"
            from: 16; to: 40; stepSize: 1
            value: Config.options?.waffles?.bar?.searchIconSize ?? 24
            onValueChanged: Config.setNestedValue("waffles.bar.searchIconSize", value)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Desktop Peek")
        icon: "eye"
        
        WSettingsSwitch {
            label: Translation.tr("Enable hover peek")
            icon: "eye"
            description: Translation.tr("Show desktop when hovering the corner button")
            checked: Config.options?.waffles?.bar?.desktopPeek?.hoverPeek ?? false
            onToggled: checked => Config.setNestedValue("waffles.bar.desktopPeek.hoverPeek", checked)
        }
        
        WSettingsSpinBox {
            visible: Config.options?.waffles?.bar?.desktopPeek?.hoverPeek ?? false
            label: Translation.tr("Hover delay")
            icon: "timer"
            suffix: "ms"
            from: 100; to: 2000; stepSize: 100
            value: Config.options?.waffles?.bar?.desktopPeek?.hoverDelay ?? 500
            onValueChanged: Config.setNestedValue("waffles.bar.desktopPeek.hoverDelay", value)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Clock & Notifications")
        icon: "arrow-clockwise"
        
        WSettingsSwitch {
            label: Translation.tr("Show seconds")
            icon: "schedule"
            description: Translation.tr("Display seconds in taskbar clock")
            checked: Config.options?.time?.secondPrecision ?? false
            onToggled: checked => Config.setNestedValue("time.secondPrecision", checked)
        }
        
        WSettingsSwitch {
            label: Translation.tr("Show unread count")
            icon: "alert-filled"
            description: Translation.tr("Display notification count badge on clock")
            checked: Config.options?.waffles?.bar?.notifications?.showUnreadCount ?? true
            onToggled: checked => Config.setNestedValue("waffles.bar.notifications.showUnreadCount", checked)
        }

        WSettingsSwitch {
            label: Translation.tr("Activation watermark")
            icon: "key"
            description: Translation.tr("Show a fake activation message on the taskbar")
            checked: Config.options?.waffles?.bar?.activationWatermark?.enable ?? false
            onToggled: checked => Config.setNestedValue("waffles.bar.activationWatermark.enable", checked)
        }
    }
    
    WSettingsCard {
        visible: root.isWaffleActive
        title: Translation.tr("Updates")
        icon: "arrow-sync"
        
        WSettingsSpinBox {
            setting: "updates.checkInterval" // Ryoku: see WSettingsRow
            label: Translation.tr("Check interval")
            icon: "arrow-clockwise"
            suffix: "m"
            from: 15; to: 1440; stepSize: 15
            value: Config.options?.updates?.checkInterval ?? 120
            onValueChanged: Config.setNestedValue("updates.checkInterval", value)
        }
        
        WSettingsSpinBox {
            label: Translation.tr("Show icon threshold")
            icon: "alert"
            description: Translation.tr("Show update icon when packages exceed this")
            from: 1; to: 200; stepSize: 5
            value: Config.options?.updates?.adviseUpdateThreshold ?? 10
            onValueChanged: Config.setNestedValue("updates.adviseUpdateThreshold", value)
        }
        
        WSettingsSpinBox {
            label: Translation.tr("Warning threshold")
            icon: "battery-warning"
            description: Translation.tr("Show warning color when packages exceed this")
            from: 10; to: 500; stepSize: 10
            value: Config.options?.updates?.stronglyAdviseUpdateThreshold ?? 50
            onValueChanged: Config.setNestedValue("updates.stronglyAdviseUpdateThreshold", value)
        }
    }

    // What stands outside the taskbar too, whatever family is worn.
    WSettingsCard {
        title: Translation.tr("Ryoku Updates")
        icon: "arrow-sync"

        WSettingsSwitch {
            label: Translation.tr("Watch for Ryoku updates")
            icon: "arrow-sync"
            checked: Config.options?.shellUpdates?.enabled ?? true
            onToggled: checked => Config.setNestedValue("shellUpdates.enabled", checked)
        }

        WSettingsSpinBox {
            setting: "shellUpdates.checkIntervalMinutes" // Ryoku: see WSettingsRow
            visible: Config.options?.shellUpdates?.enabled ?? true
            label: Translation.tr("Check every")
            icon: "timer"
            suffix: " min"
            from: 60; to: 1440; stepSize: 60
            value: Config.options?.shellUpdates?.checkIntervalMinutes ?? 360
            onValueChanged: Config.setNestedValue("shellUpdates.checkIntervalMinutes", value)
        }

        WSettingsSwitch {
            setting: "shellUpdates.openTerminalOnUpdate" // Ryoku: see WSettingsRow
            visible: Config.options?.shellUpdates?.enabled ?? true
            label: Translation.tr("Update in a terminal")
            icon: "terminal"
            checked: Config.options?.shellUpdates?.openTerminalOnUpdate ?? true
            onToggled: checked => Config.setNestedValue("shellUpdates.openTerminalOnUpdate", checked)
        }

        WSettingsSpinBox {
            setting: "shellUpdates.remindDays" // Ryoku: see WSettingsRow
            visible: Config.options?.shellUpdates?.enabled ?? true
            label: Translation.tr("Say it again after")
            icon: "alert-snooze"
            suffix: " d"
            specialValueText: Translation.tr("Only once")
            from: 0; to: 30; stepSize: 1
            value: Config.options?.shellUpdates?.remindDays ?? 3
            onValueChanged: Config.setNestedValue("shellUpdates.remindDays", value)
        }

        WSettingsTextField {
            setting: "apps.update" // Ryoku: see WSettingsRow
            label: Translation.tr("Update command")
            icon: "terminal"
            description: Translation.tr("What updates the packages, in your terminal")
            placeholderText: "ryoku update"
            text: Config.options?.apps?.update ?? ""
            onTextEdited: newText => Config.setNestedValue("apps.update", newText)
        }
    }

    WSettingsCard {
        title: Translation.tr("System readings")
        icon: "pulse"

        WSettingsSpinBox {
            label: Translation.tr("Read every")
            icon: "timer"
            suffix: "ms"
            from: 500; to: 10000; stepSize: 250
            value: Config.options?.resources?.updateInterval ?? 3000
            onValueChanged: Config.setNestedValue("resources.updateInterval", value)
        }

        WSettingsSwitch {
            label: Translation.tr("Read the GPU")
            icon: "pulse"
            checked: Config.options?.resources?.monitorGpu ?? true
            onToggled: checked => Config.setNestedValue("resources.monitorGpu", checked)
        }
    }
}
