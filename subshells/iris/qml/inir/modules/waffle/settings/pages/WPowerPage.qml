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
    settingsPageIndex: 28
    pageTitle: Translation.tr("Power")
    pageIcon: "battery-charge"
    pageDescription: Translation.tr("Battery, idle and sleep")

    WSettingsCard {
        title: Translation.tr("Battery")
        icon: "battery-full"

        WSettingsSpinBox {
            label: Translation.tr("Low battery warning")
            icon: "battery-warning"
            suffix: "%"
            from: 5; to: 50; stepSize: 5
            value: Config.options?.battery?.low ?? 20
            onValueChanged: Config.setNestedValue("battery.low", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Critical battery")
            icon: "battery-0"
            description: Translation.tr("Auto-suspend threshold")
            suffix: "%"
            from: 1; to: 20; stepSize: 1
            value: Config.options?.battery?.critical ?? 5
            onValueChanged: Config.setNestedValue("battery.critical", value)
        }

        WSettingsSwitch {
            setting: "battery.notifyFull" // Ryoku: see WSettingsRow
            label: Translation.tr("Full battery notification")
            icon: "battery-charge"
            checked: Config.options?.battery?.notifyFull ?? true
            onToggled: checked => Config.setNestedValue("battery.notifyFull", checked)
        }

        WSettingsSwitch {
            setting: "battery.chargeLimit.enable" // Ryoku: see WSettingsRow
            property bool _ready: false
            label: Translation.tr("Charge limit")
            icon: "battery-saver"
            description: !Battery.chargeLimitSupported
                ? Translation.tr("Not supported on this device")
                : Battery.chargeLimitAdjustable
                    ? Translation.tr("Limit maximum charge to preserve battery health")
                    : Translation.tr("Use your device's built-in battery conservation mode (requires polkit)")
            enabled: Battery.chargeLimitSupported
            checked: Config.options?.battery?.chargeLimit?.enable ?? false
            Component.onCompleted: _ready = true
            onToggled: checked => {
                if (_ready && checked !== (Config.options?.battery?.chargeLimit?.enable ?? false))
                    Config.setNestedValue("battery.chargeLimit.enable", checked)
            }
        }

        WSettingsSpinBox {
            setting: "battery.chargeLimit.threshold" // Ryoku: see WSettingsRow
            property bool _ready: false
            visible: Battery.chargeLimitAdjustable
            enabled: Config.options?.battery?.chargeLimit?.enable ?? false
            label: Translation.tr("Charge limit threshold")
            icon: "battery-8"
            suffix: "%"
            from: 20; to: 100; stepSize: 5
            value: Config.options?.battery?.chargeLimit?.threshold ?? 80
            Component.onCompleted: _ready = true
            onValueChanged: {
                if (_ready && value !== (Config.options?.battery?.chargeLimit?.threshold ?? 80))
                    Config.setNestedValue("battery.chargeLimit.threshold", value)
            }
        }

        WSettingsDropdown {
            label: Translation.tr("Charged notice")
            icon: "battery-full"
            currentValue: Config.options?.battery?.full ?? 101
            options: [
                { value: 101, displayName: Translation.tr("Never") },
                { value: 80, displayName: "80%" },
                { value: 90, displayName: "90%" },
                { value: 100, displayName: Translation.tr("Full") }
            ]
            onSelected: newValue => Config.setNestedValue("battery.full", newValue)
        }

        WSettingsSwitch {
            label: Translation.tr("Suspend when almost empty")
            icon: "battery-0"
            checked: Config.options?.battery?.automaticSuspend ?? false
            onToggled: checked => Config.setNestedValue("battery.automaticSuspend", checked)
        }

        WSettingsSpinBox {
            visible: Config.options?.battery?.automaticSuspend ?? false
            label: Translation.tr("Suspend at")
            icon: "battery-0"
            suffix: "%"
            from: 1; to: 10; stepSize: 1
            value: Config.options?.battery?.suspend ?? 3
            onValueChanged: Config.setNestedValue("battery.suspend", value)
        }

        WSettingsSwitch {
            setting: "powerProfiles.restoreOnStart" // Ryoku: see WSettingsRow
            label: Translation.tr("Keep the power profile after a restart")
            icon: "power"
            checked: Config.options?.powerProfiles?.restoreOnStart ?? true
            onToggled: checked => Config.setNestedValue("powerProfiles.restoreOnStart", checked)
        }
    }

    WSettingsCard {
        title: Translation.tr("Idle & Sleep")
        icon: "weather-moon"

        WSettingsSpinBox {
            label: Translation.tr("Screen off timeout")
            icon: "flash-off"
            description: Translation.tr("Turn off screen after inactivity (0 = never)")
            suffix: "s"
            from: 0; to: 1800; stepSize: 30
            value: Config.options?.idle?.screenOffTimeout ?? 300
            onValueChanged: Config.setNestedValue("idle.screenOffTimeout", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Lock timeout")
            icon: "lock-closed"
            description: Translation.tr("Lock screen after inactivity (0 = never)")
            suffix: "s"
            from: 0; to: 3600; stepSize: 60
            value: Config.options?.idle?.lockTimeout ?? 600
            onValueChanged: Config.setNestedValue("idle.lockTimeout", value)
        }

        WSettingsSpinBox {
            label: Translation.tr("Suspend timeout")
            icon: "weather-moon"
            description: Translation.tr("Suspend after inactivity (0 = never)")
            suffix: "s"
            from: 0; to: 7200; stepSize: 60
            value: Config.options?.idle?.suspendTimeout ?? 0
            onValueChanged: Config.setNestedValue("idle.suspendTimeout", value)
        }

        WSettingsSwitch {
            setting: "idle.lockBeforeSleep" // Ryoku: see WSettingsRow
            label: Translation.tr("Lock before sleep")
            icon: "lock-closed"
            description: Translation.tr("Lock screen before suspending")
            checked: Config.options?.idle?.lockBeforeSleep ?? true
            onToggled: checked => Config.setNestedValue("idle.lockBeforeSleep", checked)
        }
    }

    WSettingsCard {
        collapsible: true
        expanded: false
        title: Translation.tr("Separate timeouts on battery")
        icon: "battery-5"
        description: Translation.tr("Use shorter idle timeouts while unplugged")
        toggle: false // Ryoku: separate battery times are always on
        checked: Config.options?.idle?.onBattery?.enable ?? false
        onToggled: on => Config.setNestedValue("idle.onBattery.enable", on)

        WSettingsSpinBox {
            visible: Battery.available
            label: Translation.tr("Battery: screen off")
            icon: "desktop"
            suffix: "s"
            from: 0; to: 3600; stepSize: 30
            value: Config.options?.idle?.onBattery?.screenOffTimeout ?? 120
            onValueChanged: Config.setNestedValue("idle.onBattery.screenOffTimeout", value)
        }
        WSettingsSpinBox {
            visible: Battery.available
            label: Translation.tr("Battery: lock")
            icon: "lock-closed"
            suffix: "s"
            from: 0; to: 7200; stepSize: 30
            value: Config.options?.idle?.onBattery?.lockTimeout ?? 300
            onValueChanged: Config.setNestedValue("idle.onBattery.lockTimeout", value)
        }
        WSettingsSpinBox {
            visible: Battery.available
            label: Translation.tr("Battery: suspend")
            icon: "weather-moon"
            suffix: "s"
            from: 0; to: 7200; stepSize: 60
            value: Config.options?.idle?.onBattery?.suspendTimeout ?? 600
            onValueChanged: Config.setNestedValue("idle.onBattery.suspendTimeout", value)
        }
    }
}
