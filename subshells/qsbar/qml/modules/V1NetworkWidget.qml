import QtQuick
import Quickshell
import Quickshell.Io
import "../IconMap.js" as IconMap
import shell.services as Ryoku

Item {
    id: rootMod
    required property var root

    readonly property string mode: Ryoku.Network.kind || "none"
    readonly property string ssid: Ryoku.Network.activeSsid
    readonly property int signal: Math.round(Ryoku.Network.level * 100)
    readonly property real dlRate: Ryoku.Network.downBps
    readonly property real ulRate: Ryoku.Network.upBps
    readonly property var dlHistory: Ryoku.Sysinfo.monitor.networkRxHistory || []
    readonly property var ulHistory: Ryoku.Sysinfo.monitor.networkTxHistory || []
    readonly property int maxSamples: Math.max(30, dlHistory.length, ulHistory.length)
    readonly property bool wantsTraffic: rootMod.visible && root.modNetwork
    onWantsTrafficChanged: Ryoku.Network.setTrafficActive(rootMod, wantsTraffic)
    Component.onCompleted: Ryoku.Network.setTrafficActive(rootMod, wantsTraffic)
    Component.onDestruction: Ryoku.Network.setTrafficActive(rootMod, false)

    function formatSpeed(bps) {
        var mb = bps / 1048576
        var s = mb < 10 ? mb.toFixed(2) : mb.toFixed(1)
        return s.padStart(5) + "M"  // always 6 chars: " 0.00M" … "100.0M"
    }


    readonly property var wifiIcons: [
        "signal_wifi_0_bar", "network_wifi_1_bar", "network_wifi_2_bar",
        "network_wifi_3_bar", "signal_wifi_4_bar"
    ]
    readonly property string wifiIconName: signal > 0
        ? wifiIcons[Math.min(4, Math.floor(signal / 22))]
        : "signal_wifi_off"

    readonly property string tooltipText: {
        if (mode === "wifi")     return ssid + " · " + signal + "%"
        if (mode === "ethernet") return "↓ " + formatSpeed(dlRate) + "/s  ↑ " + formatSpeed(ulRate) + "/s"
        return "Offline"
    }

    // hideable via modNetwork — but only on ethernet/none; on WiFi always shown
    implicitWidth: root.modNetwork ? (row.implicitWidth + 18) : 0
    // mirror the connection type so the ControlPanel can gate the Network toggle
    Binding { target: rootMod.root; property: "networkMode"; value: rootMod.mode }
    implicitHeight: 28

    Rectangle {
        x: 0; anchors.verticalCenter: parent.verticalCenter
        width: Math.round(row.implicitWidth) + 18
        height: root.pillH
        radius: root.pillRadius
        color: root.pill
        border.color: root.pillBorder
        border.width: root.pillBorderW
        PillShadow { theme: root }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 5

        // ── label ──
        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.compactNetwork
            text: "NET"
            color: mode === "none"
                ? Qt.rgba(root.seal.r, root.seal.g, root.seal.b, 0.7)
                : Qt.rgba(root.ink.r, root.ink.g, root.ink.b, 0.6)
            font.family: root.mono
            font.pixelSize: 12
            font.letterSpacing: 0.5
        }

        // ── ethernet: dual sparkline ──
        Canvas {
            id: netGraph
            visible: rootMod.mode === "ethernet" && !root.compactNetwork
            width: 36; height: 14
            anchors.verticalCenter: parent.verticalCenter

            property color tint: root.seal
            onTintChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)

                var dl = rootMod.dlHistory
                var ul = rootMod.ulHistory
                if (dl.length < 2 && ul.length < 2) return

                // shared scale so both lines are visually comparable
                var maxV = 1
                for (var n = 0; n < dl.length; n++) if (dl[n] > maxV) maxV = dl[n]
                for (var n = 0; n < ul.length; n++) if (ul[n] > maxV) maxV = ul[n]
                maxV *= 1.15

                function drawLine(history, color, fillAlpha, strokeW) {
                    if (history.length < 2) return
                    var pts = []
                    for (var i = 0; i < history.length; i++) {
                        pts.push({
                            x: (i / (rootMod.maxSamples - 1)) * width,
                            y: height - (history[i] / maxV) * height
                        })
                    }
                    // fill
                    ctx.beginPath()
                    ctx.moveTo(pts[0].x, height)
                    ctx.lineTo(pts[0].x, pts[0].y)
                    for (var j = 1; j < pts.length; j++) {
                        var cx = (pts[j-1].x + pts[j].x) / 2
                        ctx.bezierCurveTo(cx, pts[j-1].y, cx, pts[j].y, pts[j].x, pts[j].y)
                    }
                    ctx.lineTo(pts[pts.length-1].x, height)
                    ctx.closePath()
                    ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, fillAlpha)
                    ctx.fill()
                    // stroke
                    ctx.beginPath()
                    ctx.moveTo(pts[0].x, pts[0].y)
                    for (var k = 1; k < pts.length; k++) {
                        var mx = (pts[k-1].x + pts[k].x) / 2
                        ctx.bezierCurveTo(mx, pts[k-1].y, mx, pts[k].y, pts[k].x, pts[k].y)
                    }
                    ctx.strokeStyle = color
                    ctx.lineWidth = strokeW
                    ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.stroke()
                }

                drawLine(dl, root.seal,   0.12, 1.5)   // download — seal
                drawLine(ul, root.indigo, 0.10, 1.0)   // upload   — indigo
            }

            Connections {
                target: rootMod
                function onDlHistoryChanged() { netGraph.requestPaint() }
                function onUlHistoryChanged() { netGraph.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        // ── ethernet: down/up speed, stacked to save width ──
        Column {
            anchors.verticalCenter: parent.verticalCenter
            visible: rootMod.mode === "ethernet" && !root.compactNetwork
            spacing: 0
            UiText {
                width: 54; height: 11
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignRight
                text: "↓" + rootMod.formatSpeed(rootMod.dlRate)
                color: root.seal
                font.family: root.mono
                font.pixelSize: 10
            }
            UiText {
                width: 54; height: 11
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignRight
                text: "↑" + rootMod.formatSpeed(rootMod.ulRate)
                color: root.indigo
                font.family: root.mono
                font.pixelSize: 10
            }
        }

        // ── wifi: icon ──
        IconText {
            anchors.verticalCenter: parent.verticalCenter
            visible: rootMod.mode === "wifi"
            text: IconMap.icon(rootMod.wifiIconName)
            color: root.compactNetwork ? root.seal : root.ink
            font.pixelSize: root.compactNetwork ? 15 : 14
            Behavior on color { ColorAnimation { duration: 160 } }
        }

        IconText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.compactNetwork && rootMod.mode !== "wifi"
            text: IconMap.icon(rootMod.mode === "ethernet" ? "lan" : "signal_wifi_off")
            color: rootMod.mode === "ethernet"
                ? root.seal
                : Qt.rgba(root.seal.r, root.seal.g, root.seal.b, 0.65)
            font.pixelSize: rootMod.mode === "ethernet" ? 14 : 15
            Behavior on color { ColorAnimation { duration: 160 } }
        }

        // ── wifi: ssid ──
        UiText {
            anchors.verticalCenter: parent.verticalCenter
            visible: rootMod.mode === "wifi" && !root.compactNetwork
            text: rootMod.ssid
            color: root.seal
            font.family: root.mono
            font.pixelSize: 12
            font.letterSpacing: 1
        }
    }


    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }


    MouseArea {
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onEntered: tip.show()
        onExited:  { tip.hide() }
        onClicked: (e) => {
            tip.hide()
            if (e.button === Qt.RightButton) Quickshell.execDetached(["ryoku-shell", "hub", "open", "connections"])
            else root.networkVisible = !root.networkVisible
        }
    }
}
