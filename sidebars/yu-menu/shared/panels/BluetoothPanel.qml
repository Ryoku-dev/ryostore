import QtQuick
import "../parts"

// The radio, what is connected, what is paired, and a search.
PanelBody {
    id: root

    objectName: "panel-bluetooth"
    title: root.look.tr("Bluetooth")
    hasSwitch: true
    switchOn: root.backend.bluetoothEnabled
    onSwitched: on => root.backend.setBluetooth(on)
    spacing: 8

    property bool searching: false
    function search(on) {
        root.searching = on;
        root.backend.setScanning(on);
    }
    function halt() { if (root.searching) root.search(false); }
    Component.onDestruction: if (root.searching) root.backend.setScanning(false)
    // the shell gives up a search on its own after a while
    Timer {
        interval: 30000
        running: root.searching
        onTriggered: root.search(false)
    }

    readonly property var groups: [
        { label: root.look.tr("Connected"), list: root.backend.devices.filter(d => d.connected) },
        { label: root.look.tr("Paired"), list: root.backend.devices.filter(d => !d.connected && d.paired) },
        { label: root.look.tr("Found"), list: root.backend.devices.filter(d => !d.connected && !d.paired) }
    ].filter(g => g.list.length > 0)

    T {
        visible: !root.backend.bluetoothEnabled || root.groups.length === 0
        width: parent.width
        height: 40
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        look: root.look
        text: root.backend.bluetoothEnabled ? root.look.tr("No devices") : root.look.tr("Bluetooth is off")
        color: root.look.muted
    }

    Flickable {
        visible: root.backend.bluetoothEnabled && root.groups.length > 0
        width: parent.width
        height: visible ? Math.min(contentHeight, 280) : 0
        contentHeight: list.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height

        Column {
            id: list
            width: parent.width
            spacing: 6
            Repeater {
                model: root.groups
                delegate: Column {
                    id: group
                    required property var modelData
                    width: list.width
                    spacing: 4
                    Meta {
                        look: root.look
                        label: group.modelData.label
                    }
                    Repeater {
                        model: group.modelData.list
                        delegate: ListRow {
                            id: device
                            required property var modelData
                            readonly property var d: device.modelData
                            objectName: "bt-" + device.d.key
                            width: list.width
                            look: root.look
                            title: device.d.name
                            detail: device.d.busy
                                ? (device.d.paired ? root.look.tr("Connecting…") : root.look.tr("Pairing…"))
                                : device.d.connected ? root.look.tr("Tap to disconnect")
                                : device.d.paired ? root.look.tr("Tap to connect") : root.look.tr("Tap to pair")
                            icon: "bluetooth"
                            chosen: device.d.connected
                            trailing: device.d.battery >= 0 ? device.d.battery + "%" : ""
                            onClicked: root.backend.useDevice(device.d.key)
                        }
                    }
                }
            }
        }
    }

    Button {
        objectName: "search"
        visible: root.backend.bluetoothEnabled
        width: parent.width
        look: root.look
        label: root.searching ? root.look.tr("Stop searching") : root.look.tr("Search devices")
        lit: root.searching
        onClicked: root.search(!root.searching)
    }
}
