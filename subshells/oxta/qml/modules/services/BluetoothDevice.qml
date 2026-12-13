import QtQuick
import Quickshell.Bluetooth as QsBluetooth
import shell.services as Ryoku

// Ryoku adapter for Ambxst's BluetoothDevice: upstream's device API over one of
// Quickshell's BlueZ devices (BluetoothPower.devices), instead of parsing
// `bluetoothctl info`. Every value is live, so updateInfo() has nothing to read.
QtObject {
    id: root

    // The Quickshell BluetoothDevice behind this entry.
    property var source: null

    readonly property string address: root.source?.address ?? ""
    readonly property string name: root.source ? Ryoku.BtLink.label(root.source) : "Unknown"
    readonly property string icon: root.source?.icon || "bluetooth"
    readonly property bool paired: root.source?.paired ?? false
    readonly property bool connected: root.source?.connected ?? false
    readonly property bool trusted: root.source?.trusted ?? false
    // Percent, or -1 when the device reports none.
    readonly property int battery: Ryoku.BtLink.batteryLevel(root.source)
    readonly property bool batteryAvailable: battery >= 0
    readonly property bool connecting: !root.connected && root.address !== ""
        && (BluetoothService.linkingAddress === root.address
            || root.source?.state === QsBluetooth.BluetoothDeviceState.Connecting)

    signal infoUpdated()

    // Pairs if needed, trusts and connects through Ryoku's link helper.
    function connect() {
        BluetoothService.link(root.address);
    }

    function updateInfo() {
        root.infoUpdated();
    }

    function disconnect() {
        BluetoothService.disconnectDevice(root.address);
    }

    function pair() {
        BluetoothService.pairDevice(root.address);
    }

    function trust() {
        BluetoothService.trustDevice(root.address);
    }

    function forget() {
        BluetoothService.removeDevice(root.address);
    }
}
