pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku

// Ryoku adapter for Ambxst's BluetoothService. Upstream ran bluetoothctl from
// QML and polled it every five seconds. Here the radio, the device list and
// every link state come live from Ryoku's BluetoothPower (Quickshell's BlueZ
// client plus the daemon's bluetooth feed). Scans go through
// BluetoothDiscovery's shared ownership, and connecting and pairing go through
// the link helper every Ryoku surface uses (BtLink.linkCommand). The public
// names are upstream's, so the dashboard panels are unchanged.
Singleton {
    id: root

    readonly property bool enabled: Ryoku.BluetoothPower.enabled
    readonly property bool discovering: Ryoku.BluetoothPower.adapter?.discovering ?? false
    readonly property int connectedDevices: root.devices.filter(d => d && d.connected).length
    readonly property bool connected: root.connectedDevices > 0

    // One BluetoothDevice per BlueZ device, kept stable while the device exists.
    property list<BluetoothDevice> devices: []

    // Connected first, then paired, then by name (upstream's order).
    readonly property list<var> friendlyDeviceList: [...root.devices].sort((a, b) => {
        if (a.connected && !b.connected) return -1;
        if (!a.connected && b.connected) return 1;
        if (a.paired && !b.paired) return -1;
        if (!a.paired && b.paired) return 1;
        return (a.name || "").localeCompare(b.name || "");
    })

    // A power switch is in flight until Ryoku reports the radio settled; a radio
    // that never settles (hard-blocked) stops counting as busy after a while.
    property bool powerPending: false
    readonly property bool linking: linkProc.running
    readonly property bool isUpdating: root.linking || (root.powerPending && !Ryoku.BluetoothPower.settled)

    // The address the link helper is working on, and the ones waiting behind it.
    property string linkingAddress: ""
    property var linkQueue: []

    readonly property var sources: Ryoku.BluetoothPower.devices
    onSourcesChanged: root.reconcile()
    Component.onCompleted: root.reconcile()
    Component.onDestruction: root.stopDiscovery()

    function reconcile(): void {
        const previous = Array.from(root.devices);
        const kept = [];
        for (const source of Array.from(root.sources || [])) {
            if (!source)
                continue;
            const existing = previous.find(d => d.source === source);
            kept.push(existing ?? deviceComp.createObject(root, { source: source }));
        }
        for (const device of previous) {
            if (kept.indexOf(device) < 0)
                device.destroy();
        }
        root.devices = kept;
    }

    function deviceFor(address: string): var {
        return Array.from(root.devices).find(d => d.address === address) ?? null;
    }

    // Control functions
    function setEnabled(value: bool): void {
        root.powerPending = true;
        powerSettle.restart();
        Ryoku.BluetoothPower.setEnabled(value);
    }

    function toggle(): void {
        setEnabled(!enabled);
    }

    function startDiscovery(): void {
        if (!root.enabled)
            return;
        Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, true);
        scanTimer.restart();
    }

    function stopDiscovery(): void {
        scanTimer.stop();
        Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false);
    }

    // Pairs when needed, trusts and connects, one device at a time.
    function link(address: string): void {
        if (!address)
            return;
        if (linkProc.running) {
            if (address !== root.linkingAddress && root.linkQueue.indexOf(address) < 0)
                root.linkQueue = root.linkQueue.concat([address]);
            return;
        }
        root.linkingAddress = address;
        linkProc.collected = "";
        linkProc.command = Ryoku.BtLink.linkCommand(address);
        linkProc.running = true;
    }

    function connectDevice(address: string): void {
        root.link(address);
    }

    function disconnectDevice(address: string): void {
        root.deviceFor(address)?.source?.disconnect();
    }

    function pairDevice(address: string): void {
        root.link(address);
    }

    function trustDevice(address: string): void {
        const source = root.deviceFor(address)?.source;
        if (source)
            source.trusted = true;
    }

    function removeDevice(address: string): void {
        root.deviceFor(address)?.source?.forget();
    }

    // Upstream refreshed by polling bluetoothctl; Ryoku's state is live, so these
    // only re-read the device list.
    function updateStatus(): void {
        root.reconcile();
    }

    function updateDevices(): void {
        root.reconcile();
    }

    function initialize(): void {
        root.reconcile();
    }

    // Upstream's raw command runner. Nothing in 0xta runs Bluetooth commands
    // itself any more, so a caller learns that instead of silently doing nothing.
    function runAsync(command, environment = {}) {
        const message = "0xta BluetoothService: '" + (command?.[0] ?? "") + "' is not run; Bluetooth goes through Ryoku";
        console.error(message);
        return Promise.reject(message);
    }

    Timer {
        id: scanTimer
        interval: 15000
        repeat: false
        onTriggered: root.stopDiscovery()
    }

    Timer {
        id: powerSettle
        interval: 8000
        repeat: false
        onTriggered: root.powerPending = false
    }

    Connections {
        target: Ryoku.BluetoothPower
        function onSettledChanged() {
            if (Ryoku.BluetoothPower.settled)
                root.powerPending = false;
        }
    }

    Process {
        id: linkProc
        property string collected: ""
        stdout: StdioCollector { onStreamFinished: linkProc.collected += this.text }
        stderr: StdioCollector { onStreamFinished: linkProc.collected += this.text }
        onExited: code => {
            if (code !== 0) {
                const lines = linkProc.collected.trim().split("\n");
                console.error(`Failed to connect to ${root.linkingAddress}: ${lines[lines.length - 1] || ("exit " + code)}`);
            }
            root.linkingAddress = "";
            const next = root.linkQueue[0];
            root.linkQueue = root.linkQueue.slice(1);
            if (next)
                Qt.callLater(() => root.link(next));
        }
    }

    Component {
        id: deviceComp
        BluetoothDevice {}
    }
}
