pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components
import inir.modules.iris.album.kit

// What the machine is doing: the processor's last minute drawn on the page, and the rest as a list with a line each.
Column {
    id: root
    property var card: null
    readonly property real d: IrisStyle.density
    spacing: 0
    ResourceUsageMonitor { target: root; active: root.card?.contentActive ?? false }

    Item {
        id: sleeve
        readonly property var history: Array.from(ResourceUsage.cpuUsageHistory ?? [])
        readonly property real average: sleeve.history.length > 0 ? sleeve.history.reduce((a, b) => a + b, 0) / sleeve.history.length : 0
        width: parent.width
        height: Math.round(112 * root.d)
        Shape {
            id: line
            visible: sleeve.history.length > 2
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Math.round(4 * root.d)
            width: parent.width
            height: Math.round(48 * root.d)
            preferredRendererType: Shape.CurveRenderer
            // Scaled to the minute's own peak (never under a quarter), so a quiet machine still draws its shape.
            readonly property real ceiling: Math.max(0.25, Math.min(1, Math.max(...sleeve.history, 0) * 1.3))
            function py(v: real): real { return line.height * (1 - Math.max(0, Math.min(1, v / line.ceiling)) * 0.92) }
            readonly property string trace: sleeve.history.map((v, i) => (i === 0 ? "M " : " L ") + i / Math.max(1, sleeve.history.length - 1) * line.width + " " + line.py(v)).join("")
            ShapePath {
                strokeColor: "transparent"
                fillGradient: LinearGradient {
                    x1: 0; y1: 0; x2: 0; y2: line.height
                    GradientStop { position: 0; color: Qt.alpha(IrisTone.ink, 0.2) } // iris-literal: the line's own light on the page
                    GradientStop { position: 1; color: Qt.alpha(IrisTone.ink, 0) } // iris-literal: and its end
                }
                PathSvg { path: line.trace.length > 0 ? line.trace + " L " + line.width + " " + line.height + " L 0 " + line.height + " Z" : "" }
            }
            ShapePath {
                strokeColor: IrisTone.ink
                strokeWidth: Math.max(2, 2 * root.d)
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                PathSvg { path: line.trace }
            }
        }
        Column {
            AlbumWords { voice: "detail"; text: Translation.tr("Processor") }
            IrisNumber { text: Math.round(ResourceUsage.cpuUsage * 100) + "%"; pixelSize: Math.round(30 * root.d); weight: Font.Bold; color: IrisTone.ink }
        }
        Column {
            anchors.right: parent.right
            y: Math.round(2 * root.d)
            AlbumWords {
                anchors.right: parent.right
                visible: ResourceUsage.cpuFrequencyMhz > 0
                voice: "small"
                text: Translation.tr("%1 cores · %2 GHz").arg(ResourceUsage.cpuCoreUsage.length).arg((ResourceUsage.cpuFrequencyMhz / 1000).toFixed(1))
            }
            AlbumWords {
                anchors.right: parent.right
                visible: sleeve.history.length > 2
                voice: "small"
                text: Translation.tr("avg %1%").arg(Math.round(sleeve.average * 100))
                font.features: ({ "tnum": 1 })
            }
        }
    }
    AlbumSlab {
        ruled: true
        width: parent.width
        Column {
            width: parent.width
            spacing: Math.round(12 * root.d)
            Repeater {
                // The kinds alone: a reading rebuilt each tick would rebuild its row, and its bar would jump.
                model: ["memory", "heat", "disk", ResourceUsage.gpuPollingAllowed && ResourceUsage.gpuDevicePath.length > 0 ? "gpu" : "swap"]
                Item {
                    id: meter
                    required property string modelData
                    readonly property var reading: meter.modelData === "memory" ? { label: Translation.tr("Memory"), level: ResourceUsage.memoryUsedPercentage, value: Math.round(ResourceUsage.memoryUsedPercentage * 100) + "%",
                            detail: ResourceUsage.kbToGbString(ResourceUsage.memoryUsed) + " / " + ResourceUsage.maxAvailableMemoryString, warn: 0.85 }
                        : meter.modelData === "heat" ? { label: Translation.tr("Heat"), level: ResourceUsage.tempPercentage, value: ResourceUsage.maxTemp + "°",
                            detail: Translation.tr("Warns at %1°").arg(ResourceUsage.tempWarningThreshold), warn: ResourceUsage.tempWarningThreshold / 100 }
                        : meter.modelData === "disk" ? { label: Translation.tr("Disk"), level: ResourceUsage.diskUsedPercentage, value: Math.round(ResourceUsage.diskUsedPercentage * 100) + "%",
                            detail: Translation.tr("%1 GB free").arg(Math.round((ResourceUsage.diskTotal - ResourceUsage.diskUsed) / 1e9)), warn: 0.9 }
                        : meter.modelData === "gpu" ? { label: Translation.tr("Graphics"), level: ResourceUsage.gpuUsage, value: Math.round(ResourceUsage.gpuUsage * 100) + "%",
                            detail: ResourceUsage.gpuTemp > 0 ? ResourceUsage.gpuTemp + "°C" : "", warn: 0.9 }
                        : { label: Translation.tr("Swap"), level: ResourceUsage.swapUsedPercentage, value: Math.round(ResourceUsage.swapUsedPercentage * 100) + "%",
                            detail: ResourceUsage.kbToGbString(ResourceUsage.swapUsed) + " / " + ResourceUsage.maxAvailableSwapString, warn: 0.85 }
                    readonly property real level: Math.max(0, Math.min(1, Number(meter.reading.level) || 0))
                    readonly property color ink: meter.level >= meter.reading.warn ? IrisStyle.danger : IrisTone.ink
                    width: parent.width
                    height: name.height + Math.round(10 * root.d)
                    AlbumWords { id: name; text: meter.reading.label }
                    AlbumWords {
                        x: name.width + Math.round(8 * root.d)
                        anchors.baseline: name.baseline
                        width: parent.width - x - figure.width - Math.round(8 * root.d)
                        voice: "small"
                        text: meter.reading.detail
                    }
                    AlbumWords { id: figure; anchors.right: parent.right; text: meter.reading.value; font.features: ({ "tnum": 1 }) }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Math.round(2 * root.d)
                        radius: height / 2
                        color: IrisTone.line
                        Rectangle {
                            width: Math.max(height, Math.round(parent.width * meter.level))
                            height: parent.height
                            radius: height / 2
                            color: meter.ink
                            Behavior on width { enabled: root.card?.contentActive ?? false; NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
        }
    }
}
