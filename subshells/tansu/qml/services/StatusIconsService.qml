pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter for upstream's StatusIconsService: what the bar's status pill
// shows for Wi-Fi / Ethernet, Bluetooth and the speaker, read from Ryoku's
// Network, BluetoothPower and Audio services (live, nothing polled), instead of
// scripts/system/status-icons.sh (nmcli, bluetoothctl).
//
// For each of the three:
//   <x>Shown   false when there is nothing to show (no Wi-Fi or wired device, no
//              Bluetooth adapter, no audio output): the icon is left out.
//   <x>Icon    the Material Symbols name
//   <x>State   "on" | "idle" | "off"
//   <x>Detail  one line, "Wi-Fi: HomeNet"
//
//   qs ipc call tansu-statusicons get
Singleton {
    id: root

    // ===== Wi-Fi / Ethernet =====
    readonly property bool wifiRadio: Ryoku.Network.wifiRadio
    readonly property string wifiName: Ryoku.Network.wifiConnectivity === "Connected" ? Ryoku.Network.activeSsid : ""
    readonly property string ethernetName: Ryoku.Network.kind === "ethernet" ? "connected" : ""
    readonly property bool networkKnown: Ryoku.Network.wifiPresent || Ryoku.Network.wired.present === true

    readonly property bool networkShown: root.networkKnown
    readonly property string networkIcon: {
        if (root.wifiName !== "")
            return "wifi"
        if (root.ethernetName !== "")
            return "settings_ethernet"
        return root.wifiRadio ? "wifi_find" : "wifi_off"
    }
    readonly property string networkState: {
        if (root.wifiName !== "" || root.ethernetName !== "")
            return "on"
        return root.wifiRadio ? "idle" : "off"
    }
    readonly property string networkDetail: {
        const parts = []
        if (root.wifiName !== "")
            parts.push("Wi-Fi: " + root.wifiName)
        if (root.ethernetName !== "")
            parts.push("Ethernet: " + root.ethernetName)
        if (parts.length > 0)
            return parts.join("   ·   ")
        return root.wifiRadio ? "Wi-Fi: not connected" : "Wi-Fi: off"
    }

    // ===== Bluetooth =====
    readonly property bool bluetoothShown: Ryoku.BluetoothPower.available
    readonly property bool bluetoothOn: Ryoku.BluetoothPower.enabled
    readonly property string bluetoothDevice: {
        if (!root.bluetoothOn)
            return ""
        const list = Ryoku.BluetoothPower.devices
        for (let i = 0; i < list.length; i++) {
            if (list[i].connected)
                return Ryoku.BtLink.label(list[i])
        }
        return ""
    }
    // Off, on with nothing connected, and a device connected each have their own.
    readonly property string bluetoothIcon: !root.bluetoothOn ? "bluetooth_disabled"
        : (root.bluetoothDevice !== "" ? "bluetooth_connected" : "bluetooth")
    readonly property string bluetoothState: !root.bluetoothOn ? "off"
        : (root.bluetoothDevice !== "" ? "on" : "idle")
    readonly property string bluetoothDetail: !root.bluetoothOn ? "Bluetooth: off"
        : (root.bluetoothDevice !== "" ? "Bluetooth: " + root.bluetoothDevice
                                       : "Bluetooth: on, nothing connected")

    // ===== Speaker =====
    readonly property var sinkAudio: Ryoku.Audio.sink ? Ryoku.Audio.sink.audio : null
    readonly property bool speakerShown: root.sinkAudio !== null
    readonly property bool speakerMuted: root.sinkAudio ? root.sinkAudio.muted : false
    readonly property int speakerPercent: root.sinkAudio ? Math.round(root.sinkAudio.volume * 100) : 0

    readonly property string speakerIcon: root.speakerMuted || root.speakerPercent <= 0 ? "volume_off"
        : (root.speakerPercent < 34 ? "volume_down" : "volume_up")
    readonly property string speakerState: root.speakerMuted || root.speakerPercent <= 0 ? "off" : "on"
    readonly property string speakerDetail: root.speakerMuted ? "Speaker: muted"
        : "Speaker: " + root.speakerPercent + "%"

    // The hover tag: one line per icon that is shown.
    readonly property string detail: {
        const lines = []
        if (root.networkShown)
            lines.push(root.networkDetail)
        if (root.bluetoothShown)
            lines.push(root.bluetoothDetail)
        if (root.speakerShown)
            lines.push(root.speakerDetail)
        return lines.join("\n")
    }

    // How many bars show the pill (Bar.qml counts itself in and out). Everything
    // above is live from Ryoku, so nothing starts or stops with it.
    property int watchers: 0
    readonly property bool wanted: root.watchers > 0

    function watch(delta) {
        root.watchers = Math.max(0, root.watchers + delta)
    }

    function refresh() {
    }

    IpcHandler {
        target: "tansu-statusicons"

        function get(): string {
            return root.detail
        }

        function refresh(): void {
            root.refresh()
        }
    }
}
