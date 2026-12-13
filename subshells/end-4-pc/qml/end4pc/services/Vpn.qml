pragma Singleton
pragma ComponentBehavior: Bound

// Ryoku adapter: saved VPN and WireGuard profiles come from Ryoku.Network
// (the `network` topic); connect, disconnect and import are daemon calls.

import QtQuick
import Quickshell
import ".."
import "../modules/common"
import shell.services as Ryoku

Singleton {
    id: root

    // { name, uuid, type } like upstream; type is "wireguard" or "vpn"
    readonly property list<var> profiles: (Ryoku.Network.vpnTunnels || []).map(t => ({
        name: t.name || "",
        uuid: t.uuid,
        type: t.service === "wireguard" ? "wireguard" : "vpn"
    }))
    readonly property list<string> activeUuids: (Ryoku.Network.vpnTunnels || [])
        .filter(t => t.active === true)
        .map(t => t.uuid)
    property string selectedUuid: ""
    readonly property bool busy: root._pendingUuid !== ""
        || (Ryoku.Network.vpnTunnels || []).some(t => t.connecting === true)
    property string pendingUuid: ""
    property string _pendingUuid: ""

    signal dialogRequested()

    readonly property var activeProfile: profiles.find(p => activeUuids.includes(p.uuid)) ?? null
    readonly property var selectedProfile: activeProfile
        ?? profiles.find(p => p.uuid === selectedUuid)
        ?? profiles[0]
        ?? null
    readonly property bool available: profiles.length > 0
    readonly property bool connected: activeProfile !== null

    // The topic streams on its own; refresh just holds the poll claim while the
    // sidebar is open, the same window upstream polled in.
    function refresh() {
        Ryoku.Network.setVpnPolling(root, true);
    }

    Connections {
        target: GlobalStates
        function onSidebarRightOpenChanged() {
            Ryoku.Network.setVpnPolling(root, GlobalStates.sidebarRightOpen);
        }
    }

    Component.onDestruction: Ryoku.Network.setVpnPolling(root, false)

    function tunnel(uuid) {
        return (Ryoku.Network.vpnTunnels || []).find(t => t.uuid === uuid) ?? null;
    }

    function setActive(uuid, on) {
        const t = root.tunnel(uuid);
        if (!t)
            return;
        root._pendingUuid = uuid;
        settle.restart();
        if (t.service === "wireguard") {
            if (on) Ryoku.Network.wgActivate(uuid);
            else Ryoku.Network.wgDeactivate(uuid);
        } else {
            Ryoku.Network.setVpnTunnel(t, on);
        }
    }

    function toggle() {
        const profile = root.selectedProfile;
        if (!profile) {
            root.dialogRequested();
            return;
        }
        if (busy) return;
        if (root.connected) root.setActive(root.activeProfile.uuid, false);
        else root.setActive(profile.uuid, true);
    }

    function connectTo(uuid) {
        if (busy) return;
        if (root.connected && root.activeProfile.uuid === uuid) {
            root.setActive(uuid, false);
            return;
        }
        root.selectedUuid = uuid;
        if (root.connected) {
            root.pendingUuid = uuid;
            root.setActive(root.activeProfile.uuid, false);
        } else {
            root.setActive(uuid, true);
        }
    }

    // Only WireGuard profiles have a daemon delete; other VPN profiles are
    // managed in the Hub's Connections page.
    function remove(uuid) {
        const t = root.tunnel(uuid);
        if (!t)
            return;
        if (t.service === "wireguard")
            Ryoku.Network.call("network.wgDelete", { uuid: uuid });
        else
            Quickshell.execDetached(["ryoku-shell", "hub", "open", "vpn"]);
    }

    function importFile(path) {
        const file = path.trim();
        if (file === "") return;
        if (file.toLowerCase().endsWith(".conf"))
            Ryoku.Network.wgImport(file);
        else
            root.notifyFailure(Translation.tr("Only WireGuard .conf files can be imported here"));
    }

    // The daemon imports WireGuard configs; picking one is the Hub's job.
    function pickAndImport() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "vpn"]);
    }

    function notifyFailure(message) {
        Quickshell.execDetached(["notify-send", "VPN", message, "-a", "Shell"]);
    }

    // busy clears on the next frame that shows the change, or after this.
    Timer {
        id: settle
        interval: 15000
        onTriggered: root._pendingUuid = ""
    }

    onActiveUuidsChanged: {
        if (root._pendingUuid === "")
            return;
        root._pendingUuid = "";
        settle.stop();
        if (root.pendingUuid !== "" && !root.connected) {
            const uuid = root.pendingUuid;
            root.pendingUuid = "";
            root.setActive(uuid, true);
        }
    }
}
