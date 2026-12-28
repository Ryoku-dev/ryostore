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
    settingsPageIndex: 30
    pageTitle: Translation.tr("Network & internet")
    pageIcon: "wifi-1"
    pageDescription: Translation.tr("Connections and hotspot")

    WSettingsRow {
        label: Translation.tr("Network")
        description: Network.ethernet ? Translation.tr("Ethernet") : (Network.networkName || Translation.tr("Wi-Fi"))
        icon: Network.ethernet ? "ethernet" : "wifi-1"
        clickable: true
        showChevron: true
        onClicked: AppLauncher.launchNetworkSettings(Network.ethernet)
    }

    WSettingsCard {
        title: Translation.tr("Hotspot")
        icon: "wifi-tethering"

        WSettingsTextField {
            setting: "hotspot.ssid" // Ryoku: see WSettingsRow
            label: Translation.tr("Network name (SSID)")
            icon: "wifi-tethering"
            description: Translation.tr("The name your hotspot will broadcast")
            text: Config.options?.hotspot?.ssid ?? "Shima Hotspot"
            onTextEdited: (newText) => Config.setNestedValue("hotspot.ssid", newText)
        }

        WSettingsTextField {
            setting: "hotspot.password" // Ryoku: see WSettingsRow
            label: Translation.tr("Password")
            secret: true
            icon: "key"
            description: Translation.tr("WPA2 passphrase for the hotspot")
            text: Config.options?.hotspot?.password ?? ""
            onTextEdited: (newText) => Config.setNestedValue("hotspot.password", newText)
        }

        WSettingsSwitch {
            setting: "hotspot.band" // Ryoku: see WSettingsRow
            label: Translation.tr("Use 5 GHz band")
            icon: "pulse"
            description: Translation.tr("Use 5 GHz (802.11a) instead of 2.4 GHz. Requires adapter support.")
            checked: (Config.options?.hotspot?.band ?? "bg") === "a"
            onToggled: checked => Config.setNestedValue("hotspot.band", checked ? "a" : "bg")
        }
    }
}
