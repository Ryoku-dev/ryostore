pragma Singleton
import QtQuick
import Quickshell.Bluetooth
import shell.services as Ryoku

// Upstream's Bluetooth contract over BlueZ as Ryoku holds it: no script, no
// poll. A scan this panel starts is stopped when it closes or after 15 seconds.
QtObject {
    id: root

    readonly property var _adapter: Ryoku.BluetoothPower.adapter
    readonly property bool initialized: true
    readonly property bool loading: false
    readonly property bool available: Ryoku.BluetoothPower.available
    readonly property bool powered: Ryoku.BluetoothPower.enabled
    readonly property bool discovering: powered && Ryoku.BluetoothDiscovery.scanning(_adapter)
    readonly property bool discoverable: _adapter?.discoverable ?? false
    readonly property string alias: _adapter?.name ?? ""
    readonly property var devices: (Ryoku.BluetoothPower.devices || []).map(d => ({
        address: d.address || "", name: d.name || d.deviceName || d.address || "",
        paired: d.paired === true || d.bonded === true, connected: d.connected === true,
        battery: d.batteryAvailable ? Math.round(d.battery * 100) : null, icon: d.icon || ""
    }))
    readonly property bool busy: (Ryoku.BluetoothPower.devices || []).some(d => d.pairing === true
        || d.state === BluetoothDeviceState.Connecting || d.state === BluetoothDeviceState.Disconnecting)
    property string error: ""
    property bool _scanRequested: false
    property int _subscribers: 0

    function acquire() { _subscribers++ }
    function release() {
        _subscribers = Math.max(0, _subscribers - 1)
        if (_subscribers === 0 && _scanRequested) stopScan()
    }
    function refresh(silent) {}
    function setPowered(value) {
        if (!value) stopScan()
        Ryoku.BluetoothPower.setEnabled(value)
    }
    function setDiscoverable(value) {
        if (_adapter) _adapter.discoverable = value
    }
    function startScan() {
        if (!powered) return
        _scanRequested = true
        scanTimeout.restart()
        Ryoku.BluetoothDiscovery.setDiscovering(root, _adapter, true)
    }
    function stopScan() {
        scanTimeout.stop()
        _scanRequested = false
        Ryoku.BluetoothDiscovery.setDiscovering(root, _adapter, false)
    }
    function _device(address) {
        return (Ryoku.BluetoothPower.devices || []).find(d => d.address === address) || null
    }
    // The daemon's fallback snapshot has no device objects to call.
    function connect(address) {
        const d = _device(address)
        if (d && typeof d.connect === "function") d.connect()
    }
    function disconnect(address) {
        const d = _device(address)
        if (d && typeof d.disconnect === "function") d.disconnect()
    }
    function pair(address) {
        const d = _device(address)
        if (d && typeof d.pair === "function") d.pair()
    }
    function setTrusted(address, value) {
        const d = _device(address)
        if (d) d.trusted = value
    }
    function remove(address) {
        const d = _device(address)
        if (d && typeof d.forget === "function") d.forget()
    }

    property Timer scanTimeout: Timer {
        interval: 15000
        onTriggered: root.stopScan()
    }
}
