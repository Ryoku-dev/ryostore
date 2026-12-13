import QtQuick
import QtQuick.Layouts
import Quickshell
// Ryoku: Wi-Fi goes through Ryoku's Network service (the daemon's `network`
// topic and network.* calls) instead of Quickshell.Networking, so this page
// never speaks to NetworkManager itself.
import shell.services as Ryoku
import "../components"

Flickable {
    id: page

    required property var shell
    required property var settings

    property var selectedNetwork: null
    // Ryoku: scan state, the connect in flight (by SSID) and its reply id.
    property bool scanning: false
    property string callKey: ""
    property int callId: -1

    // Ryoku: the daemon reports whether a wireless device is present; it does
    // not name the interface.
    readonly property bool wifiPresent: Ryoku.Network.wifiPresent

    // Ryoku: access points arrive per radio; upstream listed one row per
    // network, so they are folded per SSID (strongest radio, saved if any is),
    // shaped like upstream's network objects.
    property var networks: {
        var list = Ryoku.Network.accessPoints || []
        var best = ({})
        var order = []
        for (var index = 0; index < list.length; index++) {
            var ap = list[index]
            if (!ap || !ap.ssid) {
                continue
            }
            var had = best[ap.ssid]
            if (!had) {
                order.push(ap.ssid)
            }
            if (!had || ap.active || (!had.active && (ap.strength || 0) > (had.strength || 0))) {
                best[ap.ssid] = Object.assign({}, ap, {
                    saved: ap.saved === true || (had ? had.saved === true : false)
                })
            } else if (ap.saved) {
                had.saved = true
            }
        }
        var result = []
        for (var item = 0; item < order.length; item++) {
            var entry = best[order[item]]
            var security = String(entry.security || "")
            result.push({
                name: entry.ssid,
                bssid: entry.bssid || "",
                connected: entry.active === true
                    || (entry.ssid === Ryoku.Network.activeSsid
                        && Ryoku.Network.wifiConnectivity === "Connected"),
                signalStrength: Math.max(0, Math.min(1, Number(entry.strength || 0) / 100)),
                known: entry.saved === true,
                security: security,
                open: security === "" || security.toLowerCase() === "none",
                stateChanging: page.callKey === entry.ssid
            })
        }
        result.sort(function(left, right) {
            if (left.connected !== right.connected) {
                return left.connected ? -1 : 1
            }
            return right.signalStrength - left.signalStrength
        })
        return result
    }

    contentWidth: width
    contentHeight: content.implicitHeight + 28
    clip: true

    function securityLabel(network) {
        if (!network) {
            return "UNKNOWN"
        }
        // Ryoku reports None/Wep/Wpa/Wpa2/Wpa3/Enterprise.
        return network.open
            ? "OPEN"
            : String(network.security)
                .replace(/([a-z])([A-Z])/g, "$1 $2")
                .toUpperCase()
    }

    function scan() {
        if (!Ryoku.Network.wifiRadio) {
            return
        }
        page.scanning = true
        Ryoku.Network.refresh()
        scanTimer.restart()
    }

    function connectNetwork(network, passphrase) {
        page.callKey = network.name
        page.callId = Ryoku.Network.connectWifi(
            network.name,
            passphrase || "",
            network.bssid,
            false
        )
    }

    Connections {
        target: Ryoku.Network

        function onReplied(id, ok, error) {
            if (id !== page.callId) {
                return
            }
            var key = page.callKey
            page.callId = -1
            page.callKey = ""
            if (ok) {
                return
            }
            // Ryoku: a refused key is the usual failure; ask for it again.
            for (var index = 0; index < page.networks.length; index++) {
                if (page.networks[index].name === key && !page.networks[index].open) {
                    page.selectedNetwork = page.networks[index]
                }
            }
        }
    }

    // Ryoku: one scan when the page opens with nothing listed yet.
    Component.onCompleted: {
        if (page.networks.length === 0) {
            page.scan()
        }
    }

    ColumnLayout {
        id: content
        width: page.width
        spacing: 16

        PageHeader {
            shell: page.shell
            index: "01"
            title: "Wi-Fi"
            subtitle: "NetworkManager radio, scanning, profiles and secure connection control"
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Wireless adapter"
            subtitle: page.wifiPresent
                ? "LIVE DEVICE // WIRELESS"
                : "NO WIRELESS DEVICE DETECTED"
            accent: shell.uiPalette[4]

            SettingsToggle {
                shell: page.shell
                Layout.fillWidth: true
                label: "Wi-Fi radio"
                description: Ryoku.Network.wifiRadio
                    ? "Wireless networking is enabled"
                    : "Wireless networking is disabled"
                checked: Ryoku.Network.wifiRadio
                onToggled: value => Ryoku.Network.setWifiEnabled(value)
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: page.scanning
                        ? "SCANNING THE LOCAL SPECTRUM..."
                        : page.networks.length + " NETWORKS IN INDEX"
                    color: shell.muted
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }

                SettingsButton {
                    shell: page.shell
                    label: page.scanning
                        ? "Scanning"
                        : "Scan"
                    accent: shell.uiPalette[4]
                    enabled: page.wifiPresent && Ryoku.Network.wifiRadio
                    onClicked: page.scan()
                }
            }
        }

        SettingsCard {
            visible: page.selectedNetwork !== null
            shell: page.shell
            Layout.fillWidth: true
            title: page.selectedNetwork !== null
                ? "Authenticate // " + page.selectedNetwork.name
                : "Authenticate"
            subtitle: "Enter the wireless passphrase; it is sent directly to NetworkManager"
            accent: shell.uiPalette[6]

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                SettingsTextField {
                    id: passphrase
                    shell: page.shell
                    Layout.fillWidth: true
                    placeholder: "Network passphrase"
                    prefix: "KEY"
                    echoMode: TextInput.Password
                    onAccepted: connectButton.clicked()
                }

                SettingsButton {
                    id: connectButton
                    shell: page.shell
                    label: "Connect"
                    accent: shell.uiPalette[3]
                    filled: true
                    enabled: passphrase.text.length >= 8
                    onClicked: {
                        if (page.selectedNetwork !== null) {
                            page.connectNetwork(page.selectedNetwork, passphrase.text)
                            passphrase.text = ""
                            page.selectedNetwork = null
                        }
                    }
                }

                SettingsButton {
                    shell: page.shell
                    label: "Cancel"
                    onClicked: {
                        passphrase.text = ""
                        page.selectedNetwork = null
                    }
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Available networks"
            subtitle: "Known profiles connect immediately; secured new networks request a key"
            accent: shell.uiPalette[3]

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: page.networks

                    Rectangle {
                        id: networkRow
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 66
                        color: modelData.connected
                            ? shell.surfaceAlt
                            : networkMouse.containsMouse
                                ? shell.surfaceHover
                                : shell.backgroundAlt
                        border.width: modelData.connected ? 2 : 1
                        border.color: modelData.connected
                            ? shell.success
                            : shell.border
                        radius: shell.cardRadius

                        RowLayout {
                            anchors {
                                fill: parent
                                leftMargin: 14
                                rightMargin: 12
                            }
                            spacing: 12

                            Rectangle {
                                Layout.preferredWidth: 40
                                Layout.preferredHeight: 40
                                color: modelData.connected
                                    ? shell.success
                                    : shell.surface
                                border.width: modelData.connected ? 0 : shell.borderWidth
                                border.color: shell.border
                                radius: shell.cardRadius

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 2

                                    Repeater {
                                        model: 3
                                        Rectangle {
                                            required property int index
                                            width: 8 + index * 5
                                            height: 3
                                            color: networkRow.modelData.signalStrength * 3 > index
                                                ? (networkRow.modelData.connected
                                                    ? shell.ink
                                                    : shell.uiPalette[4])
                                                : shell.borderStrong
                                        }
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: networkRow.modelData.name || "HIDDEN NETWORK"
                                    color: shell.textStrong
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(11 * shell.fontScale)
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: Math.round(networkRow.modelData.signalStrength * 100)
                                        + "% // " + page.securityLabel(networkRow.modelData)
                                        + (networkRow.modelData.known ? " // SAVED" : "")
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.6
                                }
                            }

                            SettingsButton {
                                shell: page.shell
                                label: networkRow.modelData.connected
                                    ? "Disconnect"
                                    : networkRow.modelData.stateChanging
                                        ? "Working"
                                        : "Connect"
                                accent: networkRow.modelData.connected
                                    ? shell.error
                                    : shell.uiPalette[4]
                                enabled: !networkRow.modelData.stateChanging
                                onClicked: {
                                    if (networkRow.modelData.connected) {
                                        Ryoku.Network.disconnectWifi()
                                    } else if (
                                        networkRow.modelData.known
                                        || networkRow.modelData.open
                                    ) {
                                        page.connectNetwork(networkRow.modelData, "")
                                    } else {
                                        page.selectedNetwork = networkRow.modelData
                                    }
                                }
                            }

                            SettingsButton {
                                visible: networkRow.modelData.known
                                shell: page.shell
                                label: "Forget"
                                danger: true
                                onClicked: Ryoku.Network.forgetWifi(networkRow.modelData.name)
                            }
                        }

                        MouseArea {
                            id: networkMouse
                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton
                            hoverEnabled: true
                        }
                    }
                }

                Text {
                    visible: page.networks.length === 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 90
                    text: Ryoku.Network.wifiRadio
                        ? "NO NETWORKS DISCOVERED // PRESS SCAN"
                        : "WIRELESS RADIO IS OFFLINE"
                    color: shell.dim
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(9 * shell.fontScale)
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }
            }
        }
    }

    // Ryoku: the daemon scans once per request; the flag only covers the
    // upstream scanning window.
    Timer {
        id: scanTimer
        interval: 9000
        repeat: false
        onTriggered: page.scanning = false
    }
}
