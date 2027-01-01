/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// NETWORK — 2 a.m. Shortwave Radio / Police Scanner Signal Board
// Features a recessed transceiver screen with animated stepped signal mast,
// heavy dual-position radio power rocker, and tuning-dial AP cards.
Item {
    id: root

    property var panelHost: null
    readonly property bool hasNet: !!(panelHost && panelHost.hasNet)
    readonly property bool wifiOn: !!(panelHost && panelHost.wifiOn)
    readonly property bool vpnActive: !!(panelHost && panelHost.vpnActive)
    readonly property string activeSsid: panelHost ? String(panelHost.activeSsid || "") : ""
    readonly property var aps: (panelHost && panelHost.wifiAps) ? panelHost.wifiAps : []

    property int scanTick: 0
    Timer {
        interval: 220
        repeat: true
        running: root.visible && root.wifiOn && root.activeSsid.length === 0 && !Settings.motionReduced
        onTriggered: root.scanTick = (root.scanTick + 1) % 5
    }

    readonly property int activeSignal: {
        for (let i = 0; i < root.aps.length; i++) {
            if (String(root.aps[i].ssid || "") === root.activeSsid)
                return Number(root.aps[i].signal || 0);
        }
        return root.activeSsid.length > 0 ? 78 : 0;
    }

    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 12

        Label {
            voice: "display"
            size: 22
            color: Pyro.bone
            text: "NETWORK"
        }

        // Recessed transceiver CRT frequency & antenna readout bay
        Item {
            width: parent.width
            height: 92

            Chamfer {
                x: 4; y: 4; width: parent.width; height: parent.height
                cut: 8; fill: Pyro.ink; strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2
            }

            // Left: blocky 5-step rising pixel antenna mast
            Item {
                x: 16; y: 16
                width: 66; height: 60

                Rectangle { anchors.fill: parent; color: Pyro.ink }
                Row {
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
                    spacing: 4
                    Repeater {
                        model: 5
                        delegate: Rectangle {
                            id: mastBar
                            required property int index
                            readonly property int thr: (index + 1) * 18
                            readonly property bool lit: root.wifiOn && (
                                root.activeSsid.length > 0
                                    ? root.activeSignal >= thr
                                    : index === root.scanTick
                            )
                            width: 7
                            height: 10 + index * 8
                            anchors.bottom: parent.bottom
                            color: !lit ? Pyro.char2
                                : (index < 2 ? Pyro.blood : (index < 4 ? Pyro.flame : Pyro.core))
                        }
                    }
                }
            }

            // Right: tuned station readout
            Column {
                anchors {
                    left: parent.left; leftMargin: 96
                    right: parent.right; rightMargin: 14
                    verticalCenter: parent.verticalCenter
                }
                spacing: 4

                Label {
                    voice: "mono"; size: 10
                    color: root.wifiOn ? Pyro.flame : Pyro.smoke
                    text: !root.wifiOn ? "radio offline"
                        : (root.activeSsid.length > 0 ? "carrier locked" : "scanning bands...")
                }

                Label {
                    width: parent.width
                    voice: "label"; size: 15
                    color: root.wifiOn && root.activeSsid.length > 0 ? Pyro.core : Pyro.ash
                    text: !root.wifiOn ? "NO LINK"
                        : (root.activeSsid.length > 0 ? root.activeSsid : "OPEN AIR")
                }

                Row {
                    spacing: 8
                    Label {
                        voice: "mono"; size: 11
                        color: Pyro.bone2
                        text: root.wifiOn && root.activeSsid.length > 0 ? (root.activeSignal + "% sig") : "-- sig"
                    }
                    Rectangle {
                        visible: root.vpnActive
                        width: 44; height: 16
                        color: Pyro.ember
                        border.width: 1; border.color: Pyro.ink
                        Label {
                            anchors.centerIn: parent
                            voice: "mono"; size: 9
                            color: Pyro.hot
                            text: "vpn"
                        }
                    }
                }
            }
        }

        // Heavy physical two-half radio power rocker switch (OFF | ON)
        Item {
            id: rocker
            width: parent.width
            height: 44

            Chamfer {
                x: 4; y: 4; width: parent.width; height: parent.height
                cut: 6; fill: Pyro.ink; strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 6; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 2
            }

            // Gliding mechanical switch block
            Item {
                y: 4
                width: Math.floor((rocker.width - 8) * 0.5)
                height: rocker.height - 8
                x: root.wifiOn ? (4 + width) : 4

                Behavior on x {
                    enabled: !Settings.motionReduced
                    NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.1 }
                }

                Chamfer {
                    anchors.fill: parent
                    cut: 4
                    fill: root.wifiOn ? Pyro.ember : Pyro.char3
                    strokeColor: Pyro.ink; strokeW: 2
                }
            }

            Row {
                anchors.fill: parent
                Label {
                    width: parent.width * 0.5; height: parent.height
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    voice: "mono"; size: 12
                    color: !root.wifiOn ? Pyro.bone : Pyro.smoke
                    text: "off"
                }
                Label {
                    width: parent.width * 0.5; height: parent.height
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    voice: "mono"; size: 12
                    color: root.wifiOn ? Pyro.hot : Pyro.smoke
                    text: "wi-fi on"
                }
            }

            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: if (root.panelHost) root.panelHost.toggleWifi() }
        }

        // Nearby access points rendered as stepped tuning-dial cards
        Label {
            visible: root.wifiOn && root.aps.length > 0
            voice: "mono"; size: 11; color: Pyro.ash
            text: "tuned stations"
        }

        Item {
            id: apList
            visible: root.wifiOn && root.aps.length > 0
            width: parent.width
            height: Math.max(0, root.aps.length * 51 - 7)
            readonly property int tunedIdx: {
                for (let i = 0; i < root.aps.length; i++) {
                    if (String(root.aps[i].ssid || "") === root.activeSsid) return i;
                }
                return -1;
            }
            property int hovIdx: -1
            property real glideY: Math.max(0, tunedIdx) * 51
            property real hovY: 0
            onTunedIdxChanged: if (tunedIdx >= 0) glideY = tunedIdx * 51
            onHovIdxChanged: if (hovIdx >= 0) hovY = hovIdx * 51

            Behavior on glideY {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
            }
            Behavior on hovY {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 130; easing.type: Easing.OutCubic }
            }

            // Unified gliding hover rail behind non-active hovered card
            Chamfer {
                visible: apList.hovIdx >= 0 && apList.hovIdx !== apList.tunedIdx
                y: Math.round(apList.hovY)
                width: parent.width; height: 44
                cut: 5; fill: Pyro.char2; strokeColor: Pyro.flame; strokeW: 2
                z: 0
            }

            // Unified gliding ember slab behind tuned station
            Chamfer {
                visible: apList.tunedIdx >= 0
                y: Math.round(apList.glideY)
                width: parent.width; height: 44
                cut: 5; fill: Pyro.ember; strokeColor: Pyro.ink; strokeW: 2
                z: 0
            }

            Column {
                width: parent.width
                spacing: 7
                z: 1

                Repeater {
                    model: root.aps
                    delegate: Item {
                        id: apCard
                        required property var modelData
                        required property int index
                        readonly property string ssid: String(modelData.ssid || "")
                        readonly property int sig: Number(modelData.signal || 0)
                        readonly property bool cur: apList.tunedIdx === index
                        width: apList.width
                        height: 44

                        Chamfer {
                            visible: !apCard.cur && apList.hovIdx !== apCard.index
                            x: 3; y: 3; width: parent.width; height: parent.height
                            cut: 5; fill: Pyro.ink; strokeW: 0
                        }
                        Chamfer {
                            visible: !apCard.cur && apList.hovIdx !== apCard.index
                            anchors.fill: parent
                            cut: 5
                            fill: Pyro.char0
                            strokeColor: Pyro.ink; strokeW: 2
                        }

                        Row {
                            anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                            spacing: 10

                            // Mini 4-step signal stair
                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Repeater {
                                    model: 4
                                    delegate: Rectangle {
                                        required property int index
                                        readonly property bool on: apCard.sig >= (index + 1) * 22
                                        width: 4; height: 6 + index * 4
                                        anchors.bottom: parent.bottom
                                        color: !on ? Pyro.char2 : (apCard.cur ? Pyro.hot : Pyro.flame)
                                    }
                                }
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 96
                                spacing: 1
                                Label {
                                    width: parent.width
                                    voice: "label"; size: 12
                                    color: apCard.cur ? Pyro.bone : Pyro.bone2
                                    text: apCard.ssid
                                }
                                Label {
                                    voice: "mono"; size: 9
                                    color: apCard.cur ? Pyro.hot : Pyro.smoke
                                    text: apCard.sig + "% strength"
                                }
                            }

                            // Right tune badge
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 48; height: 22
                                color: apCard.cur ? Pyro.ink : Pyro.char2
                                border.width: 1; border.color: Pyro.ink
                                Label {
                                    anchors.centerIn: parent
                                    voice: "mono"; size: 9
                                    color: apCard.cur ? Pyro.core : Pyro.ash
                                    text: apCard.cur ? "tuned" : "join"
                                }
                            }
                        }

                        HoverHandler {
                            id: apHov
                            cursorShape: Qt.PointingHandCursor
                            onHoveredChanged: {
                                if (hovered) apList.hovIdx = apCard.index;
                                else if (apList.hovIdx === apCard.index) apList.hovIdx = -1;
                            }
                        }
                        TapHandler {
                            onTapped: {
                                if (!root.hasNet) return;
                                if (apCard.cur && typeof Runtime.hostNetwork.disconnectWifi === "function")
                                    Runtime.hostNetwork.disconnectWifi();
                                else if (typeof Runtime.hostNetwork.connectWifi === "function")
                                    Runtime.hostNetwork.connectWifi(apCard.ssid, "", "", false);
                            }
                        }
                    }
                }
            }
        }

        Label {
            visible: !root.hasNet
            voice: "mono"; size: 11; color: Pyro.smoke
            text: "network service unavailable in standalone mode"
            wrapMode: Text.Wrap
            width: parent.width
        }
    }
}
