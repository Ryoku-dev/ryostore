// Ryoku adapter for minflair's BluetoothControl: replaces the bluetooth.py
// status/scan/connect processes with Ryoku.BluetoothPower (adapter, devices),
// Ryoku.BluetoothDiscovery (scan ownership) and Ryoku.BtLink (link helper).
// Public members kept: expanded, isScanning, btList, isVisible, toggle(),
// scan(), connect().
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import shell.services as Ryoku
import "../../../../../Core"
import "../../../../../Core/Components"

QuickSettingsTile {
    id: root

    property bool expanded: false
    property bool isScanning: Ryoku.BluetoothPower.adapter !== null && Ryoku.BluetoothPower.adapter.discovering === true
    // Ryoku: adapter and devices come from Ryoku.BluetoothPower (BlueZ through
    // Quickshell); connecting goes through Ryoku's shared link helper.
    property var btList: root.isActive ? Ryoku.BluetoothPower.devices.filter((d) => {
        return !!d;
    }).map((d) => {
        return {
            "name": Ryoku.BtLink.label(d),
            "mac": d.address,
            "connected": d.connected,
            "paired": d.paired || d.bonded
        };
    }) : []
    property bool isVisible: true
    readonly property bool scanVisible: isVisible && visible && expanded && isActive
    property string connectionStatus: ""
    readonly property bool isConnecting: Ryoku.BluetoothPower.devices.some((d) => !!d && (d.pairing || d.state === BluetoothDeviceState.Connecting))

    function toggle() {
        Ryoku.BluetoothPower.toggle();
    }

    function scan() {
        if (!root.isActive)
            return ;

        Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, true);
    }

    function connect(mac) {
        const dev = Ryoku.BluetoothPower.devices.find((d) => {
            return d && d.address === mac;
        });
        if (dev && dev.connected)
            dev.disconnect();
        else
            Quickshell.execDetached(Ryoku.BtLink.linkCommand(mac));
    }

    visible: Ryoku.BluetoothPower.available
    isActive: Ryoku.BluetoothPower.enabled
    hasMenu: true
    icon: root.isActive ? "bluetooth" : "bluetooth-off"
    label: "Bluetooth"
    subtitle: {
        if (!isActive)
            return "Off";

        for (let i = 0; i < btList.length; i++) {
            if (btList[i].connected)
                return btList[i].name;

        }
        return "Disconnected";
    }
    onClicked: root.toggle()
    onExpandedChanged: {
        if (expanded)
            scan();
        else
            Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false);
    }
    onIsActiveChanged: {
        if (!isActive) {
            expanded = false;
            Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false);
        }
    }
    Component.onDestruction: Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false)

}
