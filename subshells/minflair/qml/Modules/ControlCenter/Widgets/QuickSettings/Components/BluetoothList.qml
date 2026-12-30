import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku

ConnectionList {
    id: root

    property var btList: []
    property string expandedMac: ""
    readonly property var pairedList: {
        let res = [];
        for (let i = 0; i < root.btList.length; i++) {
            if (root.btList[i].paired || root.btList[i].connected)
                res.push(root.btList[i]);

        }
        return res;
    }
    readonly property var availableList: {
        let res = [];
        for (let i = 0; i < root.btList.length; i++) {
            if (!root.btList[i].paired && !root.btList[i].connected)
                res.push(root.btList[i]);

        }
        return res;
    }

    signal connect(string mac)

    function deviceIcon(device) {
        if (device.icon) {
            const systemIcon = Quickshell.iconPath(device.icon, true);
            if (systemIcon)
                return systemIcon;

        }
        return Qt.resolvedUrl("../../../../../assets/bluetooth.svg");
    }

    function deviceType(icon) {
        const value = String(icon || "").toLowerCase();
        if (value.includes("headset"))
            return "Headset";

        if (value.includes("headphone"))
            return "Headphones";

        if (value.includes("speaker") || value.includes("audio"))
            return "Audio device";

        if (value.includes("phone"))
            return "Phone";

        if (value.includes("computer") || value.includes("laptop"))
            return "Computer";

        if (value.includes("keyboard"))
            return "Keyboard";

        if (value.includes("mouse"))
            return "Mouse";

        if (value.includes("game"))
            return "Game controller";

        if (value.includes("printer"))
            return "Printer";

        if (value.includes("camera"))
            return "Camera";

        return "";
    }

    function deviceDetails(device) {
        const details = [];
        if (device.battery !== undefined && device.battery !== null) {
            const battery = Number(device.battery);
            details.push({
                "label": "Battery",
                "value": battery + "%",
                "progress": battery
            });
        }
        const type = deviceType(device.icon);
        if (type)
            details.push({
            "label": "Device type",
            "value": type
        });

        if (device.trusted !== undefined && device.trusted !== null)
            details.push({
            "label": "Trusted",
            "value": device.trusted ? "Yes" : "No"
        });

        details.push({
            "label": "Address",
            "value": String(device.mac || ""),
            "copyable": true
        });
        return details;
    }

    function deviceAction(mac, action) {
        const dev = Ryoku.BluetoothPower.devices.find((d) => d && d.address === mac);
        if (dev)
            dev[action]();
    }

    onExpandedChanged: {
        if (!expanded)
            expandedMac = "";

    }
    knownItems: root.pairedList
    availableItems: root.availableList
    emptyIcon: "bluetooth-off"
    emptyHint: "Make sure device is in pairing mode"
    emptyText: "No devices found"
    scanningText: "Searching for devices..."
    knownTitle: "PAIRED DEVICES"
    availableTitle: "AVAILABLE DEVICES"

    knownDelegate: ControlCenterListDelegate {
        Layout.fillWidth: true
        width: parent.width
        titleText: modelData.name
        subtitleText: modelData.connected ? "Connected" : "Paired"
        details: root.deviceDetails(modelData)
        iconName: root.deviceIcon(modelData)
        isActive: modelData.connected
        menuExpanded: root.expandedMac === modelData.mac
        onMenuToggleRequested: root.expandedMac = root.expandedMac === modelData.mac ? "" : modelData.mac
        onMenuCloseRequested: root.expandedMac = ""
        canForget: true
        canDisconnect: modelData.connected
        onConnectRequested: root.connect(modelData.mac)
        onActionClicked: {
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "bluetooth"]);
        }
        onDisconnectClicked: {
            root.deviceAction(modelData.mac, "disconnect");
        }
        onForgetClicked: {
            root.deviceAction(modelData.mac, "forget");
        }
    }

    availableDelegate: ControlCenterListDelegate {
        Layout.fillWidth: true
        width: parent.width
        titleText: modelData.name
        subtitleText: "Available"
        iconName: root.deviceIcon(modelData)
        details: root.deviceDetails(modelData)
        isActive: false
        menuExpanded: root.expandedMac === modelData.mac
        onMenuToggleRequested: root.expandedMac = root.expandedMac === modelData.mac ? "" : modelData.mac
        onMenuCloseRequested: root.expandedMac = ""
        onConnectRequested: root.connect(modelData.mac)
    }

}
