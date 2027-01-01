/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"
import "../../services"

// FOCUS — Physical Desk Breaker Switchboard
// A 2x2 bank of mechanical vertical toggle breakers (Night light, DND,
// Keep awake, Game mode) with live lamp indicators, a full-width motion
// latch below, and a 4-stop stepped Kelvin warmth meter.
Item {
    id: root

    property var panelHost: null
    readonly property bool nightOn: !!(panelHost && panelHost.nightOn)
    readonly property int nightTemp: panelHost ? Number(panelHost.nightTemp || 4000) : 4000
    readonly property bool dndOn: !!(panelHost && panelHost.dndOn)
    readonly property bool awakeOn: !!(panelHost && panelHost.awakeOn)
    readonly property bool gameOn: !!(panelHost && panelHost.gameOn)

    readonly property var breakers: [
        { key: "night", title: "Night",   sub: "filter", on: root.nightOn },
        { key: "dnd",   title: "Quiet",   sub: "dnd",    on: root.dndOn },
        { key: "awake", title: "Awake",   sub: "hold",   on: root.awakeOn },
        { key: "game",  title: "Game",    sub: "turbo",  on: root.gameOn }
    ]

    function toggleKey(k) {
        if (k === "night") {
            if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleNight === "function") Runtime.hostToggles.toggleNight();
            else if (Runtime.hostNightlight && typeof Runtime.hostNightlight.toggle === "function") Runtime.hostNightlight.toggle();
        } else if (k === "dnd") {
            if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleDnd === "function") Runtime.hostToggles.toggleDnd();
        } else if (k === "awake") {
            if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleCaffeine === "function") Runtime.hostToggles.toggleCaffeine();
        } else if (k === "game") {
            if (Runtime.hostToggles && typeof Runtime.hostToggles.toggleGame === "function") Runtime.hostToggles.toggleGame();
        }
    }

    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 12

        Row {
            width: parent.width
            spacing: 8
            Label {
                width: parent.width - 70
                anchors.verticalCenter: parent.verticalCenter
                voice: "display"; size: 22
                color: Pyro.bone
                text: "FOCUS"
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: 62
                horizontalAlignment: Text.AlignRight
                voice: "mono"; size: 11
                color: (root.nightOn || root.dndOn || root.awakeOn || root.gameOn) ? Pyro.core : Pyro.smoke
                text: ((root.nightOn ? 1 : 0) + (root.dndOn ? 1 : 0) + (root.awakeOn ? 1 : 0) + (root.gameOn ? 1 : 0)) + "/4 on"
            }
        }

        // 2x2 Industrial Breaker Switch Bank with unified gliding hover frame
        Item {
            id: brkGrid
            width: parent.width
            height: 112 * 2 + 10
            readonly property real cellW: Math.floor((width - 10) / 2)
            property int hovIdx: -1
            property real hovX: 0
            property real hovY: 0
            onHovIdxChanged: {
                if (hovIdx >= 0) {
                    hovX = (hovIdx % 2) * (cellW + 10);
                    hovY = Math.floor(hovIdx / 2) * (112 + 10);
                }
            }
            Behavior on hovX { enabled: !Settings.motionReduced; NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.08 } }
            Behavior on hovY { enabled: !Settings.motionReduced; NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.08 } }

            Chamfer {
                visible: brkGrid.hovIdx >= 0
                x: Math.round(brkGrid.hovX) - 2
                y: Math.round(brkGrid.hovY) - 2
                width: brkGrid.cellW + 4; height: 116
                cut: 8; fill: "transparent"; strokeColor: Pyro.flame; strokeW: 2
                z: 0
            }

            Grid {
                width: parent.width
                columns: 2
                rowSpacing: 10
                columnSpacing: 10
                z: 1

                Repeater {
                    model: root.breakers
                    delegate: Item {
                        id: brk
                        required property var modelData
                        required property int index
                        readonly property bool energized: !!modelData.on
                        width: brkGrid.cellW
                        height: 112

                        Chamfer {
                            x: 4; y: 4; width: parent.width; height: parent.height
                            cut: 7; fill: Pyro.ink; strokeW: 0
                        }
                        Chamfer {
                            anchors.fill: parent
                            cut: 7
                            fill: brk.energized ? Pyro.char2 : Pyro.char0
                            strokeColor: Pyro.ink; strokeW: 2
                        }

                        // Top indicator lamp & short engraved label
                        Row {
                            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                            spacing: 6
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10; height: 10
                                color: brk.energized ? Pyro.core : Pyro.char1
                                border.width: 2; border.color: Pyro.ink
                            }
                            Label {
                                voice: "label"; size: 13
                                color: brk.energized ? Pyro.bone : Pyro.ash
                                text: brk.modelData.title
                            }
                        }

                        // Vertical mechanical breaker slot + sliding handle
                        Item {
                            anchors {
                                left: parent.left; leftMargin: 12
                                bottom: parent.bottom; bottomMargin: 12
                            }
                            width: 44; height: 58

                            Rectangle {
                                anchors.fill: parent
                                color: Pyro.ink
                                border.width: 1; border.color: Pyro.char3
                            }

                            // Sliding physical toggle handle (UP = ON, DOWN = OFF)
                            Item {
                                x: 3
                                width: parent.width - 6
                                height: 26
                                y: brk.energized ? 3 : 29

                                Behavior on y {
                                    enabled: !Settings.motionReduced
                                    NumberAnimation { duration: 145; easing.type: Easing.OutBack; easing.overshoot: 1.18 }
                                }

                                Chamfer {
                                    anchors.fill: parent; cut: 3
                                    fill: brk.energized ? Pyro.ember : Pyro.char3
                                    strokeColor: Pyro.ink; strokeW: 1
                                }
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width - 10; height: 3
                                    color: brk.energized ? Pyro.hot : Pyro.smoke
                                }
                            }
                        }

                        // Right status stamp
                        Column {
                            anchors {
                                right: parent.right; rightMargin: 12
                                bottom: parent.bottom; bottomMargin: 16
                            }
                            spacing: 2
                            Label {
                                anchors.right: parent.right
                                voice: "mono"; size: 12
                                color: brk.energized ? Pyro.core : Pyro.smoke
                                text: brk.energized ? "on" : "off"
                            }
                            Label {
                                anchors.right: parent.right
                                voice: "mono"; size: 9
                                color: Pyro.ash
                                text: brk.modelData.sub
                            }
                        }

                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                            onHoveredChanged: {
                                if (hovered) brkGrid.hovIdx = brk.index;
                                else if (brkGrid.hovIdx === brk.index) brkGrid.hovIdx = -1;
                            }
                        }
                        TapHandler { onTapped: root.toggleKey(brk.modelData.key) }
                    }
                }
            }
        }

        // Full-width Reduce Motion latch
        Item {
            width: parent.width; height: 42
            Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 5; fill: Pyro.ink; strokeW: 0 }
            Chamfer {
                anchors.fill: parent; cut: 5
                fill: Settings.reducedMotion ? Pyro.ember : (mHov.hovered ? Pyro.char2 : Pyro.char0)
                strokeColor: Pyro.ink; strokeW: 2
            }
            Row {
                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 52
                    voice: "label"; size: 12
                    color: Settings.reducedMotion ? Pyro.bone : Pyro.bone2
                    text: "Reduce motion"
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44; height: 22
                    color: Pyro.ink
                    Rectangle {
                        y: 3
                        width: 18; height: 16
                        x: Settings.reducedMotion ? 23 : 3
                        color: Settings.reducedMotion ? Pyro.core : Pyro.char3
                        Behavior on x {
                            enabled: !Settings.motionReduced
                            NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }
            HoverHandler { id: mHov; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: Settings.set("reducedMotion", !Settings.reducedMotion) }
        }

        // Stepped Kelvin Warmth Meter (shown when host Nightlight service exists)
        Column {
            visible: !!Runtime.hostNightlight
            width: parent.width
            spacing: 7

            Row {
                width: parent.width
                Label {
                    width: parent.width - 56
                    voice: "mono"; size: 11; color: Pyro.ash
                    text: "lamp warmth"
                }
                Label {
                    width: 56; horizontalAlignment: Text.AlignRight
                    voice: "mono"; size: 11; color: Pyro.flame
                    text: (Math.round(root.nightTemp / 100) / 10) + "K"
                }
            }

            Item {
                id: kelvinBar
                width: parent.width; height: 48
                readonly property var stops: [3200, 4000, 4800, 5600]
                readonly property int selIdx: {
                    var best = 0;
                    var bestD = 99999;
                    for (var i = 0; i < stops.length; i++) {
                        var d = Math.abs(root.nightTemp - stops[i]);
                        if (d < bestD) { bestD = d; best = i; }
                    }
                    return best;
                }

                Chamfer { x: 3; y: 3; width: parent.width; height: parent.height; cut: 6; fill: Pyro.ink; strokeW: 0 }
                Chamfer { anchors.fill: parent; cut: 6; fill: Pyro.char0; strokeColor: Pyro.ink; strokeW: 2 }

                // Gliding pointer frame
                Item {
                    readonly property real slotW: (kelvinBar.width - 12) / 4
                    y: 5
                    width: slotW - 4
                    height: kelvinBar.height - 10
                    x: 8 + kelvinBar.selIdx * slotW

                    Behavior on x {
                        enabled: !Settings.motionReduced
                        NumberAnimation { duration: 150; easing.type: Easing.OutBack; easing.overshoot: 1.08 }
                    }

                    Chamfer { anchors.fill: parent; cut: 4; fill: Pyro.ink; strokeColor: Pyro.bone; strokeW: 2 }
                }

                Row {
                    anchors { fill: parent; margins: 6 }
                    Repeater {
                        model: kelvinBar.stops
                        delegate: Item {
                            id: kStop
                            required property int modelData
                            required property int index
                            readonly property color bandCol: index === 0 ? Pyro.ember
                                : (index === 1 ? Pyro.flame : (index === 2 ? Pyro.core : Pyro.bone))
                            width: (kelvinBar.width - 12) / 4
                            height: kelvinBar.height - 12

                            Column {
                                anchors.centerIn: parent
                                spacing: 3
                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 24; height: 8
                                    color: kStop.bandCol
                                    border.width: 1; border.color: Pyro.ink
                                }
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    voice: "mono"; size: 10
                                    color: kelvinBar.selIdx === kStop.index ? Pyro.hot : Pyro.ash
                                    text: (Math.round(kStop.modelData / 100) / 10) + "K"
                                }
                            }

                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                            TapHandler {
                                onTapped: if (Runtime.hostNightlight && typeof Runtime.hostNightlight.setTemperature === "function")
                                    Runtime.hostNightlight.setTemperature(kStop.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
