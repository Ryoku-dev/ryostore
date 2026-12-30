// Ryoku adapter for minflair's WifiControl: replaces the wifi.py status/scan/
// connect processes with Ryoku.Network (the daemon's `network` topic and its
// network.* calls). Public members kept: expanded, isScanning, wifiList,
// connectedSsid, currentSsid, isVisible, toggle(), scan(), connect().
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../../../Core"
import "../../../../../Core/Components"

QuickSettingsTile {
    id: root

    property bool expanded: false
    property bool isScanning: scanSettle.running
    // Ryoku: Wi-Fi state comes from the daemon's `network` topic (Ryoku.Network),
    // one row per SSID, the connected or strongest access point kept.
    property var wifiList: {
        if (!root.isActive)
            return [];

        const best = ({});
        const aps = Ryoku.Network.accessPoints;
        for (let i = 0; i < aps.length; i++) {
            const ap = aps[i];
            const prev = ap && ap.ssid ? best[ap.ssid] : null;
            if (ap && ap.ssid && (!prev || (!prev.active && (ap.active || (ap.strength || 0) > prev.signal))))
                best[ap.ssid] = { "ssid": ap.ssid, "signal": ap.strength || 0, "active": ap.active === true, "saved": ap.saved === true };
        }
        return Object.values(best).sort((a, b) => b.signal - a.signal);
    }
    property string connectedSsid: Ryoku.Network.activeSsid || "Disconnected"
    property string currentSsid: {
        if (!isActive)
            return "Off";

        return connectedSsid;
    }
    property bool isVisible: true
    readonly property bool scanVisible: isVisible && visible && expanded && isActive
    property string connectionStatus: ""
    property int connectCall: -1

    function toggle() {
        Ryoku.Network.setWifiEnabled(!root.isActive);
    }

    function scan(forceRescan) {
        if (!root.isActive)
            return ;

        let rescan = (forceRescan === undefined) ? true : forceRescan;
        if (rescan) {
            Ryoku.Network.refresh();
            scanSettle.restart();
        }
    }

    function connect(ssid) {
        root.connectionStatus = "Connecting to " + ssid + "…";
        root.connectCall = Ryoku.Network.connectWifi(ssid);
        statusClear.restart();
    }

    Connections {
        function onReplied(id, ok, error) {
            if (id !== root.connectCall)
                return ;

            root.connectionStatus = ok ? "Connected" : (error || "Connection failed");
            statusClear.restart();
        }

        target: Ryoku.Network
    }

    Timer {
        id: statusClear

        interval: 6000
        onTriggered: root.connectionStatus = ""
    }

    visible: Ryoku.Network.wifiPresent
    isActive: Ryoku.Network.wifiRadio
    hasMenu: true
    icon: root.isActive ? "wifi" : "wifi-off"
    label: "Wi-Fi"
    subtitle: root.currentSsid
    onClicked: root.toggle()
    onExpandedChanged: {
        if (expanded)
            scan(true);

    }
    onIsActiveChanged: {
        if (isActive) {
            scan(false);
            if (expanded)
                scan(true);

        }
    }
    onIsVisibleChanged: {
        if (isVisible && isActive && root.wifiList.length === 0)
            scan(false);

    }
    Component.onCompleted: {
        if (isActive && root.wifiList.length === 0)
            scan(false);

    }

    Timer {
        id: scanSettle

        interval: 4000
    }

}
