pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// The networks in range, or the Bluetooth devices.
FocusScope {
    id: root
    property string kind: "wifi"
    property bool open: false
    signal back()
    readonly property bool wifi: kind === "wifi"
    readonly property bool powered: wifi ? Ryoku.Toggles.wifiOn : Ryoku.Toggles.btOn
    property string asking: ""                 // the network that waits for its password
    property string joining: ""
    property string trouble: ""
    property int call: -1
    property bool searching: false
    function scan() {
        if (!root.open || !root.powered) return;
        if (root.wifi) Ryoku.Network.refresh(); else Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, true);
        root.searching = true; looking.restart();
    }
    function hush() { Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false); looking.stop(); root.searching = false }
    onOpenChanged: { asking = ""; trouble = ""; if (open) { forceActiveFocus(); scan() } else hush() }
    onPoweredChanged: scan()
    Component.onDestruction: hush()
    Timer { id: looking; interval: 12000; onTriggered: root.hush() }
    readonly property var networks: {
        const best = {};
        for (const ap of Ryoku.Network.accessPoints) if (ap?.ssid && (!best[ap.ssid] || ap.strength > best[ap.ssid].strength)) best[ap.ssid] = ap;
        const here = Ryoku.Network.activeSsid;
        return Object.values(best).sort((a, b) => (b.ssid === here) - (a.ssid === here) || !!b.saved - !!a.saved || b.strength - a.strength);
    }
    readonly property var devices: Ryoku.BluetoothPower.devices.filter(d => d && (d.connected || Ryoku.BtLink.isSaved(d) || (d.name && d.name !== d.address)))
        .sort((a, b) => !!b.connected - !!a.connected || Ryoku.BtLink.isSaved(b) - Ryoku.BtLink.isSaved(a))
    function free(ap) { return !ap.security || ap.security === "None" }
    function join(ap, password) { root.trouble = ""; root.joining = ap.ssid; root.call = Ryoku.Network.connectWifi(ap.ssid, password, ap.bssid || "", false) }
    function pickNetwork(ap) {
        if (ap.ssid === Ryoku.Network.activeSsid) { Ryoku.Network.disconnectWifi(); return }
        if (Ryoku.Network.joinInSettings(ap)) { root.back(); return }
        if (ap.saved || root.free(ap)) join(ap, ""); else root.asking = root.asking === ap.ssid ? "" : ap.ssid;
    }
    Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            if (id !== root.call) return;
            const ssid = root.joining;
            root.call = -1; root.joining = "";
            if (ok) { root.asking = ""; root.trouble = "" } else { root.trouble = error || I18n.tr("Could not join %1").arg(ssid); root.asking = ssid }
        }
    }
    Item {
        id: top
        width: parent.width; height: Look.px(52)
        Item { id: bk; width: Look.px(40); height: parent.height; Accessible.role: Accessible.Button; Accessible.name: I18n.tr("Back"); Accessible.onPressAction: root.back(); Scrawl { kind: "arrow"; rotation: 180; anchors.centerIn: parent; width: Look.px(28); height: Look.px(16); hot: bp.containsMouse; thick: Look.px(2.4) } Press { id: bp; anchors.fill: parent; onActed: root.back() } }
        Worn { x: Look.px(48); height: Look.px(34); width: Math.min(height * aspect, parent.width - Look.px(170)); anchors.verticalCenter: parent.verticalCenter; text: root.wifi ? I18n.tr("Wi-Fi") : I18n.tr("Bluetooth") }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: Look.px(10)
            Globe { visible: root.searching; width: Look.px(30); height: width; rate: 1 }
            Key { visible: root.powered && !root.searching; icon: "refresh"; Accessible.name: I18n.tr("Search again"); onClicked: root.scan() }
            Flip { on: root.powered; label: root.wifi ? I18n.tr("Wi-Fi") : I18n.tr("Bluetooth"); anchors.verticalCenter: parent.verticalCenter; onToggled: root.wifi ? Ryoku.Toggles.toggleWifi() : Ryoku.Toggles.toggleBt() }
        }
    }
    Rectangle { id: oops; anchors.top: top.bottom; width: parent.width; visible: root.trouble !== ""; height: visible ? why.implicitHeight + Look.px(16) : 0; color: Look.red; Say { id: why; x: Look.px(10); y: Look.px(8); width: parent.width - 2 * x; wrapMode: Text.Wrap; maximumLineCount: 3; color: "#FFFFFF"; text: root.trouble } }
    ListView {
        id: list
        anchors { top: oops.bottom; topMargin: Look.px(8); bottom: parent.bottom }
        width: parent.width; clip: true; boundsBehavior: Flickable.StopAtBounds
        model: !root.powered ? [] : root.wifi ? root.networks : root.devices
        delegate: Column {
            id: entry
            required property var modelData
            width: list.width
            readonly property bool here: root.wifi ? modelData.ssid === Ryoku.Network.activeSsid : !!modelData.connected
            readonly property bool form: root.wifi && root.asking === modelData.ssid
            Line {
                width: parent.width; current: entry.here
                busy: root.wifi ? root.joining === entry.modelData.ssid : Ryoku.BtLink.progress(entry.modelData) !== ""
                text: root.wifi ? entry.modelData.ssid : Ryoku.BtLink.label(entry.modelData)
                note: {
                    const m = entry.modelData;
                    if (root.wifi) return entry.here ? I18n.tr("Joined") : m.saved ? I18n.tr("Saved") : root.free(m) ? I18n.tr("Open") : "";
                    const busy = Ryoku.BtLink.progress(m), b = Ryoku.BtLink.batteryLevel(m);
                    return busy || (m.connected ? (b >= 0 ? b + "%" : I18n.tr("Linked")) : Ryoku.BtLink.isSaved(m) ? I18n.tr("Paired") : I18n.tr("New"));
                }
                onClicked: { const m = entry.modelData; if (root.wifi) root.pickNetwork(m); else if (m.connected) Ryoku.BtLink.act(m, "disconnect"); else { root.hush(); Quickshell.execDetached(Ryoku.BtLink.linkCommand(m.address, Ryoku.BluetoothPower.adapter)) } }
                Row { id: bars; visible: root.wifi; spacing: Look.px(2); height: Look.px(18); anchors.verticalCenter: parent.verticalCenter; Repeater { model: 5; Rectangle { required property int index; width: Look.px(2); height: Look.px(5 + index * 3); anchors.bottom: parent.bottom; color: entry.here ? Look.ground : (entry.modelData.strength ?? 0) > index * 20 ? Look.paper : Look.line } } }
                Key { visible: root.wifi ? !!entry.modelData.saved : Ryoku.BtLink.isSaved(entry.modelData); danger: true; bare: true; icon: "delete"; Accessible.name: I18n.tr("Forget"); implicitHeight: Look.px(28); onClicked: root.wifi ? Ryoku.Network.forgetWifi(entry.modelData.ssid) : Ryoku.BtLink.act(entry.modelData, "forget") }
            }
            Item {
                visible: entry.form; width: parent.width; height: Look.px(58)
                onVisibleChanged: if (visible) pass.input.forceActiveFocus()
                Field { id: pass; x: Look.px(10); y: Look.px(8); width: parent.width - go.width - Look.px(34); icon: "key"; hint: I18n.tr("Password"); input.echoMode: TextInput.Password; input.passwordCharacter: "/"; input.onAccepted: if (text.length >= 8) root.join(entry.modelData, text); Keys.onEscapePressed: { root.asking = ""; root.trouble = ""; root.forceActiveFocus() } }
                Key { id: go; anchors { right: parent.right; verticalCenter: parent.verticalCenter } on: true; text: I18n.tr("Join"); enabled_: pass.text.length >= 8; onClicked: root.join(entry.modelData, pass.text) }
            }
        }
        Column {
            visible: list.count === 0; anchors.centerIn: parent; spacing: Look.px(14)
            Globe { anchors.horizontalCenter: parent.horizontalCenter; width: Look.px(120); height: width; rate: root.searching ? 1 : 0; opacity: root.powered ? 1 : 0.35 }
            Say { anchors.horizontalCenter: parent.horizontalCenter; voice: "serif"; text: !root.powered ? I18n.tr("Switched off") : root.searching ? I18n.tr("Looking around") : I18n.tr("Nothing in range") }
        }
    }
}
