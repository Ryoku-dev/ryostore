import QtQuick
import "../parts"
import "../lib/format.js" as Format

// Processor and memory over time, and what uses them most.
PanelBody {
    id: root

    objectName: "panel-system"
    title: root.look.tr("System")
    readonly property var up: Format.uptime(root.backend.uptime)
    meta: root.backend.uptime > 0 ? root.look.tr(root.up.text, root.up.args) : ""
    topics: ["processes"]
    spacing: 8

    component Block: Column {
        id: block
        property var look
        property string label: ""
        property string detail: ""
        property real value: 0
        property var history: []
        spacing: 6
        Item {
            width: parent.width
            height: 30
            T { look: block.look; text: block.label }
            Meta { y: 20; look: block.look; label: block.detail }
            Title {
                anchors.right: parent.right
                look: block.look
                text: Format.percent(block.value) + "%"
                font.pixelSize: 20
            }
        }
        Sparkline {
            width: parent.width
            look: block.look
            values: block.history.length > 0 ? block.history : [block.value]
        }
    }

    Block {
        width: parent.width
        look: root.look
        label: root.look.tr("Processor")
        detail: root.backend.hasTemperature ? Math.round(root.backend.temperature) + " °C" : ""
        value: root.backend.cpu
        history: root.backend.cpuHistory
    }
    Block {
        width: parent.width
        look: root.look
        label: root.look.tr("Memory")
        detail: root.look.tr("%1 of %2 GB", [
            Format.decimal(root.backend.memoryUsed, root.look.decimalPoint),
            Format.decimal(root.backend.memoryTotal, root.look.decimalPoint, true)])
        value: root.backend.memory
        history: root.backend.memoryHistory
    }
    Meta {
        topPadding: 8
        look: root.look
        label: root.look.tr("Using most")
    }
    Column {
        width: parent.width
        T {
            visible: root.backend.processes.length === 0
            height: 30
            verticalAlignment: Text.AlignVCenter
            look: root.look
            text: root.look.tr("Measuring…")
            color: root.look.muted
            font.pixelSize: 12
        }
        Repeater {
            model: root.backend.processes
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                width: root.width
                height: 30
                T {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 170
                    look: root.look
                    text: row.modelData.name
                    font.pixelSize: 12
                }
                Meta {
                    anchors { right: memory.left; rightMargin: 24; verticalCenter: parent.verticalCenter }
                    look: root.look
                    label: Format.decimal(row.modelData.cpu, root.look.decimalPoint) + "%"
                    font.pixelSize: 10
                }
                Text {
                    id: memory
                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                    width: 66
                    horizontalAlignment: Text.AlignRight
                    text: Format.memory(row.modelData.mem, root.look.decimalPoint)
                    textFormat: Text.PlainText
                    color: root.look.muted
                    font.family: root.look.mono
                    font.pixelSize: 10
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    visible: row.index < root.backend.processes.length - 1
                    color: root.look.line
                }
            }
        }
    }
}
