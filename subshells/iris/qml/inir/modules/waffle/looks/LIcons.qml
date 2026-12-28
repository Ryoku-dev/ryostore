pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import inir.services

Singleton {
    id: root

    function wifi(strength: real): string {
        return strength > 75 ? "wifi-1" : strength > 50 ? "wifi-2" : strength > 25 ? "wifi-3" : "wifi-4"
    }
    readonly property string network: Network.ethernet ? "ethernet"
        : Network.wifiEnabled && Network.wifiStatus === "connected" ? root.wifi(Network.networkStrength)
        : Network.wifiStatus === "connecting" ? "wifi-4"
        : Network.wifiEnabled ? "wifi-warning" : "wifi-off"
    readonly property string battery: !(Battery?.available ?? false) ? "battery-0"
        : Battery.isCharging ? "battery-charge"
        : Battery.isCriticalAndNotCharging ? "battery-warning"
        : Battery.percentage >= 0.95 ? "battery-full"
        : `battery-${Math.max(0, Math.min(9, Math.floor(Battery.percentage * 10)))}`
    readonly property string volume: {
        const audio = Audio?.sink?.audio
        if (audio?.muted ?? false) return "speaker-mute"
        const level = audio?.volume ?? 0
        return level <= 0 ? "speaker-0" : level < 0.34 ? "speaker-0" : level < 0.67 ? "speaker-1" : "speaker-2"
    }
    readonly property string mic: (Audio?.micMuted ?? false) ? "mic-off" : "mic"
    readonly property string bluetooth: !(BluetoothStatus?.enabled ?? false) ? "bluetooth-disabled"
        : (BluetoothStatus?.connected ?? false) ? "bluetooth-connected" : "bluetooth"
    readonly property string nightLight: (Hyprsunset?.active ?? false) ? "weather-moon" : "weather-moon-off"
    readonly property string notifications: (Notifications?.silent ?? false) ? "alert-snooze" : "alert"
    readonly property string powerProfile: {
        const profile = PowerProfilePersistence.available ? PowerProfiles.profile : PowerProfile.Balanced
        return profile === PowerProfile.PowerSaver ? "leaf-two" : profile === PowerProfile.Performance ? "top-speed" : "flash"
    }

    function audioDevice(node: var): string {
        if (!node?.isSink) return "mic"
        const label = `${node?.nickname ?? ""} ${node?.description ?? ""} ${node?.name ?? ""}`
        if (/monitor|hdmi|displayport/i.test(label)) return "desktop-speaker"
        if (/headset|headphone|bluez|wireless|earbud/i.test(label)) return "headphones"
        return "speaker"
    }
    function audioApp(node: var): string {
        const named = AppSearch.guessIcon(node?.properties?.["application.icon-name"] ?? "")
        return AppSearch.iconExists(named) ? named : AppSearch.guessIcon(node?.properties?.["node.name"] ?? "")
    }
    function bluetoothDevice(device: var): string {
        const kind = String(device?.icon ?? "")
        return /headset|headphones/.test(kind) ? "headphones" : /audio/.test(kind) ? "speaker"
            : /phone/.test(kind) ? "phone" : /keyboard/.test(kind) ? "keyboard" : /mouse|input/.test(kind) ? "cursor" : "bluetooth"
    }
}
