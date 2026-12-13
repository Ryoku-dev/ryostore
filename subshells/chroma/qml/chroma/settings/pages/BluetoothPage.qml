import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
// Ryoku: the adapter, power, discovery and pairing go through Ryoku's
// Bluetooth services (BluetoothPower, BluetoothDiscovery, BtLink) instead of
// Quickshell.Bluetooth's default adapter, so power respects rfkill and scans
// are shared with every other Ryoku surface.
import shell.services as Ryoku
import "../components"

Flickable {
    id: page

    required property var shell
    required property var settings

    property var adapter: Ryoku.BluetoothPower.adapter
    property var devices: Ryoku.BluetoothPower.devices.filter(device => !!device)
    // Ryoku: whether this page holds a discovery claim, and the device a
    // pair-and-connect is running for.
    property var discoveryAdapter: null
    property string linkAddress: ""

    readonly property bool adapterEnabled: Ryoku.BluetoothPower.enabled
    readonly property bool discovering: page.adapter !== null && page.adapterEnabled
        && page.adapter.discovering

    contentWidth: width
    contentHeight: content.implicitHeight + 28
    clip: true

    function setDiscovery(on) {
        if (on && page.adapter !== null) {
            page.discoveryAdapter = page.adapter
            Ryoku.BluetoothDiscovery.setDiscovering(page, page.adapter, true)
            scanTimer.restart()
        } else {
            scanTimer.stop()
            if (page.discoveryAdapter !== null) {
                Ryoku.BluetoothDiscovery.setDiscovering(page, page.discoveryAdapter, false)
            }
            page.discoveryAdapter = null
        }
    }

    // Ryoku: pairing and connecting share one helper across every Ryoku
    // surface (ryoku-bluetooth-link: pairs when needed, trusts, connects,
    // retries), so the Pair and Connect buttons both run it.
    function link(device) {
        var address = String(device.address || "")
        if (address.length === 0 || linkProcess.running) {
            return
        }
        page.linkAddress = address
        linkProcess.command = Ryoku.BtLink.linkCommand(address)
        linkProcess.running = true
    }

    function linking(device) {
        return linkProcess.running && page.linkAddress === String(device.address || "")
    }

    Process {
        id: linkProcess
        command: []
        onExited: page.linkAddress = ""
    }

    Component.onDestruction: page.setDiscovery(false)

    ColumnLayout {
        id: content
        width: page.width
        spacing: 16

        PageHeader {
            shell: page.shell
            index: "02"
            title: "Bluetooth"
            subtitle: "BlueZ adapter, discovery, pairing, trust and connection control"
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Bluetooth adapter"
            subtitle: page.adapter !== null
                ? (page.adapter.name || page.adapter.adapterId || "DEFAULT ADAPTER")
                : "NO BLUEZ ADAPTER DETECTED"
            accent: shell.uiPalette[6]

            SettingsToggle {
                shell: page.shell
                Layout.fillWidth: true
                label: "Bluetooth radio"
                description: !Ryoku.BluetoothPower.available
                    ? "No adapter is available"
                    : page.adapterEnabled
                        ? "Adapter powered and ready"
                        : "Adapter disabled"
                checked: page.adapterEnabled
                onToggled: value => {
                    if (Ryoku.BluetoothPower.available) {
                        Ryoku.BluetoothPower.setEnabled(value)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    Layout.fillWidth: true
                    text: page.discovering
                        ? "DISCOVERY CHANNEL ACTIVE"
                        : page.devices.length + " DEVICES TRACKED"
                    color: shell.muted
                    font.family: shell.fontFamily
                    font.pixelSize: Math.round(8 * shell.fontScale)
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }

                SettingsButton {
                    shell: page.shell
                    label: page.discovering
                        ? "Stop scan"
                        : "Scan"
                    accent: shell.uiPalette[6]
                    enabled: page.adapter !== null && page.adapterEnabled
                    onClicked: page.setDiscovery(!page.discovering)
                }

                // Ryoku has no discoverable seam; like its own surfaces do for
                // discovery and trust, this writes the BlueZ adapter property.
                SettingsButton {
                    shell: page.shell
                    label: page.adapter !== null && page.adapter.discoverable
                        ? "Visible"
                        : "Hidden"
                    accent: shell.uiPalette[3]
                    enabled: page.adapter !== null && page.adapterEnabled
                    onClicked: page.adapter.discoverable = !page.adapter.discoverable
                }
            }
        }

        SettingsCard {
            shell: page.shell
            Layout.fillWidth: true
            title: "Devices"
            subtitle: "Pair, trust and connect nearby or remembered Bluetooth hardware"
            accent: shell.uiPalette[4]

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: page.devices

                    Rectangle {
                        id: deviceRow
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 72
                        color: modelData.connected
                            ? shell.surfaceAlt
                            : pointer.containsMouse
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
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                color: modelData.connected ? shell.success : shell.surface
                                border.width: modelData.connected ? 0 : shell.borderWidth
                                border.color: shell.border
                                radius: shell.cardRadius

                                IconImage {
                                    anchors {
                                        fill: parent
                                        margins: 10
                                    }
                                    source: Quickshell.iconPath(
                                        deviceRow.modelData.icon || "bluetooth",
                                        "bluetooth"
                                    )
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 3

                                Text {
                                    Layout.fillWidth: true
                                    text: deviceRow.modelData.name
                                        || deviceRow.modelData.deviceName
                                        || "UNNAMED DEVICE"
                                    color: shell.textStrong
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(11 * shell.fontScale)
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    // Ryoku: BtLink normalises BlueZ's 0..1 or 0..100 battery.
                                    text: (deviceRow.modelData.connected ? "CONNECTED" : "AVAILABLE")
                                        + (deviceRow.modelData.paired ? " // PAIRED" : "")
                                        + (deviceRow.modelData.trusted ? " // TRUSTED" : "")
                                        + (Ryoku.BtLink.batteryLevel(deviceRow.modelData) >= 0
                                            ? " // " + Ryoku.BtLink.batteryLevel(deviceRow.modelData) + "%"
                                            : "")
                                    color: shell.muted
                                    font.family: shell.fontFamily
                                    font.pixelSize: Math.round(7 * shell.fontScale)
                                    font.weight: Font.Bold
                                    font.letterSpacing: 0.5
                                }
                            }

                            SettingsButton {
                                shell: page.shell
                                label: deviceRow.modelData.pairing || page.linking(deviceRow.modelData)
                                    ? "Cancel"
                                    : !deviceRow.modelData.paired
                                        ? "Pair"
                                        : deviceRow.modelData.connected
                                            ? "Disconnect"
                                            : "Connect"
                                accent: deviceRow.modelData.connected
                                    ? shell.error
                                    : shell.uiPalette[4]
                                onClicked: {
                                    if (deviceRow.modelData.pairing || page.linking(deviceRow.modelData)) {
                                        // Ryoku: stop the link helper too, then cancel BlueZ's pairing.
                                        if (page.linking(deviceRow.modelData)) {
                                            linkProcess.running = false
                                        }
                                        if (deviceRow.modelData.pairing) {
                                            deviceRow.modelData.cancelPair()
                                        }
                                    } else if (deviceRow.modelData.connected) {
                                        deviceRow.modelData.disconnect()
                                    } else {
                                        page.link(deviceRow.modelData)
                                    }
                                }
                            }

                            SettingsButton {
                                visible: deviceRow.modelData.paired
                                shell: page.shell
                                label: deviceRow.modelData.trusted ? "Trusted" : "Trust"
                                accent: shell.uiPalette[3]
                                filled: deviceRow.modelData.trusted
                                onClicked: deviceRow.modelData.trusted = !deviceRow.modelData.trusted
                            }

                            SettingsButton {
                                visible: deviceRow.modelData.paired
                                shell: page.shell
                                label: "Forget"
                                danger: true
                                onClicked: deviceRow.modelData.forget()
                            }
                        }

                        MouseArea {
                            id: pointer
                            anchors.fill: parent
                            acceptedButtons: Qt.NoButton
                            hoverEnabled: true
                        }
                    }
                }

                Text {
                    visible: page.devices.length === 0
                    Layout.fillWidth: true
                    Layout.preferredHeight: 100
                    text: page.adapter !== null && page.adapterEnabled
                        ? "NO DEVICES TRACKED // START DISCOVERY"
                        : "BLUETOOTH ADAPTER IS OFFLINE"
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

    // Ryoku: upstream's 20 s discovery window, released through
    // BluetoothDiscovery so a scan another surface holds keeps running.
    Timer {
        id: scanTimer
        interval: 20000
        repeat: false
        onTriggered: page.setDiscovery(false)
    }
}
