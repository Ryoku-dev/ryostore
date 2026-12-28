pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.settings

WSettingsPage {
    id: root
    settingsPageIndex: 31
    pageTitle: Translation.tr("Notifications")
    pageIcon: "alert"
    pageDescription: Translation.tr("Banners and history")

    WSettingsCard {
        title: Translation.tr("Notifications")
        icon: "alert"

        WSettingsSpinBox {
            setting: "notifications.timeoutNormal" // Ryoku: see WSettingsRow
            label: Translation.tr("Normal timeout")
            icon: "arrow-clockwise"
            description: Translation.tr("How long normal notifications stay visible")
            suffix: "ms"
            from: 1000; to: 30000; stepSize: 1000
            value: Config.options?.notifications?.timeoutNormal ?? 7000
            onValueChanged: Config.setNestedValue("notifications.timeoutNormal", value)
        }

        WSettingsSpinBox {
            setting: "notifications.timeoutLow" // Ryoku: see WSettingsRow
            label: Translation.tr("Low priority timeout")
            icon: "alert-snooze"
            suffix: "ms"
            from: 1000; to: 30000; stepSize: 1000
            value: Config.options?.notifications?.timeoutLow ?? 5000
            onValueChanged: Config.setNestedValue("notifications.timeoutLow", value)
        }

        WSettingsSpinBox {
            setting: "notifications.timeoutCritical" // Ryoku: see WSettingsRow
            label: Translation.tr("Critical timeout")
            icon: "alert-filled"
            description: Translation.tr("0 = never auto-dismiss")
            suffix: "ms"
            from: 0; to: 30000; stepSize: 1000
            value: Config.options?.notifications?.timeoutCritical ?? 0
            onValueChanged: Config.setNestedValue("notifications.timeoutCritical", value)
        }

        WSettingsSpinBox {
            setting: "notifications.maxPopupLifetime" // Ryoku: see WSettingsRow
            label: Translation.tr("Longest a banner stays")
            icon: "timer"
            description: Translation.tr("Even ones that ask to stay leave after this.")
            suffix: "s"
            specialValueText: Translation.tr("No limit")
            from: 0; to: 120; stepSize: 5
            value: Math.round((Config.options?.notifications?.maxPopupLifetime ?? 30000) / 1000)
            onValueChanged: Config.setNestedValue("notifications.maxPopupLifetime", value * 1000)
        }

        WSettingsSwitch {
            setting: "notifications.ignoreAppTimeout" // Ryoku: see WSettingsRow
            label: Translation.tr("Ignore app timeout")
            icon: "alert-off"
            description: Translation.tr("Always use your timeout settings instead of app-defined ones")
            checked: Config.options?.notifications?.ignoreAppTimeout ?? false
            onToggled: checked => Config.setNestedValue("notifications.ignoreAppTimeout", checked)
        }

        WSettingsDropdown {
            label: Translation.tr("Popup position")
            icon: "panel-left-expand"
            currentValue: Config.options?.waffles?.notifications?.position ?? "topRight"
            options: [
                { value: "topLeft", displayName: Translation.tr("Top Left") },
                { value: "topRight", displayName: Translation.tr("Top Right") },
                { value: "bottomLeft", displayName: Translation.tr("Bottom Left") },
                { value: "bottomRight", displayName: Translation.tr("Bottom Right") }
            ]
            onSelected: newValue => Config.setNestedValue("waffles.notifications.position", newValue)
        }

        WSettingsSwitch {
            label: Translation.tr("Do Not Disturb")
            icon: "weather-moon"
            description: Translation.tr("Silence all notifications")
            checked: Config.options?.notifications?.silent ?? false
            onToggled: checked => Config.setNestedValue("notifications.silent", checked)
        }

        WSettingsTextField {
            setting: "notifications.blockedApps" // Ryoku: see WSettingsRow
            label: Translation.tr("Blocked apps")
            icon: "alert-off"
            description: Translation.tr("Comma-separated app or service names. Blocked notifications never enter history or popups.")
            placeholderText: Translation.tr("Discord, Slack, Spotify")
            text: (Config.options?.notifications?.blockedApps ?? []).join(", ")
            onEditingFinished: newText => {
                const seen = ({})
                const apps = newText.split(",").map(value => value.trim()).filter(value => {
                    const key = value.toLowerCase()
                    if (key.length === 0 || seen[key]) return false
                    seen[key] = true
                    return true
                })
                Config.setNestedValue("notifications.blockedApps", apps)
                Config.flushWrites()
            }
        }
    }

    // a SettingsExpander with its toggle, as Windows draws one: the header turns quiet hours on, the window sits inside
    // (two full setting rows squeezed into one line drew a field inside a card inside a card)
    WSettingsCard {
        setting: "notifications.quietHours.enable" // Ryoku: see WSettingsRow
        collapsible: true
        expanded: false
        title: Translation.tr("Quiet hours")
        icon: "weather-moon"
        description: Translation.tr("Hold back popups during a daily window. Notifications still reach the history.")
        toggle: true
        checked: Config.options?.notifications?.quietHours?.enable ?? false
        onToggled: on => Config.setNestedValue("notifications.quietHours.enable", on)

        WSettingsTextField {
            setting: "notifications.quietHours.start" // Ryoku: see WSettingsRow
            label: Translation.tr("From")
            icon: "timer"
            placeholderText: "22:00"
            text: Config.options?.notifications?.quietHours?.start ?? "22:00"
            // textEdited fires per keystroke; only persist a complete HH:MM.
            onTextEdited: newText => {
                if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(newText))
                    Config.setNestedValue("notifications.quietHours.start", newText)
            }
        }
        WSettingsTextField {
            setting: "notifications.quietHours.end" // Ryoku: see WSettingsRow
            label: Translation.tr("Until")
            icon: "timer"
            placeholderText: "08:00"
            text: Config.options?.notifications?.quietHours?.end ?? "08:00"
            onTextEdited: newText => {
                if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(newText))
                    Config.setNestedValue("notifications.quietHours.end", newText)
            }
        }
    }
}
