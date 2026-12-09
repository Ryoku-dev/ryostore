import QtQuick
import "../parts"
import "../lib/format.js" as Format

// The connection in use, its traffic and the other networks in reach.
PanelBody {
    id: root

    objectName: "panel-network"
    title: root.look.tr("Network")
    hasSwitch: root.backend.wifiPresent
    switchOn: root.backend.wifiEnabled
    onSwitched: on => root.backend.setWifi(on)
    topics: ["traffic"]
    spacing: 8

    readonly property bool connected: root.backend.networkKind !== ""
    readonly property string address: root.backend.address

    ListRow {
        width: parent.width
        look: root.look
        title: !root.connected ? root.look.tr("Not connected")
            : root.backend.networkKind === "ethernet" ? root.look.tr("Wired network") : root.backend.ssid
        detail: !root.connected ? ""
            : root.look.tr("Connected") + (root.address ? " · " + root.address : "")
        icon: !root.connected ? "wifiOff" : root.backend.networkKind === "ethernet" ? "ethernet" : "wifi"
        chosen: root.connected
        trailing: root.connected ? "✓" : ""
        usable: false
    }

    Row {
        visible: root.connected
        width: parent.width
        spacing: 14
        component Rate: Item {
            id: rate
            property var look
            property string label: ""
            property string value: ""
            height: 56
            Plate {
                anchors.fill: parent
                radius: rate.look.ink ? 12 : rate.look.radius
                chamfer: rate.look.chamfer
                fill: rate.look.alpha(rate.look.raised, 0.7)
            }
            Meta { x: 14; y: 10; look: rate.look; label: rate.label }
            Text {
                x: 14; y: 27
                text: rate.value
                textFormat: Text.PlainText
                color: rate.look.text
                font.family: rate.look.mono
                font.pixelSize: 15
            }
        }
        Rate {
            width: (parent.width - 14) / 2
            look: root.look
            label: root.look.tr("Downloading")
            value: Format.rate(root.backend.downRate, root.look.decimalPoint)
        }
        Rate {
            width: (parent.width - 14) / 2
            look: root.look
            label: root.look.tr("Uploading")
            value: Format.rate(root.backend.upRate, root.look.decimalPoint)
        }
    }

    T {
        visible: root.backend.wifiPresent && !root.backend.wifiEnabled
        look: root.look
        text: root.look.tr("Wi-Fi is off")
        color: root.look.muted
    }
    Column {
        width: parent.width
        spacing: 2
        visible: root.backend.wifiPresent && root.backend.accessPoints.length > 0
        Repeater {
            model: root.backend.wifiPresent ? root.backend.accessPoints : []
            delegate: ListRow {
                id: network
                required property var modelData
                objectName: "ap-" + network.modelData.ssid
                width: root.width
                look: root.look
                title: network.modelData.ssid
                detail: network.modelData.saved ? root.look.tr("Saved")
                    : network.modelData.secured ? root.look.tr("Protected") : root.look.tr("Open")
                icon: "wifi"
                trailing: Math.round(network.modelData.strength) + "%"
                onClicked: if (!root.backend.joinNetwork(network.modelData.ssid)
                    && network.modelData.needsPassword) root.desk.controller.close()
            }
        }
    }
    Button {
        objectName: "moreNetworks"
        width: parent.width
        look: root.look
        label: root.backend.wifiPresent ? root.look.tr("More networks") : root.look.tr("Network settings")
        onClicked: {
            const backend = root.backend;
            root.desk.controller.close();
            backend.openNetworkSettings();
        }
    }
}
