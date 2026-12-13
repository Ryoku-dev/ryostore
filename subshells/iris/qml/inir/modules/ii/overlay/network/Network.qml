pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Qt5Compat.GraphicalEffects
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.ii.overlay
import shell.services as Ryoku

// The connection as a game feels it: the latency large over its trace (a lost reply spikes to the top), how steady
// it is beneath, then what flows down and up. Nothing runs while the tool is out of sight.
// Ryoku: no system probing from QML. The link and its traffic come from Ryoku's network seam (Ryoku.Network: the
// daemon's `network` topic and its system monitor) instead of reading /proc/net/route and /proc/net/dev, and latency is
// the time to an answer from the target's no-content endpoint, asked by Qt itself, instead of iNiR's bash /dev/tcp
// prober. iNiR's "Router" target is not offered: no Ryoku seam exposes the default gateway.
StyledOverlayWidget {
    id: root

    readonly property string target: {
        const t = Config.getNestedValue("overlay.network.target", "cloudflare")
        return ["cloudflare", "google"].includes(t) ? t : "cloudflare"
    }
    options: [
        { key: "overlay.network.target", label: "Measure against", fallback: "cloudflare",
            choices: [{ value: "cloudflare", label: "Cloudflare" }, { value: "google", label: "Google" }] }
    ]

    readonly property bool online: Ryoku.Network.connection?.online === true
    readonly property string host: !root.online ? ""
        : root.target === "google" ? "https://www.google.com/generate_204" : "https://cp.cloudflare.com/generate_204"
    readonly property string targetName: root.target === "google" ? "Google" : "Cloudflare"

    // Round trips in ms, -1 for a lost one; the newest last.
    property list<real> samples: []
    readonly property int keep: 60
    onHostChanged: {
        root.abortProbe()
        root.samples = []
    }

    readonly property var stats: {
        const recent = root.samples.slice(-30)
        const ok = recent.filter(v => v >= 0)
        const last = ok.length > 0 ? ok[ok.length - 1] : -1
        let jitter = 0
        for (let i = 1; i < ok.length; i++)
            jitter += Math.abs(ok[i] - ok[i - 1])
        return {
            last: last,
            jitter: ok.length > 1 ? jitter / (ok.length - 1) : 0,
            loss: recent.length > 0 ? (recent.length - ok.length) / recent.length : 0,
            lostNow: root.samples.length > 0 && root.samples[root.samples.length - 1] < 0
        }
    }
    // The trace's ceiling: room above the worst recent reply (40 ms at least), so a quiet line still reads as a line.
    readonly property real ceiling: {
        let worst = 0
        for (const v of root.samples)
            worst = Math.max(worst, v)
        return Math.max(40, Math.ceil(worst * 1.5 / 20) * 20)
    }
    readonly property list<real> trace: root.samples.map(v => v < 0 ? 1 : Math.min(1, v / root.ceiling))

    // One round trip in ms, -1 for a lost one.
    function sample(ms: real): void {
        const next = root.samples.slice(-(root.keep - 1))
        next.push(ms)
        root.samples = next
    }
    function ms(v: real): string { return v < 10 ? v.toFixed(1) : String(Math.round(v)) }


    // Traffic: Ryoku's system monitor, held on only while the tool shows.
    readonly property bool measuring: root.visible
    onMeasuringChanged: Ryoku.Network.setTrafficActive("iris-overlay-network", root.measuring)
    Component.onDestruction: {
        Ryoku.Network.setTrafficActive("iris-overlay-network", false)
        root.abortProbe()
    }
    readonly property real downRate: root.online ? Ryoku.Network.downBps : 0
    readonly property real upRate: root.online ? Ryoku.Network.upBps : 0
    function rate(bytes: real): string {
        const units = ["B/s", "KB/s", "MB/s", "GB/s"]
        let value = Math.max(0, bytes)
        let unit = 0
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024
            unit++
        }
        return value.toFixed(unit > 0 && value < 100 ? 1 : 0) + " " + units[unit]
    }

    // Latency: each second one request to the target, timed to its first answer (status and headers); no answer
    // within two seconds is a lost one. A new target or the tool going out of sight ends it.
    property var _probe: null
    property real _probeAt: 0
    function abortProbe(): void {
        const xhr = root._probe
        root._probe = null
        probeTimeout.stop()
        if (xhr) xhr.abort()
    }
    function probe(): void {
        if (root._probe || root.host.length === 0) return
        const xhr = new XMLHttpRequest()
        const host = root.host
        root._probe = xhr
        root._probeAt = Date.now()
        xhr.onreadystatechange = () => {
            if (root._probe !== xhr) return
            if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED || xhr.readyState === XMLHttpRequest.DONE) {
                const answered = xhr.status > 0
                const ms = Date.now() - root._probeAt
                root._probe = null
                probeTimeout.stop()
                if (host === root.host) root.sample(answered ? ms : -1)
                if (xhr.readyState !== XMLHttpRequest.DONE) xhr.abort()
            }
        }
        xhr.open("HEAD", host)
        xhr.send()
        probeTimeout.restart()
    }
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.measuring && root.host.length > 0
        onTriggered: root.probe()
        onRunningChanged: if (!running) root.abortProbe()
    }
    Timer {
        id: probeTimeout
        interval: 2000
        onTriggered: {
            if (!root._probe) return
            root.abortProbe()
            root.sample(-1)
        }
    }

    contentItem: Item {
        anchors.fill: parent
        implicitWidth: Math.round(300 * root.d)
        implicitHeight: Math.round(220 * root.d)

        ColumnLayout {
            anchors.fill: parent
            spacing: Math.round(8 * root.d)

            // Latency: its figure over its trace.
            Rectangle {
                id: card
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: OverlayLook.roundingNormal
                color: OverlayLook.colRecessed
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: card.width
                        height: card.height
                        radius: card.radius
                    }
                }

                Graph {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.top: readout.bottom
                    anchors.topMargin: Math.round(6 * root.d)
                    visible: root.online
                    values: root.trace
                    points: root.keep
                    alignment: Graph.Alignment.Right
                    color: root.stats.last >= 150 || root.stats.loss > 0.1 ? OverlayLook.colError : OverlayLook.colPrimary
                    fillOpacity: 0.22
                }

                Column {
                    id: readout
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Math.round(12 * root.d)
                    spacing: 0
                    Row {
                        spacing: Math.round(6 * root.d)
                        MaterialSymbol {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.online ? "network_ping" : "signal_disconnected"
                            iconSize: Math.round(16 * root.d)
                            fill: 1
                            color: root.online ? OverlayLook.colPrimary : OverlayLook.colSubtext
                        }
                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.online ? Translation.tr("Latency to %1").arg(root.targetName) : Translation.tr("Offline")
                            color: OverlayLook.colSubtext
                            font.family: OverlayLook.fontMain
                            font.pixelSize: OverlayLook.typeMeta
                            font.weight: Font.DemiBold
                        }
                    }
                    Row {
                        spacing: Math.round(4 * root.d)
                        StyledText {
                            id: figure
                            text: !root.online || root.stats.last < 0 ? "--" : root.ms(root.stats.last)
                            color: root.stats.last >= 150 ? OverlayLook.colError : OverlayLook.colOnLayer1
                            font.family: OverlayLook.fontNumbers
                            font.features: ({ "tnum": 1 })
                            font.pixelSize: OverlayLook.typeFigure
                            font.weight: Font.DemiBold
                        }
                        StyledText {
                            anchors.baseline: figure.baseline
                            visible: figure.text !== "--"
                            text: "ms"
                            color: OverlayLook.colSubtext
                            font.family: OverlayLook.fontMain
                            font.pixelSize: OverlayLook.typeMeta
                            font.weight: Font.DemiBold
                        }
                    }
                    StyledText {
                        width: parent.width
                        elide: Text.ElideRight
                        visible: root.online
                        text: root.stats.lostNow ? Translation.tr("No reply")
                            : root.samples.length < 2 ? Translation.tr("Measuring…")
                            : [Translation.tr("Jitter %1 ms").arg(root.ms(root.stats.jitter)),
                               Translation.tr("Loss %1%").arg(Math.round(root.stats.loss * 100))].join("  ·  ")
                        color: root.stats.lostNow || root.stats.loss > 0.1 ? OverlayLook.colError : OverlayLook.colSubtext
                        font.family: OverlayLook.fontMain
                        font.pixelSize: OverlayLook.typeMeta
                    }
                }
            }

            // What flows now on the default route.
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(4 * root.d)
                Repeater {
                    model: [
                        { glyph: "arrow_downward", label: Translation.tr("Down"), value: root.downRate },
                        { glyph: "arrow_upward", label: Translation.tr("Up"), value: root.upRate }
                    ]
                    Rectangle {
                        id: flow
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: Math.round(40 * root.d)
                        radius: OverlayLook.roundingSmall
                        color: OverlayLook.colRecessed
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Math.round(10 * root.d)
                            anchors.rightMargin: Math.round(10 * root.d)
                            spacing: Math.round(6 * root.d)
                            MaterialSymbol {
                                text: flow.modelData.glyph
                                iconSize: Math.round(16 * root.d)
                                color: OverlayLook.colPrimary
                            }
                            StyledText {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                text: flow.modelData.label
                                color: OverlayLook.colSubtext
                                font.family: OverlayLook.fontMain
                                font.pixelSize: OverlayLook.typeFootnote
                                font.weight: Font.DemiBold
                            }
                            StyledText {
                                text: root.online ? root.rate(flow.modelData.value) : "--"
                                color: OverlayLook.colOnLayer1
                                font.family: OverlayLook.fontNumbers
                                font.features: ({ "tnum": 1 })
                                font.pixelSize: OverlayLook.typeMeta
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                }
            }
        }
    }
}
