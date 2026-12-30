pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../../../kit"

// A socket opened up: the networks in range, or the Bluetooth devices.
FocusScope {
    id: root
    property string kind: "wifi"
    property bool open: false
    signal back()
    readonly property bool wifi: kind === "wifi"
    readonly property bool powered: wifi ? Ryoku.Toggles.wifiOn : Ryoku.Toggles.btOn
    property string asking: ""       // ssid waiting for its password
    property string joining: ""
    property string trouble: ""
    property int call: -1
    property string searching: ""

    function scan() {
        if (!root.open || !root.powered) return;
        if (root.wifi) Ryoku.Network.refresh();
        else Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, true);
        root.searching = root.kind;
        looking.restart();
    }
    function hush() { Ryoku.BluetoothDiscovery.setDiscovering(root, Ryoku.BluetoothPower.adapter, false); looking.stop(); root.searching = "" }
    onOpenChanged: {
        asking = ""; trouble = "";
        if (open) { forceActiveFocus(); scan() } else hush();
    }
    onPoweredChanged: scan()
    Component.onDestruction: hush()
    Timer { id: looking; interval: 12000; onTriggered: root.hush() }

    readonly property var networks: {
        const best = {};
        for (const ap of Ryoku.Network.accessPoints) {
            if (ap?.ssid && (!best[ap.ssid] || ap.strength > best[ap.ssid].strength)) best[ap.ssid] = ap;
        }
        const here = Ryoku.Network.activeSsid;
        return Object.values(best).sort((a, b) => (b.ssid === here) - (a.ssid === here) || !!b.saved - !!a.saved || b.strength - a.strength);
    }
    readonly property var devices: Ryoku.BluetoothPower.devices.filter(d => d && (d.connected || Ryoku.BtLink.isSaved(d) || (d.name && d.name !== d.address)))
        .sort((a, b) => !!b.connected - !!a.connected || Ryoku.BtLink.isSaved(b) - Ryoku.BtLink.isSaved(a))

    function open_(ap) { return !ap.security || ap.security === "None" }
    function join(ap, password) {
        root.trouble = "";
        root.joining = ap.ssid;
        root.call = Ryoku.Network.connectWifi(ap.ssid, password, ap.bssid || "", false);
    }
    function pickNetwork(ap) {
        if (ap.ssid === Ryoku.Network.activeSsid) { Ryoku.Network.disconnectWifi(); return }
        if (Ryoku.Network.joinInSettings(ap)) { root.back(); return }
        if (ap.saved || root.open_(ap)) join(ap, "");
        else root.asking = root.asking === ap.ssid ? "" : ap.ssid;
    }
    Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            if (id !== root.call) return;
            const ssid = root.joining;
            root.call = -1; root.joining = "";
            if (ok) { root.asking = ""; root.trouble = "" }
            else { root.trouble = error || I18n.tr("Could not join %1").arg(ssid); root.asking = ssid }
        }
    }
    function glyph(d) {
        const g = Ryoku.BtLink.glyphFor(d);
        return ({ gamepad: "sports_esports", phone: "smartphone", monitor: "computer" })[g] || g;
    }

    Row {
        id: top
        width: parent.width; height: Look.px(46); spacing: Look.px(12)
        Closer { id: close; anchors.verticalCenter: parent.verticalCenter; activeFocusOnTab: true; onClicked: root.back(); FocusRing { on: close.activeFocus } }
        Say { anchors.verticalCenter: parent.verticalCenter; voice: "act"; size: 22; text: root.wifi ? I18n.tr("Wi-Fi") : I18n.tr("Bluetooth"); width: parent.width - x - power.width - again.width - parent.spacing * 2 }
        Dial { id: again; anchors.verticalCenter: parent.verticalCenter; icon: "refresh"; tip: I18n.tr("Scan"); visible: root.powered; on: root.searching !== ""; press.activeFocusOnTab: true; onClicked: root.scan() }
        Flip { id: power; Keys.onReturnPressed: toggled(!on); Keys.onSpacePressed: toggled(!on); anchors.verticalCenter: parent.verticalCenter; on: root.powered; label: root.wifi ? I18n.tr("Wi-Fi") : I18n.tr("Bluetooth"); onToggled: root.wifi ? Ryoku.Toggles.toggleWifi() : Ryoku.Toggles.toggleBt() }
    }
    Rectangle {
        id: oops
        anchors { top: top.bottom; topMargin: Look.px(8) }
        width: parent.width; height: root.trouble ? why.implicitHeight + Look.px(16) : 0; visible: height > 0
        radius: Look.px(14); color: Look.void_; border.width: Look.px(3); border.color: Look.danger
        Say { id: why; x: Look.px(14); y: Look.px(8); width: parent.width - x * 2; wrapMode: Text.Wrap; maximumLineCount: 3; size: 13; text: root.trouble }
    }
    ListView {
        id: list
        anchors { top: oops.bottom; topMargin: Look.px(8); bottom: parent.bottom }
        width: parent.width; clip: true; spacing: Look.px(6)
        boundsBehavior: Flickable.StopAtBounds
        model: !root.powered ? [] : root.wifi ? root.networks : root.devices
        add: Transition { NumberAnimation { property: "x"; from: Look.px(40); to: 0; duration: Look.ms(200); easing.type: Easing.OutCubic } }
        delegate: Column {
            id: entry
            required property var modelData
            width: list.width; spacing: Look.px(6)
            readonly property bool here: root.wifi ? modelData.ssid === Ryoku.Network.activeSsid : !!modelData.connected
            readonly property bool form: root.wifi && root.asking === modelData.ssid
            Line {
                width: parent.width
                current: entry.here
                busy: root.wifi ? root.joining === entry.modelData.ssid : Ryoku.BtLink.progress(entry.modelData) !== ""
                icon: !root.wifi ? root.glyph(entry.modelData) : entry.modelData.strength > 66 ? "signal_wifi_4_bar" : entry.modelData.strength > 33 ? "network_wifi_2_bar" : "network_wifi_1_bar"
                text: root.wifi ? entry.modelData.ssid : Ryoku.BtLink.label(entry.modelData)
                note: {
                    const m = entry.modelData;
                    if (root.wifi) return entry.here ? I18n.tr("Joined") : m.saved ? I18n.tr("Saved") : m.strength + "%";
                    const busy = Ryoku.BtLink.progress(m), b = Ryoku.BtLink.batteryLevel(m);
                    return busy || (m.connected ? (b >= 0 ? b + "%" : I18n.tr("Linked")) : Ryoku.BtLink.isSaved(m) ? I18n.tr("Paired") : I18n.tr("New"));
                }
                onClicked: {
                    const m = entry.modelData;
                    if (root.wifi) root.pickNetwork(m);
                    else if (m.connected) Ryoku.BtLink.act(m, "disconnect");
                    else { root.hush(); Quickshell.execDetached(Ryoku.BtLink.linkCommand(m.address, Ryoku.BluetoothPower.adapter)) }
                }
                Icon { visible: root.wifi && !root.open_(entry.modelData); name: "lock"; size: 15; color: entry.here ? Look.onVolt : Look.steel; anchors.verticalCenter: parent.verticalCenter; rightPadding: Look.px(8) }
                Dial {
                    visible: root.wifi ? !!entry.modelData.saved : Ryoku.BtLink.isSaved(entry.modelData)
                    size: 30; icon: "delete"; tip: I18n.tr("Forget"); press.activeFocusOnTab: true
                    onClicked: root.wifi ? Ryoku.Network.forgetWifi(entry.modelData.ssid) : Ryoku.BtLink.act(entry.modelData, "forget")
                }
            }
            Row {
                visible: entry.form; width: parent.width; spacing: Look.px(8)
                onVisibleChanged: if (visible) field.forceActiveFocus()
                Capsule {
                    id: well
                    width: parent.width - go.width - parent.spacing; height: Look.px(46)
                    rimColor: field.activeFocus ? Look.volt : Look.rim
                    TextInput {
                        id: field
                        anchors { fill: parent; leftMargin: Look.px(16); rightMargin: Look.px(16) }
                        verticalAlignment: Text.AlignVCenter; clip: true
                        echoMode: TextInput.Password; passwordCharacter: "●"
                        color: Look.paper; font.family: "Poppins"; font.pixelSize: Look.px(14)
                        activeFocusOnTab: true
                        Accessible.name: I18n.tr("Password")
                        onAccepted: if (length >= 8) root.join(entry.modelData, text)
                        Keys.onEscapePressed: { root.asking = ""; root.trouble = ""; root.forceActiveFocus() }
                        Say { visible: field.length === 0; anchors.verticalCenter: parent.verticalCenter; size: 14; color: Look.mute; text: I18n.tr("Password") }
                    }
                }
                Act { id: go; height: Look.px(46); icon: "check"; disk: Look.ok; text: I18n.tr("Join"); enabled_: field.length >= 8; Keys.onReturnPressed: press.fire(); onClicked: root.join(entry.modelData, field.text) }
            }
        }
        Empty {
            anchors.fill: parent; anchors.topMargin: Look.px(20); anchors.bottomMargin: parent.height * 0.4
            visible: list.count === 0
            text: !root.powered ? I18n.tr("Switched off") : root.searching ? I18n.tr("Searching") : I18n.tr("Nobody here")
        }
    }
}
