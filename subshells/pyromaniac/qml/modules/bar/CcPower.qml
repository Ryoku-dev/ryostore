/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// POWER — Chunky Fuel-Cell Core & 3-Gear Throttle Gate
// Centerpiece vertical segmented battery core beside a large wattage readout,
// paired with a horizontal mechanical shifter gate whose ember selector glides
// smoothly across available power profiles.
Item {
    id: root

    property var panelHost: null
    readonly property bool batPresent: !!(panelHost && panelHost.batPresent)
    readonly property int batPct: panelHost ? Number(panelHost.batPct || 0) : 0
    readonly property bool batCharging: !!(panelHost && panelHost.batCharging)
    readonly property real batRateW: panelHost ? Number(panelHost.batRateW || 0) : 0
    readonly property var profiles: (panelHost && panelHost.powerProfiles) ? panelHost.powerProfiles : []
    readonly property string activeProfile: panelHost ? String(panelHost.activeProfile || "balanced") : "balanced"

    function shortProfile(name) {
        var s = String(name || "").toLowerCase();
        if (s.indexOf("saver") >= 0 || s.indexOf("low") >= 0) return "eco";
        if (s.indexOf("perf") >= 0 || s.indexOf("high") >= 0) return "max";
        if (s.indexOf("bal") >= 0) return "bal";
        return s.slice(0, 4);
    }

    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 14

        Label {
            voice: "display"; size: 22
            color: Pyro.bone
            text: "POWER"
        }

        // Fuel-cell core + numeric readout bay
        Item {
            width: parent.width
            height: 204

            Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 8; fill: Pyro.ink; strokeW: 0 }
            Chamfer { anchors.fill: parent; cut: 8; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2 }

            Row {
                anchors { fill: parent; margins: 18 }
                spacing: 18

                // Vertical 10-cell chunky fuel tank
                Item {
                    width: 84; height: parent.height

                    // Terminal cap
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 0; width: 34; height: 10
                        color: Pyro.ash
                        border.width: 2; border.color: Pyro.ink
                    }

                    // Main tank body
                    Rectangle {
                        y: 8
                        width: parent.width
                        height: parent.height - 8
                        color: Pyro.ink
                        border.width: 2; border.color: Pyro.char3

                        Column {
                            anchors { fill: parent; margins: 6 }
                            spacing: 3
                            Repeater {
                                model: 10
                                delegate: Rectangle {
                                    required property int index
                                    readonly property int cellIdx: 9 - index
                                    readonly property int thr: (cellIdx + 1) * 10 - 4
                                    readonly property bool filled: root.batPresent ? (root.batPct >= thr) : true
                                    width: parent.width
                                    height: Math.floor((parent.height - 27) / 10)
                                    color: !filled ? Pyro.char1
                                        : !root.batPresent ? Pyro.flame
                                        : (root.batPct <= 20 && !root.batCharging) ? Pyro.ember
                                        : cellIdx < 3 ? Pyro.blood
                                        : cellIdx < 6 ? Pyro.ember
                                        : cellIdx < 8 ? Pyro.flame
                                        : Pyro.core
                                    border.width: 1; border.color: Pyro.ink
                                }
                            }
                        }
                    }
                }

                // Right numeric instrumentation
                Column {
                    width: parent.width - 102
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Label {
                        voice: "mono"; size: 11
                        color: root.batCharging ? Pyro.core : Pyro.ash
                        text: !root.batPresent ? "ac mains"
                            : (root.batCharging ? "charging cell" : "on battery")
                    }

                    Label {
                        voice: "mono"; size: 36
                        color: (!root.batPresent || root.batCharging) ? Pyro.core
                            : (root.batPct <= 20 ? Pyro.ember : Pyro.bone)
                        text: root.batPresent ? (root.batPct + "%") : "AC"
                    }

                    Rectangle {
                        width: parent.width
                        height: 28
                        color: Pyro.ink
                        border.width: 1; border.color: Pyro.char3
                        Label {
                            anchors.centerIn: parent
                            voice: "mono"; size: 11
                            color: Pyro.flame
                            text: !root.batPresent ? "wall power"
                                : (root.batRateW > 0 ? (root.batRateW.toFixed(1) + " W draw") : "idle draw")
                        }
                    }

                    Label {
                        voice: "mono"; size: 10
                        color: Pyro.bone2
                        text: "mode: " + root.activeProfile
                    }
                }
            }
        }

        // Mechanical 3-Gear Shifter Gate for Power Profiles (unified gliding knob!)
        Column {
            visible: root.profiles.length > 0
            width: parent.width
            spacing: 8

            Label {
                voice: "mono"; size: 11; color: Pyro.ash
                text: "throttle gate"
            }

            Item {
                id: gateTrack
                width: parent.width
                height: 54
                readonly property int n: Math.max(1, root.profiles.length)
                readonly property int activeIdx: {
                    var idx = root.profiles.indexOf(root.activeProfile);
                    return idx >= 0 ? idx : 0;
                }
                readonly property real slotW: (width - 12) / n

                Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 7; fill: Pyro.ink; strokeW: 0 }
                Chamfer { anchors.fill: parent; cut: 7; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2 }

                // Recessed horizontal gear slot rail
                Rectangle {
                    anchors { verticalCenter: parent.verticalCenter; left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18 }
                    height: 8
                    color: Pyro.ink
                }

                // Single unified gliding ember shifter knob
                Item {
                    y: 6
                    width: Math.max(40, gateTrack.slotW - 4)
                    height: gateTrack.height - 12
                    x: 8 + gateTrack.activeIdx * gateTrack.slotW

                    Behavior on x {
                        enabled: !Settings.motionReduced
                        NumberAnimation { duration: 165; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
                    }

                    Chamfer { x: 2; y: 2; width: parent.width; height: parent.height; cut: 5; fill: Pyro.ink; strokeW: 0 }
                    Chamfer { anchors.fill: parent; cut: 5; fill: Pyro.ember; strokeColor: Pyro.ink; strokeW: 2 }
                }

                Row {
                    anchors { fill: parent; margins: 6 }
                    Repeater {
                        model: root.profiles
                        delegate: Item {
                            id: gearStop
                            required property string modelData
                            required property int index
                            readonly property bool cur: root.activeProfile === modelData
                            width: gateTrack.slotW
                            height: gateTrack.height - 12

                            Label {
                                anchors.centerIn: parent
                                voice: "mono"; size: 11
                                color: gearStop.cur ? Pyro.hot : Pyro.bone2
                                text: root.shortProfile(gearStop.modelData)
                            }

                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: if (Runtime.hostPowerProfiles && typeof Runtime.hostPowerProfiles.setProfile === "function")
                                    Runtime.hostPowerProfiles.setProfile(gearStop.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
