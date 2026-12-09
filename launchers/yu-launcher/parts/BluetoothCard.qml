import QtQuick
import Quickshell.Bluetooth
import shell.services

// The connected Bluetooth device, audio first. Design height: 92.
Surface {
    id: root

    property var look

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connected: Bluetooth.devices.values.filter(d => d && d.connected)
    readonly property var device: {
        const audio = root.connected.filter(d => String(d.icon).indexOf("audio") === 0);
        // the one sound is going to wins over any other headset
        return audio.find(d => root.isSink(d)) || audio[0] || root.connected[0] || null;
    }
    function isSink(d) {
        const sink = Audio.sink ? String(Audio.sink.name) : "";
        return sink.indexOf("bluez") >= 0 && sink.indexOf(String(d.address).replace(/:/g, "_")) >= 0;
    }
    readonly property int battery: {
        if (!root.device || !root.device.batteryAvailable)
            return -1;
        const b = root.device.battery;
        return Math.round(b <= 1 ? b * 100 : b);
    }
    readonly property string status: {
        if (!root.device)
            return !root.adapter || !root.adapter.enabled ? root.look.t("BLUETOOTH OFF") : root.look.t("NO DEVICE");
        const what = root.isSink(root.device) ? root.look.t("ACTIVE AUDIO") : root.look.t("CONNECTED");
        const more = root.connected.length - 1;
        return root.look.t("BLUETOOTH · %1", [what]) + (more > 0 ? " · +" + more : "");
    }

    implicitHeight: 92

    Item {
        x: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 48; height: 48
        opacity: root.device ? 1 : 0.45
        Surface {
            anchors.fill: parent
            radius: root.look.ink ? 24 : root.look.style.radius
            chamfer: root.look.galdr ? 10 : 0
            fill: root.look.brutal ? root.look.alpha(root.look.accent, 0.12) : root.look.raised
            line: root.look.brutal ? 0 : 1
            stroke: root.look.galdr ? root.look.accent : root.look.line
        }
        Poly {
            x: 19; y: 14
            width: 10; height: 20
            d: "M0 5 L10 15 L5 20 L5 0 L10 5 L0 15"
            stroke: root.look.ink ? root.look.text : root.look.accentText
            line: root.look.ink ? 1.25 : 1.5
        }
    }

    Column {
        x: 84
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - 76
        spacing: 5
        Text {
            width: parent.width
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.device ? root.device.name : root.look.t("Not connected")
            color: root.look.text
            font.family: root.look.galdr ? root.look.display : root.look.family
            font.weight: root.look.galdr ? Font.DemiBold : root.look.strongWeight
            font.pixelSize: root.look.galdr ? 20 : 16
        }
        Meta {
            width: parent.width
            elide: Text.ElideRight
            look: root.look
            text: root.status
            font.pixelSize: 10
        }
    }

    Meta {
        anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
        visible: root.battery >= 0
        look: root.look
        text: root.battery + "%"
        font.pixelSize: 13
        font.letterSpacing: 0
        color: root.look.galdr ? root.look.accentText : root.look.text
    }
}
