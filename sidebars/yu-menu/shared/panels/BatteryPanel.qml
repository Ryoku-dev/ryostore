import QtQuick
import "../parts"

// Every device on a battery, by name.
PanelBody {
    id: root

    objectName: "panel-battery"
    bare: true
    width: 230
    spacing: 8

    Repeater {
        model: root.backend.batteries
        delegate: Column {
            id: device
            required property var modelData
            width: root.width
            spacing: 3
            T {
                objectName: "batteryName"
                width: parent.width
                look: root.look
                text: device.modelData.name || root.look.tr(device.modelData.word)
                font.weight: root.look.strongWeight
            }
            Meta {
                width: parent.width
                look: root.look
                label: [root.look.tr(device.modelData.word), root.look.tr("%1% battery", [device.modelData.percent]),
                    device.modelData.charging ? root.look.tr("charging") : ""].filter(t => t).join(" · ")
            }
        }
    }
}
