import QtQuick
import "../parts"

// What the wheel on the menu button shows: this monitor's brightness.
PanelBody {
    id: root

    objectName: "panel-brightness"
    bare: true
    topics: ["brightness"]
    width: 242

    readonly property var light: root.backend.ownLight

    Row {
        spacing: 10
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "sun"
            size: 20
            tone: root.look.text
        }
        Slider {
            objectName: "wheelLight"
            anchors.verticalCenter: parent.verticalCenter
            width: 156
            look: root.look
            value: root.light && root.light.value >= 0 ? root.light.value : 0
            usable: root.light !== null && root.light.value >= 0
            onMoved: v => root.backend.setBrightness(root.light.key, v)
        }
        Text {
            objectName: "wheelReadout"
            anchors.verticalCenter: parent.verticalCenter
            width: 46
            horizontalAlignment: Text.AlignRight
            textFormat: Text.PlainText
            text: root.light && root.light.value >= 0 ? Math.round(root.light.value * 100) + "%"
                : root.backend.lightsProbed && root.light === null ? "—" : "…"
            color: root.look.text
            font.family: root.look.mono
            font.pixelSize: 12
        }
    }
}
