pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick
import "../ryoku"

Singleton {
    id: root

    readonly property bool available: Bluetooth.adapters.values.length > 0
    readonly property bool enabled: Bluetooth.defaultAdapter?.enabled ?? false
    readonly property BluetoothDevice firstActiveDevice: Bluetooth.defaultAdapter?.devices.values.find(device => device.connected) ?? null
    readonly property int activeDeviceCount: Bluetooth.defaultAdapter?.devices.values.filter(device => device.connected).length ?? 0
    readonly property bool connected: Bluetooth.devices.values.some(d => d.connected)

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property string adapterId: root.adapter?.adapterId ?? ""
    readonly property string adapterName: root.adapter?.name ?? ""
    /**
     * True while the radio is killswitched. BlueZ reports both kinds of block as
     * the same adapter state, so `hardBlocked` is what decides whether the user
     * can do anything about it — a soft block is what `setEnabled` clears.
     */
    readonly property bool blocked: root.adapter?.state === BluetoothAdapterState.Blocked
    property bool softBlocked: false
    property bool hardBlocked: false
    readonly property bool discovering: root.adapter?.discovering ?? false
    /** BlueZ publishes the adapter's address, but Quickshell does not expose it. */
    property string adapterAddress: ""

    function startDiscovery(): void {
        if (!root.adapter || !root.enabled || root.adapter.discovering)
            return;
        root.adapter.discovering = true;
    }

    function stopDiscovery(): void {
        if (!root.adapter?.discovering)
            return;
        root.adapter.discovering = false;
    }

    onBlockedChanged: rfkillState.running = true
    onAdapterIdChanged: root.readAdapterAddress()
    Component.onCompleted: {
        rfkillState.running = true;
        root.readAdapterAddress();
        root.resortDeviceLists();
    }

    function readAdapterAddress(): void {
        root.adapterAddress = "";
        if (root.adapterId.length === 0)
            return;
        // The path is built here rather than bound: a binding is re-evaluated
        // after `running` is set, so the process would start on the previous
        // adapter id — an empty one, the first time round.
        adapterAddressProc.command = ["busctl", "--system", "get-property", "org.bluez",
            `/org/bluez/${root.adapterId}`, "org.bluez.Adapter1", "Address"];
        adapterAddressProc.running = true;
    }

    Process {
        id: rfkillState
        command: ["rfkill", "-n", "-o", "TYPE,SOFT,HARD", "list", "bluetooth"]
        stdout: StdioCollector {
            onStreamFinished: {
                // "bluetooth blocked unblocked" — one line per radio.
                const line = text.trim().split("\n").find(entry => entry.includes("bluetooth")) ?? "";
                const fields = line.trim().split(/\s+/);
                root.softBlocked = fields[1] === "blocked";
                root.hardBlocked = fields[2] === "blocked";
            }
        }
    }

    Process {
        id: adapterAddressProc
        stdout: StdioCollector {
            onStreamFinished: {
                const match = text.match(/"([0-9A-Fa-f:]+)"/);
                root.adapterAddress = match ? match[1].toUpperCase() : "";
            }
        }
    }

    // === Power control ===
    // Writing the adapter's Powered property over D-Bus fails silently while the
    // radio is rfkill soft-blocked (BlueZ reports PowerState "off-blocked"), so
    // clear the killswitch first and only then power the adapter on.
    function setEnabled(on: bool): void {
        if (!Bluetooth.defaultAdapter) return;
        if (!on) {
            Bluetooth.defaultAdapter.enabled = false;
            return;
        }
        unblockProcess.running = true;
    }

    function toggle(): void {
        root.setEnabled(!root.enabled);
    }

    Process {
        id: unblockProcess
        command: ["rfkill", "unblock", "bluetooth"]
        onExited: (exitCode, exitStatus) => {
            rfkillState.running = true;
            if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = true;
            // The kernel may still be settling the rfkill state, so power on again
            // shortly after in case the first write landed too early.
            powerOnRetry.restart();
        }
    }

    Timer {
        id: powerOnRetry
        interval: 400
        onTriggered: {
            if (Bluetooth.defaultAdapter && !Bluetooth.defaultAdapter.enabled)
                Bluetooth.defaultAdapter.enabled = true;
        }
    }

    // === Connection tracking ===
    signal deviceConnected(BluetoothDevice device)
    signal deviceDisconnected(BluetoothDevice device)

    onDeviceConnected: device => SoundService.playEvent("devices", "device-added")
    onDeviceDisconnected: device => SoundService.playEvent("devices", "device-removed")

    property var _previousConnectedAddresses: []
    property bool _initialized: false

    // Ryoku adapter: no poll. Ryoku's BtLink watches every device's connected edge and
    // reassigns `since` on each one, so a link coming up or going down is announced (and
    // its sound played) at once, with or without a panel open.
    Connections {
        target: RyokuHost.btLink
        function onSinceChanged() { Qt.callLater(root._checkConnectionChanges); }
    }

    // The sorted lists follow the devices themselves: one arriving or leaving, or a
    // connected, paired or name change. A scan can report several changes a second, so
    // they coalesce into at most one resort per resortSoon interval.
    Instantiator {
        model: Bluetooth.devices
        delegate: QtObject {
            required property BluetoothDevice modelData
            readonly property bool watchConnected: modelData?.connected ?? false
            readonly property bool watchPaired: modelData?.paired ?? false
            readonly property string watchName: modelData?.name ?? ""
            onWatchConnectedChanged: root.scheduleResort()
            onWatchPairedChanged: root.scheduleResort()
            onWatchNameChanged: root.scheduleResort()
        }
        onObjectAdded: root.scheduleResort()
        onObjectRemoved: root.scheduleResort()
    }

    function scheduleResort(): void {
        if (!resortSoon.running)
            resortSoon.start();
    }

    Timer {
        id: resortSoon
        interval: 500
        onTriggered: root._checkConnectionChanges()
    }

    // The first snapshot waits for BlueZ to list the devices already connected at login,
    // so those are not announced as new connections.
    Timer {
        interval: 2000
        running: true
        onTriggered: root._checkConnectionChanges()
    }

    function _checkConnectionChanges() {
        root.resortDeviceLists();

        const currentConnected = Bluetooth.devices.values.filter(d => d.connected);
        const currentAddresses = currentConnected.map(d => d.address);

        // Skip initial snapshot to avoid false positives on startup
        if (!_initialized) {
            _previousConnectedAddresses = currentAddresses;
            _initialized = true;
            return;
        }

        // Find newly connected devices
        for (const device of currentConnected) {
            if (!_previousConnectedAddresses.includes(device.address)) {
                root.deviceConnected(device);
            }
        }

        // Find disconnected devices
        for (const addr of _previousConnectedAddresses) {
            if (!currentAddresses.includes(addr)) {
                const device = Bluetooth.devices.values.find(d => d.address === addr);
                if (device) root.deviceDisconnected(device);
            }
        }

        _previousConnectedAddresses = currentAddresses;
    }

    function sortFunction(a, b) {
        // Ones with meaningful names before MAC addresses
        const macRegex = /^([0-9A-Fa-f]{2}-){5}[0-9A-Fa-f]{2}$/;
        const aIsMac = macRegex.test(a.name);
        const bIsMac = macRegex.test(b.name);
        if (aIsMac !== bIsMac)
            return aIsMac ? 1 : -1;

        // Alphabetical by name
        return a.name.localeCompare(b.name);
    }
    // These used to be live bindings reading `.connected`/`.paired`/`.name` off
    // every known device, which subscribes each list to every device's state.
    // During active discovery BlueZ can report several new or changed devices
    // a second, so each one forced three full filter+sort passes and handed
    // every listener (the Bluetooth tab's three Repeaters, the sidebar dialog,
    // quick toggles...) a brand-new array — freezing the tab the moment it
    // started scanning. Recomputed explicitly instead, on the same 500ms
    // cadence as the connection tracking above.
    property list<var> connectedDevices: []
    property list<var> pairedButNotConnectedDevices: []
    property list<var> unpairedDevices: []
    property list<var> friendlyDeviceList: []

    /**
     * The first connected phone, for the island's phone bubble. BlueZ names it by icon
     * ("phone"); "audio-headphones" contains the same word, hence the second test.
     */
    readonly property var phoneDevice: root.connectedDevices.find(d => {
        const icon = d?.icon ?? "";
        return icon.includes("phone") && !icon.includes("headphones");
    }) ?? null

    function resortDeviceLists(): void {
        const values = Bluetooth.devices.values;
        root.connectedDevices = values.filter(d => d.connected).sort(root.sortFunction);
        root.pairedButNotConnectedDevices = values.filter(d => d.paired && !d.connected).sort(root.sortFunction);
        root.unpairedDevices = values.filter(d => !d.paired && !d.connected).sort(root.sortFunction);
        root.friendlyDeviceList = [
            ...root.connectedDevices,
            ...root.pairedButNotConnectedDevices,
            ...root.unpairedDevices
        ];
    }
}
