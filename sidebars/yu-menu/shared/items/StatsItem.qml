import QtQuick
import "../parts"
import "../lib/format.js" as Format

// Processor and memory in use.
BarItem {
    id: root

    // "both", "cpu" or "memory"
    property string shows: "both"

    objectName: "stats"
    panel: "system"
    pad: look.px(12)

    Claim {
        backend: root.backend
        topic: "stats"
        wanted: root.visible
    }

    component Gauge: Item {
        id: gauge
        property var look
        property string label: ""
        property real value: 0
        width: gauge.look.px(56)
        height: gauge.look.px(20)
        Meta {
            renderType: gauge.look.barRender
            anchors { left: parent.left; baseline: number.baseline }
            look: gauge.look
            label: gauge.label
            font.pixelSize: gauge.look.type(8)
        }
        Text {
            id: number
            anchors.right: parent.right
            y: 0
            text: Format.percent(gauge.value) + "%"
            textFormat: Text.PlainText
            color: gauge.look.text
            font.family: gauge.look.mono
            font.pixelSize: gauge.look.type(10)
            renderType: gauge.look.barRender
        }
        Rectangle {
            y: gauge.height - height
            width: parent.width
            height: Math.max(1, gauge.look.px(2))
            color: gauge.look.faint
            Rectangle {
                width: parent.width * gauge.value
                height: parent.height
                color: gauge.look.mark
            }
        }
    }

    Row {
        spacing: root.look.px(14)
        Gauge {
            objectName: "cpuGauge"
            visible: root.shows !== "memory"
            look: root.look; label: root.look.tr("CPU"); value: root.backend.cpu
        }
        Gauge {
            objectName: "memoryGauge"
            visible: root.shows !== "cpu"
            look: root.look; label: root.look.tr("RAM"); value: root.backend.memory
        }
    }
}
