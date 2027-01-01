pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.ansi.style

Pane {
    id: root
    readonly property var nets: [...Network.wifiNetworks].filter(ap => ap.ssid.length > 0)
        .sort((a, b) => (b.active - a.active) || (b.strength - a.strength))
    property string asking: ""
    readonly property var asked: root.nets.find(ap => ap.askingPassword || ap.ssid === root.asking) ?? null
    // An enterprise network takes the pane for its login; the others ask for one password under the list.
    readonly property bool signing: root.asked?.enterprise ?? false
    rawStatus: root.signing || !(Network.wifiDevice && Network.wifiScanning) && !Network.ethernet && Network.wifiEnabled
    status: root.signing ? root.asked.ssid : Network.wifiDevice && Network.wifiScanning ? Translation.tr("Searching") : Network.ethernet ? Translation.tr("Cable") : !Network.wifiEnabled ? Translation.tr("Off") : Network.networkName
    hints: root.signing ? "⏎ " + Translation.tr("Connect") + "  esc " + Translation.tr("Cancel") : !Network.wifiDevice ? "v vpn" : "⏎ " + Translation.tr("Connect") + "  r " + Translation.tr("Search") + "  w wi-fi  v vpn"
    readonly property bool wanted: root.live && root.visible && Network.wifiEnabled
    // What goes through, under the list: coming in above the line, going out below it.
    readonly property bool watched: root.live && root.visible
    readonly property int trafficRows: root.asked ? 0 : list.count === 0 ? root.rows - 2 : root.rows >= 12 ? 6 : root.rows >= 8 ? 2 : 0
    wants: root.signing ? 2 + (login.item?.lines ?? 5) : 2 + (list.count === 0 ? 8 : Math.min(12, list.count) + 6)
    onWatchedChanged: root.watched ? NetworkTraffic.want(root) : NetworkTraffic.release(root)
    Component.onDestruction: NetworkTraffic.release(root)
    function rate(bytes: real): string {
        return bytes >= 1048576 ? (bytes / 1048576).toFixed(1) + " MB/s" : bytes >= 1024 ? Math.round(bytes / 1024) + " KB/s" : Math.round(bytes) + " B/s"
    }
    onWantedChanged: if (root.wanted) Network.rescanWifi()
    Component.onCompleted: {
        if (root.wanted) Network.rescanWifi()
        if (root.watched) NetworkTraffic.want(root)
    }

    function use(ap: var): void {
        if (!ap) return
        ap.active ? Network.disconnectWifiNetwork() : Network.connectToWifiNetwork(ap)
    }
    function key(event: var): bool {
        if (root.signing) { login.item?.take(); return true }
        if (event.key === Qt.Key_V) { Vpn.openList(); return true }
        if (event.key === Qt.Key_W) { Network.toggleWifi(); return true }
        if (event.key === Qt.Key_R) { Network.rescanWifi(); return true }
        return Network.wifiEnabled ? list.key(event) : false
    }
    onAskedChanged: if (root.asked && root.active && !root.signing) ask.input.forceActiveFocus()

    Item {
        id: head
        width: parent.width
        height: Tui.ch * 2
        TSwitch { id: power; on: Network.wifiEnabled; visible: Network.wifiDevice; activeFocusOnTab: false; name: Translation.tr("Wi-Fi"); onToggled: Network.toggleWifi() }
        TText { x: Tui.cw * 4; visible: Network.wifiDevice; say: "wi-fi" }
        TText {
            x: Network.wifiDevice ? parent.width - width : 0
            width: Math.min(implicitWidth, root.width - (Network.wifiDevice ? Tui.cw * 12 : 0))
            label: true
            say: Network.ethernet ? Translation.tr("Connected by cable") : Network.online ? "" : Translation.tr("No internet")
            color: Network.ethernet ? Tui.green : Tui.yellow
        }
    }
    Loader {
        id: login
        active: root.signing
        y: head.height
        width: parent.width
        height: parent.height - y
        onLoaded: if (root.active) item.take()
        sourceComponent: SignInForm {
            network: root.asked
            onOver: root.letGo()
        }
    }
    TList {
        id: list
        visible: !root.signing
        y: head.height
        width: parent.width
        height: parent.height - y - (ask.visible ? Tui.ch * 2 : root.trafficRows * Tui.ch)
        active: root.active
        model: Network.wifiEnabled ? root.nets.length : 0
        onUsed: index => root.use(root.nets[index])
        delegate: TRow {
            id: row
            readonly property var ap: root.nets[index] ?? null
            words: ap?.ssid ?? ""
            strong: ap?.active ?? false
            tone: ap?.active ? Tui.accent : Tui.fg
            lead: Network.wifiConnectTarget === ap && Network.wifiConnecting ? "~" : ap?.active ? "*" : " "
            leadTone: Tui.accent
            end: [(ap?.enterprise ? "802.1x" : ap?.isSecure ? "wpa" : Tui.say(Translation.tr("Open"))).padStart(root.nets.some(ap => ap.enterprise) ? 6 : 0), ap?.bandLabel ?? ""].filter(s => s).join(" ")
            TGauge { width: Tui.cw * 6; value: (row.ap?.strength ?? 0) / 100; tone: row.ap?.active ? Tui.accent : Tui.soft; anchors.verticalCenter: parent.verticalCenter }
        }
    }
    TText {
        y: Tui.ch
        visible: list.count === 0 && say.length > 0
        width: parent.width
        label: true
        color: Tui.dim
        say: !Network.wifiDevice ? (Network.ethernet ? "" : Translation.tr("No network devices")) : !Network.wifiEnabled ? "" : Translation.tr("No networks found")
    }
    Item {
        id: traffic
        anchors.bottom: parent.bottom
        width: parent.width
        height: root.trafficRows * Tui.ch
        visible: root.trafficRows > 0
        readonly property bool drawn: root.trafficRows >= 4
        readonly property int half: Math.floor((root.trafficRows - 1) / 2)
        // Both halves share one height, so one can be read against the other.
        readonly property real most: Math.max(16384, ...NetworkTraffic.downHistory, ...NetworkTraffic.upHistory)
        TGraph { visible: traffic.drawn; y: Tui.ch; width: parent.width; height: traffic.half * Tui.ch; values: NetworkTraffic.downHistory; most: traffic.most; tone: Tui.green; heat: false }
        TGraph { visible: traffic.drawn; y: (1 + traffic.half) * Tui.ch; width: parent.width; height: traffic.half * Tui.ch; values: NetworkTraffic.upHistory; most: traffic.most; tone: Tui.magenta; heat: false; upside: true }
        Row {
            y: traffic.drawn ? 0 : Tui.ch
            spacing: Tui.cw
            TText { say: "↓"; color: Tui.green; font.bold: true }
            TText { width: Tui.cw * 10; say: root.rate(NetworkTraffic.down) }
            TText { say: "↑"; color: Tui.magenta; font.bold: true }
            TText { width: Tui.cw * 10; say: root.rate(NetworkTraffic.up) }
        }
    }
    TField {
        id: ask
        visible: root.asked !== null && !root.signing
        anchors.bottom: parent.bottom
        x: Tui.cw
        width: parent.width - Tui.cw * 2
        secret: true
        prompt: Tui.say(Translation.tr("Password")) + ": "
        placeholder: root.asked?.ssid ?? ""
        onEntered: { if (text.length > 0) Network.changePassword(root.asked, text); clear(); root.letGo() }
        Keys.onEscapePressed: { if (root.asked) root.asked.askingPassword = false; clear(); root.letGo() }
    }
}
