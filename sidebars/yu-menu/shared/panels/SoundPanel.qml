import QtQuick
import "../parts"

// Output and input volume, and which device each uses.
PanelBody {
    id: root

    objectName: "panel-sound"
    title: root.look.tr("Sound")
    spacing: 6

    component Level: Column {
        id: level
        property var look
        property string label: ""
        property string readout: ""
        property real value: 0
        property bool usable: true
        property string sliderName: ""
        signal moved(real value)
        spacing: 2
        Item {
            width: parent.width
            height: 18
            T { look: level.look; text: level.label }
            Text {
                anchors.right: parent.right
                text: level.readout
                textFormat: Text.PlainText
                color: level.look.text
                font.family: level.look.mono
                font.pixelSize: 11
            }
        }
        Slider {
            objectName: level.sliderName
            width: parent.width
            look: level.look
            value: level.value
            usable: level.usable
            onMoved: v => level.moved(v)
        }
    }

    component Devices: Flickable {
        id: devices
        property var look
        property var list: []
        signal chosen(string key)
        height: Math.min(contentHeight, 3 * 52)
        contentHeight: column.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: contentHeight > height
        Column {
            id: column
            width: devices.width
            spacing: 6
            Repeater {
                model: devices.list
                delegate: ListRow {
                    id: row
                    required property var modelData
                    objectName: "device-" + row.modelData.key
                    width: column.width
                    look: devices.look
                    title: row.modelData.name
                    detail: row.modelData.current
                        ? (row.modelData.bluetooth ? devices.look.tr("Bluetooth") : devices.look.tr("In use"))
                        : row.modelData.detail || (row.modelData.bluetooth
                            ? devices.look.tr("Bluetooth") : devices.look.tr("Available"))
                    icon: row.modelData.kind === "mic" || row.modelData.kind === "headphones"
                        ? row.modelData.kind : "speaker"
                    chosen: row.modelData.current
                    trailing: row.modelData.current ? "✓" : ""
                    onClicked: devices.chosen(row.modelData.key)
                }
            }
        }
    }

    T {
        visible: !root.backend.hasOutput && !root.backend.hasInput
        look: root.look
        text: root.look.tr("No audio device")
        color: root.look.muted
    }
    Level {
        visible: root.backend.hasOutput
        width: parent.width
        look: root.look
        sliderName: "outputLevel"
        label: root.look.tr("Output")
        readout: root.backend.muted ? root.look.tr("Muted") : Math.round(root.backend.volume * 100) + "%"
        value: root.backend.muted ? 0 : root.backend.volume
        onMoved: v => root.backend.setVolume(v)
    }
    Devices {
        width: parent.width
        look: root.look
        list: root.backend.outputs
        onChosen: key => root.backend.setOutput(key)
    }
    Divider {
        visible: root.backend.hasInput
        look: root.look
        width: parent.width
    }
    Level {
        visible: root.backend.hasInput
        width: parent.width
        look: root.look
        sliderName: "inputLevel"
        label: root.look.tr("Input")
        readout: root.backend.micMuted ? root.look.tr("Muted") : Math.round(root.backend.micVolume * 100) + "%"
        value: root.backend.micMuted ? 0 : root.backend.micVolume
        onMoved: v => root.backend.setMicVolume(v)
    }
    Devices {
        width: parent.width
        visible: root.backend.hasInput
        look: root.look
        list: root.backend.inputs
        onChosen: key => root.backend.setInput(key)
    }
    Item { width: 1; height: 4 }
    Button {
        objectName: "muteAll"
        width: parent.width
        look: root.look
        label: root.backend.allMuted ? root.look.tr("Unmute all") : root.look.tr("Mute all")
        lit: root.backend.allMuted
        onClicked: root.backend.toggleMuteAll()
    }
}
