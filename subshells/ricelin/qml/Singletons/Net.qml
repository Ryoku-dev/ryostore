pragma Singleton
import Quickshell
import shell.services as Platform

Singleton {
    readonly property var wifiDev: Platform.Network.wifiPresent ? Platform.Network.wifi : null
    readonly property bool wifiOn: Platform.Network.wifiRadio
    readonly property real wifiLevel: Platform.Network.level
    readonly property var btAdapter: Platform.BluetoothPower.adapter
    readonly property bool btPresent: Platform.BluetoothPower.available
    readonly property bool btOn: Platform.BluetoothPower.enabled
    readonly property var connected: Platform.BluetoothPower.devices.filter(d => d && d.connected)
    readonly property int connectedCount: connected.length
    readonly property int lowestBattery: {
        let lowest = -1;
        for (const d of connected) {
            let b = Number(d.battery);
            if (!Number.isFinite(b) || b <= 0) continue;
            if (b <= 1) b *= 100;
            b = Math.round(b);
            if (lowest < 0 || b < lowest) lowest = b;
        }
        return lowest;
    }

    function toggleWifi() { Platform.Network.setWifiEnabled(!wifiOn); }
    function toggleBt() { Platform.BluetoothPower.toggle(); }
}
