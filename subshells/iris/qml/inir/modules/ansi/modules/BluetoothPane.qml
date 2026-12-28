pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Bluetooth
import inir.services
import inir.modules.ansi.style

Pane {
    id: root
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: [...(Bluetooth.devices?.values ?? [])]
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || String(a.name).localeCompare(String(b.name)))
    readonly property bool on: root.adapter?.enabled ?? false
    readonly property bool wanted: root.live && root.visible && !root.desk
    drawing: "bluetooth"
    empty: !root.adapter ? Translation.tr("No Bluetooth here") : !root.on ? Translation.tr("Bluetooth is off") : root.devices.length === 0 ? Translation.tr("No devices found") : ""
    status: !root.on ? Translation.tr("Off") : root.adapter?.discovering ? Translation.tr("Searching") : BluetoothStatus.activeDeviceCount > 0 ? String(BluetoothStatus.activeDeviceCount) : ""
    cure: root.adapter && !root.on ? Translation.tr("Turn on") : ""
    onCured: root.adapter.enabled = true
    wants: Math.max(4, root.devices.length)
    hints: !root.adapter ? "" : "⏎ " + Translation.tr("Connect") + "  r " + Translation.tr("Search") + "  b bluetooth"
    onWantedChanged: root.search(root.wanted)
    Component.onCompleted: root.search(root.wanted)
    Component.onDestruction: root.search(false)
    function search(on: bool): void { if (root.adapter && root.on && root.adapter.discovering !== on) root.adapter.discovering = on }
    function use(device: var): void {
        if (!device) return
        if (device.connected) device.disconnect()
        else if (device.paired) device.connect()
        else device.pair()
    }
    function key(event: var): bool {
        if (event.key === Qt.Key_B && root.adapter) { root.adapter.enabled = !root.adapter.enabled; return true }
        if (event.key === Qt.Key_R) { root.search(true); return true }
        return root.on ? list.key(event) : false
    }
    TList {
        id: list
        anchors.fill: parent
        active: root.active
        model: root.on ? root.devices.length : 0
        onUsed: index => root.use(root.devices[index])
        delegate: TRow {
            id: row
            readonly property var device: root.devices[index] ?? null
            words: String(device?.name || device?.address || "")
            lead: device?.connected ? "*" : " "
            leadTone: Tui.accent
            strong: device?.connected ?? false
            tone: device?.connected ? Tui.accent : device?.paired ? Tui.fg : Tui.soft
            end: device?.connected && device.batteryAvailable ? Math.round(device.battery * 100) + "%" : device?.pairing ? Tui.say(Translation.tr("Pairing…")) : device?.paired ? "" : Tui.say(Translation.tr("New"))
        }
    }
}
