/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// BLUETOOTH — Stepped PS2 Radar Dish & Split Cartridge Device Tags
// A rotating 12 fps diamond-ring radar sweep lights up when Bluetooth is on,
// with paired devices arranged as chunky two-tone hardware cartridge tags.
Item {
    id: root

    property var panelHost: null
    readonly property bool btOn: !!(panelHost && panelHost.btOn)
    readonly property var devices: (panelHost && panelHost.btDevices) ? panelHost.btDevices : []
    readonly property int linkedCount: panelHost ? Number(panelHost.btConnectedCount || 0) : 0

    property int sweepDeg: 0
    Timer {
        interval: 84
        repeat: true
        running: root.visible && root.btOn && !Settings.motionReduced
        onTriggered: {
            root.sweepDeg = (root.sweepDeg + 18) % 360;
            radarCanvas.requestPaint();
        }
    }
    onBtOnChanged: radarCanvas.requestPaint()
    onLinkedCountChanged: radarCanvas.requestPaint()

    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 12

        // Split header with display title + compact power switch
        Row {
            width: parent.width
            spacing: 8
            Label {
                width: parent.width - btToggle.width - 8
                anchors.verticalCenter: parent.verticalCenter
                voice: "display"; size: 22
                color: Pyro.bone
                text: "BLUETOOTH"
            }

            Item {
                id: btToggle
                width: 78; height: 32
                anchors.verticalCenter: parent.verticalCenter
                BoneSlab {
                    anchors.fill: parent; small: true
                    selected: root.btOn
                    hovered: btHov.hovered && !root.btOn
                    pressed: btTap.pressed
                    fill: root.btOn ? Pyro.ember : Pyro.char2
                    Label {
                        anchors.centerIn: parent
                        voice: "mono"; size: 11
                        color: root.btOn ? Pyro.hot : Pyro.ash
                        text: root.btOn ? "on" : "off"
                    }
                }
                HoverHandler { id: btHov; cursorShape: Qt.PointingHandCursor }
                TapHandler { id: btTap; onTapped: if (root.panelHost) root.panelHost.toggleBt() }
            }
        }

        // Stepped diamond-ring pixel radar panel
        Item {
            width: parent.width
            height: 152

            Chamfer {
                x: 4; y: 4; width: parent.width; height: parent.height
                cut: 8; fill: Pyro.ink; strokeW: 0
            }
            Chamfer {
                anchors.fill: parent
                cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2
            }

            Canvas {
                id: radarCanvas
                anchors.centerIn: parent
                width: 128; height: 128
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    var cx = width * 0.5, cy = height * 0.5;

                    // Crosshair grid (strict Pyro colors)
                    ctx.strokeStyle = Pyro.char2.toString();
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    ctx.moveTo(cx, 6); ctx.lineTo(cx, height - 6);
                    ctx.moveTo(6, cy); ctx.lineTo(width - 6, cy);
                    ctx.stroke();

                    // 3 stepped diamond rings
                    var radii = [22, 40, 56];
                    for (var i = 0; i < radii.length; i++) {
                        var r = radii[i];
                        ctx.strokeStyle = root.btOn
                            ? (i === 1 ? Pyro.ember.toString() : Pyro.char3.toString())
                            : Pyro.char2.toString();
                        ctx.lineWidth = i === 2 ? 2 : 1.5;
                        ctx.beginPath();
                        ctx.moveTo(cx, cy - r);
                        ctx.lineTo(cx + r, cy);
                        ctx.lineTo(cx, cy + r);
                        ctx.lineTo(cx - r, cy);
                        ctx.closePath();
                        ctx.stroke();
                    }

                    // Active sweeping wedge (hard-edged flat PS2 tones, no soft alpha)
                    if (root.btOn) {
                        var a0 = (root.sweepDeg - 46) * Math.PI / 180;
                        var aMid = (root.sweepDeg - 20) * Math.PI / 180;
                        var a1 = root.sweepDeg * Math.PI / 180;
                        ctx.fillStyle = Pyro.coal.toString();
                        ctx.beginPath();
                        ctx.moveTo(cx, cy);
                        ctx.arc(cx, cy, 52, a0, aMid);
                        ctx.closePath();
                        ctx.fill();
                        ctx.fillStyle = Pyro.blood.toString();
                        ctx.beginPath();
                        ctx.moveTo(cx, cy);
                        ctx.arc(cx, cy, 52, aMid, a1);
                        ctx.closePath();
                        ctx.fill();

                        ctx.strokeStyle = Pyro.flame.toString();
                        ctx.lineWidth = 2.5;
                        ctx.beginPath();
                        ctx.moveTo(cx, cy);
                        ctx.lineTo(cx + Math.cos(a1) * 54, cy + Math.sin(a1) * 54);
                        ctx.stroke();
                    }

                    // Linked device blips plotted on deterministic ring angles
                    for (var j = 0; j < root.devices.length && j < 6; j++) {
                        var dev = root.devices[j];
                        var conn = !!(dev && dev.connected);
                        var ang = (j * 67 + 25) * Math.PI / 180;
                        var dist = conn ? 28 : 44;
                        var bx = Math.round(cx + Math.cos(ang) * dist);
                        var by = Math.round(cy + Math.sin(ang) * dist);
                        ctx.fillStyle = Pyro.ink.toString();
                        ctx.fillRect(bx - 5, by - 5, 10, 10);
                        ctx.fillStyle = conn ? Pyro.core.toString() : Pyro.smoke.toString();
                        ctx.fillRect(bx - 3, by - 3, 6, 6);
                    }

                    // Center beacon square
                    ctx.fillStyle = Pyro.ink.toString();
                    ctx.fillRect(cx - 5, cy - 5, 10, 10);
                    ctx.fillStyle = root.btOn ? Pyro.core.toString() : Pyro.char3.toString();
                    ctx.fillRect(cx - 3, cy - 3, 6, 6);
                }
                Component.onCompleted: requestPaint()
            }

            // Corner count stamp inside radar frame
            Label {
                anchors { right: parent.right; bottom: parent.bottom; rightMargin: 12; bottomMargin: 10 }
                voice: "mono"; size: 10
                color: root.linkedCount > 0 ? Pyro.core : Pyro.ash
                text: root.btOn ? (root.linkedCount + " linked") : "standby"
            }
        }

        // Paired devices rendered as split cartridge tags with unified gliding hover frame
        Item {
            id: btList
            visible: root.btOn && root.devices.length > 0
            width: parent.width
            height: Math.max(0, root.devices.length * 54 - 8)
            property int hovIdx: -1
            property real hovY: 0
            onHovIdxChanged: if (hovIdx >= 0) hovY = hovIdx * 54

            Behavior on hovY {
                enabled: !Settings.motionReduced
                NumberAnimation { duration: 135; easing.type: Easing.OutBack; easing.overshoot: 1.06 }
            }

            // Unified gliding selection rail
            Chamfer {
                visible: btList.hovIdx >= 0
                y: Math.round(btList.hovY) - 2
                x: -2
                width: parent.width + 4; height: 50
                cut: 6; fill: "transparent"; strokeColor: Pyro.flame; strokeW: 2
                z: 0
            }

            Column {
                width: parent.width
                spacing: 8
                z: 1

                Repeater {
                    model: root.devices
                    delegate: Item {
                        id: btCard
                        required property var modelData
                        required property int index
                        readonly property bool conn: !!(modelData && modelData.connected)
                        readonly property string dName: String((modelData && (modelData.name || modelData.deviceName || modelData.address)) || "Device")
                        width: btList.width
                        height: 46

                        Chamfer {
                            x: 3; y: 3; width: parent.width; height: parent.height
                            cut: 5; fill: Pyro.ink; strokeW: 0
                        }

                        // Left dark cartridge bay
                        Chamfer {
                            width: parent.width - 62; height: parent.height
                            cut: 5; fill: btCard.conn ? Pyro.char2 : Pyro.char0
                            strokeColor: Pyro.ink; strokeW: 2
                        }

                        // Right snap action tab
                        Item {
                            anchors.right: parent.right
                            width: 66; height: parent.height
                            Chamfer {
                                anchors.fill: parent
                                cut: 4
                                fill: btCard.conn ? Pyro.ember : (btActHov.hovered ? Pyro.char3 : Pyro.char1)
                                strokeColor: Pyro.ink; strokeW: 2
                            }
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"; size: 10
                                color: btCard.conn ? Pyro.hot : Pyro.bone2
                                text: btCard.conn ? "drop" : "link"
                            }
                            HoverHandler { id: btActHov; cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: {
                                    var d = btCard.modelData;
                                    if (!d) return;
                                    if (d.connected && typeof d.disconnect === "function") d.disconnect();
                                    else if (typeof d.connect === "function") d.connect();
                                }
                            }
                        }

                        Row {
                            anchors {
                                left: parent.left; leftMargin: 10
                                verticalCenter: parent.verticalCenter
                            }
                            width: parent.width - 78
                            spacing: 9

                            // Status lamp housing with animated height
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10; height: 22
                                color: Pyro.ink
                                Rectangle {
                                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 2 }
                                    width: 6; height: btCard.conn ? 16 : 6
                                    color: btCard.conn ? Pyro.core : Pyro.smoke
                                    Behavior on height {
                                        enabled: !Settings.motionReduced
                                        NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                                    }
                                }
                            }

                            Column {
                                width: parent.width - 22
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1
                                Label {
                                    width: parent.width
                                    voice: "label"; size: 12
                                    color: btCard.conn ? Pyro.bone : Pyro.bone2
                                    text: btCard.dName
                                }
                                Label {
                                    voice: "mono"; size: 9
                                    color: btCard.conn ? Pyro.flame : Pyro.smoke
                                    text: btCard.conn ? "paired \u00B7 active" : "paired \u00B7 idle"
                                }
                            }
                        }

                        HoverHandler {
                            onHoveredChanged: {
                                if (hovered) btList.hovIdx = btCard.index;
                                else if (btList.hovIdx === btCard.index) btList.hovIdx = -1;
                            }
                        }
                    }
                }
            }
        }

        Label {
            visible: root.btOn && root.devices.length === 0
            voice: "mono"; size: 11; color: Pyro.smoke
            text: "no paired devices in range"
        }
    }
}
