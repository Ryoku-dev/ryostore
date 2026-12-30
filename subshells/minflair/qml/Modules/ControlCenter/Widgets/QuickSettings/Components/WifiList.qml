import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku

ConnectionList {
    id: root

    property var wifiList: []
    property string expandedSsid: ""
    readonly property var savedList: {
        let res = [];
        for (let i = 0; i < root.wifiList.length; i++) {
            if (root.wifiList[i].saved || root.wifiList[i].active)
                res.push(root.wifiList[i]);

        }
        return res;
    }
    readonly property var availableList: {
        let res = [];
        for (let i = 0; i < root.wifiList.length; i++) {
            if (!root.wifiList[i].saved && !root.wifiList[i].active)
                res.push(root.wifiList[i]);

        }
        return res;
    }

    signal connect(string ssid)

    function getWifiIcon(signal) {
        let sig = parseInt(signal) || 0;
        if (sig <= 25)
            return "wifi-0";

        if (sig <= 50)
            return "wifi-1";

        if (sig <= 75)
            return "wifi-2";

        return "wifi";
    }

    function getSignalQuality(signal) {
        let sig = Number(signal) || 0;
        if (sig < 30)
            return "Weak";

        if (sig < 55)
            return "Fair";

        if (sig < 75)
            return "Good";

        return "Excellent";
    }

    function getSecurity(network) {
        const security = String(network.security || "").trim();
        return (!security || security === "--") ? "Open" : security;
    }

    function wifiDetailsFor(network) {
        return [{
            "label": "Frequency",
            "value": String(network.frequency || "")
        }, {
            "label": "Security",
            "value": getSecurity(network)
        }, {
            "label": "Signal",
            "value": getSignalQuality(network.signal)
        }];
    }

    onExpandedChanged: {
        if (!expanded)
            expandedSsid = "";

    }
    knownItems: root.savedList
    availableItems: root.availableList
    emptyIcon: "wifi-off"
    emptyHint: "Make sure Wi-Fi is turned on or tap reload"
    emptyText: "No networks found"
    scanningText: "Searching for networks..."
    knownTitle: "SAVED NETWORKS"
    availableTitle: "AVAILABLE NETWORKS"

    knownDelegate: ControlCenterListDelegate {
        id: savedWifiDelegate

        Layout.fillWidth: true
        width: parent.width
        titleText: modelData.ssid
        subtitleText: modelData.active ? "Connected" : "Saved"
        detailText: root.getSecurity(modelData)
        details: root.wifiDetailsFor(modelData)
        iconName: root.getWifiIcon(modelData.signal)
        isActive: modelData.active
        menuExpanded: root.isVisible && root.expandedSsid === modelData.ssid
        onMenuToggleRequested: root.expandedSsid = root.expandedSsid === modelData.ssid ? "" : modelData.ssid
        onMenuCloseRequested: root.expandedSsid = ""
        canForget: true
        canDisconnect: modelData.active
        onConnectRequested: root.connect(modelData.ssid)
        onActionClicked: {
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "wifi"]);
        }
        onDisconnectClicked: {
            Ryoku.Network.disconnectWifi();
        }
        onForgetClicked: {
            Ryoku.Network.forgetWifi(modelData.ssid);
        }
    }

    availableDelegate: ControlCenterListDelegate {
        Layout.fillWidth: true
        width: parent.width
        titleText: modelData.ssid
        subtitleText: root.getSecurity(modelData)
        details: root.wifiDetailsFor(modelData)
        iconName: root.getWifiIcon(modelData.signal)
        isActive: false
        menuExpanded: root.isVisible && root.expandedSsid === modelData.ssid
        onMenuToggleRequested: root.expandedSsid = root.expandedSsid === modelData.ssid ? "" : modelData.ssid
        onMenuCloseRequested: root.expandedSsid = ""
        onConnectRequested: root.connect(modelData.ssid)
    }

}
