pragma ComponentBehavior: Bound

import QtQuick
import inir.services
import inir.modules.waffle.looks

WaffleWidgetFace {
    id: root

    readonly property var readings: {
        const list = []
        if (root.widget.showCpu) list.push({ name: Translation.tr("CPU"), glyph: "memory", level: ResourceUsage.cpuUsage, value: Math.round(ResourceUsage.cpuUsage * 100) + "%" })
        if (root.widget.showMemory) list.push({ name: Translation.tr("RAM"), glyph: "storage", level: ResourceUsage.memoryUsedPercentage, value: Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%" })
        if (root.widget.showGpu) list.push({ name: Translation.tr("GPU"), glyph: "developer_board", level: ResourceUsage.gpuUsage, value: Math.round(ResourceUsage.gpuUsage * 100) + "%" })
        if (root.widget.showTemp) list.push({ name: Translation.tr("CPU heat"), glyph: "thermostat", level: ResourceUsage.cpuTemp / 100, value: ResourceUsage.cpuTemp > 0 ? ResourceUsage.cpuTemp + "°C" : "—" })
        if (root.widget.showGpuTemp) list.push({ name: Translation.tr("GPU heat"), glyph: "thermostat", level: ResourceUsage.gpuTemp / 100, value: ResourceUsage.gpuTemp > 0 ? ResourceUsage.gpuTemp + "°C" : "—" })
        if (root.widget.showDisk) list.push({ name: Translation.tr("Disk"), glyph: "storage", level: ResourceUsage.diskUsedPercentage, value: Math.round(ResourceUsage.diskUsedPercentage * 100) + "%" })
        return list
    }
    readonly property bool hero: root.widget.showCpu && !root.small
    readonly property var others: root.hero ? root.readings.slice(1) : root.readings
    readonly property int columns: !root.hero && !root.small ? 2 : 1

    FaceBlank {
        face: root
        visible: !root.readings.length
        glyph: "memory"
        title: Translation.tr("System monitor")
    }
    Item {
        id: processor
        visible: root.hero
        width: root.medium ? Math.round((parent.width - root.dp(14)) * 0.46) : parent.width
        height: root.medium ? parent.height : Math.round(parent.height * 0.47)

        FaceHead {
            id: processorHead
            face: root
            glyph: "memory"
            title: Translation.tr("CPU")
            trailing: ResourceUsage.cpuTemp > 0 ? ResourceUsage.cpuTemp + "°C" : ""
        }
        FaceDisplay {
            anchors.top: processorHead.bottom
            anchors.topMargin: root.dp(2)
            text: Math.round(ResourceUsage.cpuUsage * 100) + "%"
            size: root.figureSize(text, parent.width, root.dp(root.large ? 68 : 46))
            color: ResourceUsage.cpuUsage > 0.9 ? root.danger : root.foreground
        }
        Item {
            id: chart
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: root.dp(root.large ? 54 : 38)
            readonly property var samples: Array.from(ResourceUsage.cpuUsageHistory).slice(-24)
            Repeater {
                model: 24
                delegate: Rectangle {
                    required property int index
                    readonly property real value: chart.samples[index - (24 - chart.samples.length)] ?? 0
                    width: Math.max(1, Math.floor(chart.width / 24) - root.dp(2))
                    x: Math.round(index * chart.width / 24)
                    anchors.bottom: parent.bottom
                    height: Math.max(root.dp(2), Math.round(parent.height * Math.max(0, Math.min(1, value))))
                    radius: Math.min(width / 2, root.dp(2))
                    color: index === 23 ? root.accent : Qt.alpha(root.foreground, 0.28)
                }
            }
        }
    }

    Grid {
        id: ledger
        visible: root.others.length > 0
        anchors.left: root.hero && root.medium ? processor.right : parent.left
        anchors.leftMargin: root.hero && root.medium ? root.dp(14) : 0
        anchors.right: parent.right
        anchors.top: root.hero && root.large ? processor.bottom : parent.top
        anchors.topMargin: root.hero && root.large ? root.dp(10) : 0
        anchors.bottom: parent.bottom
        columns: root.columns
        columnSpacing: root.dp(12)
        rowSpacing: root.dp(3)
        readonly property int rowsCount: Math.max(1, Math.ceil(root.others.length / columns))
        readonly property real rowH: Math.max(1, Math.floor((height - rowSpacing * (rowsCount - 1)) / rowsCount))

        Repeater {
            model: root.others
            delegate: Item {
                id: reading
                required property var modelData
                readonly property color ink: modelData.level >= 0.9 ? root.danger : root.foreground
                width: Math.floor((ledger.width - ledger.columnSpacing * (ledger.columns - 1)) / ledger.columns)
                height: ledger.rowH

                FaceText {
                    id: label
                    anchors.left: parent.left
                    anchors.right: number.left
                    anchors.rightMargin: root.dp(4)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: meter.visible ? -root.dp(5) : 0
                    text: reading.modelData.name
                    font.pixelSize: Math.min(root.dp(13), Math.max(1, parent.height * 0.52))
                    color: root.foregroundSecondary
                }
                FaceText {
                    id: number
                    anchors.right: parent.right
                    anchors.verticalCenter: label.verticalCenter
                    text: reading.modelData.value
                    font.pixelSize: Math.min(root.dp(root.large ? 18 : 15), Math.max(1, parent.height * 0.58))
                    font.weight: Font.Medium
                    figures: true
                    color: reading.ink
                }
                FaceBar {
                    id: meter
                    visible: parent.height >= root.dp(30)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: label.bottom
                    anchors.topMargin: root.dp(3)
                    implicitHeight: root.dp(4)
                    foreground: root.foreground
                    tint: reading.modelData.level >= 0.9 ? root.danger : root.accent
                    level: reading.modelData.level
                }
            }
        }
    }
}
