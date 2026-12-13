pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: the daemon owns NetworkManager, so this reads Ryoku.Network
// (the `network` topic) and sends intents back through it.

import Quickshell
import QtQuick
import "network"
import shell.services as Ryoku

Singleton {
    id: root

    readonly property bool wifi: Ryoku.Network.kind === "wifi"
    readonly property bool ethernet: Ryoku.Network.kind === "ethernet"

    readonly property bool wifiEnabled: Ryoku.Network.wifiRadio
    property bool wifiScanning: false
    property bool wifiConnecting: root._connectCallId !== 0
    property WifiAccessPoint wifiConnectTarget
    property list<WifiAccessPoint> wifiNetworks: []
    readonly property WifiAccessPoint active: wifiNetworks.find(n => n.active) ?? null
    readonly property list<var> friendlyWifiNetworks: [...wifiNetworks].sort((a, b) => {
        if (a.active && !b.active)
            return -1;
        if (!a.active && b.active)
            return 1;
        return b.strength - a.strength;
    })

    // upstream vocabulary: connected | limited | connecting | disconnected | disabled
    readonly property string wifiStatus: {
        if (!Ryoku.Network.wifiPresent || !Ryoku.Network.wifiRadio)
            return "disabled";
        const c = Ryoku.Network.wifiConnectivity;
        if (c === "Connected")
            return (Ryoku.Network.connectivity === "limited" || Ryoku.Network.connectivity === "portal") && !root.ethernet ? "limited" : "connected";
        if (c === "Connecting")
            return "connecting";
        return "disconnected";
    }
    readonly property string networkName: root.ethernet ? "Ethernet" : Ryoku.Network.activeSsid
    readonly property int networkStrength: Ryoku.Network.wifi.strength || 0
    // Ryoku.Network does not publish addressing; consumers hide empty rows.
    readonly property string networkInterface: ""
    readonly property string ipAddress: ""
    readonly property string publicIpAddress: ""
    readonly property string gateway: ""
    readonly property string macAddress: ""
    property string materialSymbol: root.ethernet
        ? "lan"
        : (root.wifiEnabled && root.wifiStatus === "connected")
            ? (
                (root.active?.strength ?? root.networkStrength) > 83 ? "signal_wifi_4_bar" :
                (root.active?.strength ?? root.networkStrength) > 67 ? "network_wifi" :
                (root.active?.strength ?? root.networkStrength) > 50 ? "network_wifi_3_bar" :
                (root.active?.strength ?? root.networkStrength) > 33 ? "network_wifi_2_bar" :
                (root.active?.strength ?? root.networkStrength) > 17 ? "network_wifi_1_bar" :
                "signal_wifi_0_bar"
            )
            : (root.wifiStatus === "connecting")
                ? "signal_wifi_statusbar_not_connected"
                : (root.wifiStatus === "disconnected")
                    ? "wifi_find"
                    : (root.wifiStatus === "disabled")
                        ? "signal_wifi_off"
                        : "signal_wifi_bad"

    // Control
    function enableWifi(enabled = true): void {
        Ryoku.Network.setWifiEnabled(enabled);
    }

    function toggleWifi(): void {
        enableWifi(!wifiEnabled);
    }

    function rescanWifi(): void {
        root.wifiScanning = true;
        scanSettle.restart();
        Ryoku.Network.refresh();
    }

    function connectToWifiNetwork(accessPoint: WifiAccessPoint): void {
        accessPoint.askingPassword = false;
        root.wifiConnectTarget = accessPoint;
        root._connectCallId = Ryoku.Network.connectWifi(accessPoint.ssid, "", accessPoint.bssid, false);
    }

    function disconnectWifiNetwork(): void {
        if (active)
            Ryoku.Network.disconnectWifi();
    }

    function openPublicWifiPortal() {
        Quickshell.execDetached(["xdg-open", "https://nmcheck.gnome.org/"]);
    }

    // The daemon takes the secret with the connect call, so a new password is
    // simply a new connect attempt.
    function changePassword(network: WifiAccessPoint, password: string, username = ""): void {
        network.askingPassword = false;
        root.wifiConnectTarget = network;
        root._connectCallId = Ryoku.Network.connectWifi(network.ssid, password, network.bssid, false);
    }

    property int _connectCallId: 0

    Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            if (id !== root._connectCallId)
                return;
            root._connectCallId = 0;
            const target = root.wifiConnectTarget;
            // A failed connect to a secured network means the secret is missing or wrong.
            if (target)
                target.askingPassword = !ok && target.isSecure;
            root.wifiConnectTarget = null;
        }
        function onAccessPointsChanged() {
            root.syncAccessPoints();
        }
    }

    // A scan answers with a new frame; the timer only clears the spinner if none comes.
    Timer {
        id: scanSettle
        interval: 8000
        onTriggered: root.wifiScanning = false
    }

    function syncAccessPoints() {
        root.wifiScanning = false;
        const seen = new Map();
        for (const ap of (Ryoku.Network.accessPoints || [])) {
            if (!ap || !ap.ssid)
                continue;
            const network = {
                active: ap.active === true,
                strength: ap.strength || 0,
                frequency: ap.frequency || 0,
                ssid: ap.ssid,
                bssid: ap.bssid || "",
                // the daemon says "None" for an open network; upstream expects ""
                security: ap.security && ap.security !== "None" ? ap.security : ""
            };
            // One row per SSID: the connected one, else the strongest.
            const existing = seen.get(network.ssid);
            if (!existing || (network.active && !existing.active)
                    || (!network.active && !existing.active && network.strength > existing.strength))
                seen.set(network.ssid, network);
        }
        const fresh = Array.from(seen.values());
        const current = root.wifiNetworks.slice();
        const kept = [];
        for (const obj of current) {
            const match = fresh.find(n => n.ssid === obj.ssid);
            if (match) {
                obj.lastIpcObject = match;
                kept.push(obj);
            } else if (obj !== root.wifiConnectTarget) {
                obj.destroy();
            } else {
                kept.push(obj);
            }
        }
        for (const network of fresh) {
            if (!kept.find(o => o.ssid === network.ssid))
                kept.push(apComp.createObject(root, { lastIpcObject: network }));
        }
        root.wifiNetworks = kept;
    }

    Component.onCompleted: root.syncAccessPoints()

    Component {
        id: apComp

        WifiAccessPoint {}
    }
}
