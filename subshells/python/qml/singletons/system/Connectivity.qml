pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Serpantinum's radio switches, answered by Ryoku's Network and
// BluetoothPower services: the daemon owns the Wi-Fi radio
// (network.wifiSetEnabled) and BluetoothPower settles rfkill, so the bar,
// panel and OSD read the same state the Hub shows.
Item {
    id: root

    readonly property bool wifiEnabled: Ryoku.Network.wifiRadio
    readonly property bool bluetoothEnabled: Ryoku.BluetoothPower.enabled
    readonly property bool airplaneMode: !wifiEnabled && !bluetoothEnabled

    // Details the network popup shows, from the daemon's network topic (no
    // probing): NetworkManager's connectivity ("full", "limited", "portal",
    // "none" or "unknown") and the joined access point's frequency.
    readonly property string connectivity: Ryoku.Network.connectivity
    readonly property var activeAccessPoint: {
        let aps = Ryoku.Network.accessPoints || [];
        for (let i = 0; i < aps.length; i++)
            if (aps[i] && aps[i].active === true) return aps[i];
        return null;
    }
    readonly property string activeFrequency: root.frequencyLabel(root.activeAccessPoint)

    function frequencyLabel(ap) {
        if (!ap || !(ap.frequency > 0)) return "";
        return ap.frequency + " MHz";
    }

    property bool wifiBeforeAirplane: true
    property bool btBeforeAirplane: true

    function setWifiEnabled(enabled) {
        Ryoku.Network.setWifiEnabled(Boolean(enabled));
    }

    function setBluetoothEnabled(enabled) {
        Ryoku.BluetoothPower.setEnabled(Boolean(enabled));
    }

    function setAirplaneMode(enabled) {
        let target = Boolean(enabled);
        if (target) {
            if (root.wifiEnabled || root.bluetoothEnabled) {
                root.wifiBeforeAirplane = root.wifiEnabled;
                root.btBeforeAirplane = root.bluetoothEnabled;
            } else {
                root.wifiBeforeAirplane = true;
                root.btBeforeAirplane = true;
            }
            root.setWifiEnabled(false);
            root.setBluetoothEnabled(false);
        } else {
            let restoreWifi = root.wifiBeforeAirplane;
            let restoreBt = root.btBeforeAirplane;
            if (!restoreWifi && !restoreBt) {
                restoreWifi = true;
                restoreBt = true;
            }
            root.setWifiEnabled(restoreWifi);
            root.setBluetoothEnabled(restoreBt);
        }
    }

    function toggleAirplaneMode() {
        root.setAirplaneMode(!root.airplaneMode);
    }
}
