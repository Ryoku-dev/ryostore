pragma Singleton
import QtQuick
import shell.services as Ryoku
import Ryoku.Ui.Singletons

// Upstream's Wi-Fi contract over the daemon's network topic: no script, no
// poll. Opening a list asks the daemon for one scan.
QtObject {
    id: root

    readonly property bool initialized: true
    readonly property bool loading: false
    readonly property bool available: Ryoku.Network.wifiPresent
    readonly property bool enabled: Ryoku.Network.wifiRadio
    readonly property var networks: enabled ? Ryoku.Network.accessPoints.filter(a => a && a.ssid)
        .map(a => ({ ssid: a.ssid, signal: a.strength || 0, security: a.security, secured: a.security !== "None",
                     saved: a.saved === true, inUse: a.active === true })) : []
    readonly property var active: networks.find(n => n.inUse)
        || (enabled && Ryoku.Network.wifiConnectivity === "Connected" && Ryoku.Network.activeSsid
            ? { ssid: Ryoku.Network.activeSsid, signal: 0, secured: true, saved: true, inUse: true } : null)
    // The daemon only reports saved networks it can see.
    readonly property var savedProfiles: []
    readonly property string device: ""
    readonly property bool busy: _pending !== 0
    readonly property bool scanning: scanWindow.running
    property string error: ""
    property int _pending: 0
    property int _subscribers: 0

    function acquire() {
        if (++_subscribers === 1) scan()
    }
    function release() {
        _subscribers = Math.max(0, _subscribers - 1)
    }
    function refresh(silent) { Ryoku.Network.refresh() }
    function setEnabled(value) {
        error = ""
        Ryoku.Network.setWifiEnabled(value)
    }
    function scan() {
        if (!enabled || scanWindow.running) return
        error = ""
        scanWindow.restart()
        Ryoku.Network.refresh()
    }
    function connect(ssid, password) {
        if (busy || !ssid) return
        error = ""
        const ap = Ryoku.Network.accessPoints.find(a => a && a.ssid === ssid)
        // An organisation's network also needs a username, which Settings takes.
        if (Ryoku.Network.joinInSettings(ap)) return
        _pending = Ryoku.Network.connectWifi(ssid, password, "", false)
    }
    function connectHidden(ssid, password) {
        if (busy || !ssid) return
        error = ""
        _pending = Ryoku.Network.connectWifi(ssid, password, "", true)
    }
    function setAutoconnect(profileName, value) {
        if (profileName) Bus.call("network.wifiSetAutoconnect", { ssid: profileName, autoconnect: value === true })
    }
    function disconnect(target) { Ryoku.Network.disconnectWifi() }
    function forget(ssid) {
        if (ssid) Ryoku.Network.forgetWifi(ssid)
    }

    // ponytail: the daemon sends no scan-finished event, so the spinner turns for a fixed time.
    property Timer scanWindow: Timer { interval: 4000 }
    property Connections replies: Connections {
        target: Ryoku.Network
        function onReplied(id, ok, error) {
            if (id !== root._pending) return
            root._pending = 0
            root.error = ok ? "" : (error || "Could not connect")
        }
    }
}
