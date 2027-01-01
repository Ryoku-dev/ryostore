/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../theme"
import "../../primitives"

// PS2 bottom demolition console docked inside CityStrip.
// Built strictly from the three Pyromaniac materials: low-poly CharMesh deck,
// chamfered BoneSlab buttons with hard ink shadows, and stepped pixel icons.
Item {
    id: dock

    property string activeTool: "poke"
    property int damagePct: 0
    property int activeFires: 0
    property int activeCraters: 0

    signal toolSelected(string toolId)
    signal quakeRequested()
    signal resetRequested()

    implicitHeight: 126

    readonly property var tools: [
        { id: "poke",   label: "Poke",   hint: "Click city",      action: false },
        { id: "fire",   label: "Fire",   hint: "Drag to burn",    action: false },
        { id: "bomb",   label: "Bomb",   hint: "Click to blast",  action: false },
        { id: "bolt",   label: "Bolt",   hint: "Drop lightning",  action: false },
        { id: "meteor", label: "Meteor", hint: "Aim fireball",    action: false },
        { id: "wreck",  label: "Wreck",  hint: "Send car bomb",   action: false },
        { id: "quake",  label: "Quake",  hint: "Shake the block", action: true  },
        { id: "reset",  label: "Reset",  hint: "Rebuild block",   action: true  }
    ]

    readonly property var _activeMeta: {
        for (var i = 0; i < tools.length; i++) {
            if (tools[i].id === activeTool) return tools[i];
        }
        return tools[0];
    }

    readonly property int _activeIdx: {
        for (var i = 0; i < tools.length; i++) {
            if (tools[i].id === activeTool) return i;
        }
        return 0;
    }

    readonly property int _gridLeft: 8
    readonly property int _gridTop: 32
    readonly property int _gapX: 6
    readonly property int _gapY: 7
    readonly property int _cellW: Math.max(44, Math.floor((width - _gridLeft * 2 - _gapX * 3 - 2) / 4))
    readonly property int _gridW: _cellW * 4 + _gapX * 3
    readonly property int _cellH: 39

    property string _flashId: ""
    Timer {
        id: flashTimer
        interval: 180
        repeat: false
        onTriggered: dock._flashId = ""
    }

    // ── 1. Low-poly CharMesh housing lit from the armed button ────────
    CharMesh {
        anchors.fill: parent
        cellSize: 34
        seed: 11.4
        heat: dock.activeTool !== "poke" || dock._flashId !== "" ? 0.85 : 0.14
        lightAt: Qt.point(
            dock._gridLeft + (dock._activeIdx % 4) * (dock._cellW + dock._gapX) + dock._cellW * 0.5,
            dock._gridTop + Math.floor(dock._activeIdx / 4) * (dock._cellH + dock._gapY) + dock._cellH * 0.5
        )
        lightReach: Math.max(width, height) * 0.85
    }

    // Hard 3 px ink divider separating the street above from the console
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: Pyro.stroke
        color: Pyro.ink
        z: 6
    }

    // ── 2. Recessed telemetry strip (aligned exactly to the 4-col grid) ──
    Rectangle {
        id: telemetry
        x: dock._gridLeft
        y: 7
        width: dock._gridW
        height: 20
        color: Pyro.char0
        border.color: Pyro.ink
        border.width: 2

        // Armed indicator pixel square
        Rectangle {
            id: armedDot
            x: 5
            y: Math.floor((parent.height - height) / 2)
            width: 6
            height: 6
            color: dock.activeTool !== "poke" ? Pyro.ember : Pyro.smoke
        }

        Label {
            x: armedDot.x + armedDot.width + 5
            y: Math.floor((parent.height - implicitHeight) / 2)
            width: Math.max(20, dmgCluster.x - x - 4)
            voice: "mono"
            size: 11
            color: dock.activeTool !== "poke" ? Pyro.flame : Pyro.bone2
            text: dock.width < 270
                ? dock._activeMeta.hint
                : (dock._activeMeta.label + " · " + dock._activeMeta.hint)
        }

        Row {
            id: dmgCluster
            x: parent.width - width - 5
            y: Math.floor((parent.height - height) / 2)
            spacing: 4

            // 5 stepped pixel damage pips ramping up the fire spectrum
            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Repeater {
                    model: 5
                    delegate: Rectangle {
                        required property int index
                        readonly property int threshold: (index + 1) * 20
                        readonly property bool lit: dock.damagePct >= threshold - 10
                        width: 4
                        height: 8
                        color: !lit ? Pyro.char2
                            : (index === 0 ? Pyro.blood
                            : (index === 1 ? Pyro.ember
                            : (index === 2 ? Pyro.flame
                            : (index === 3 ? Pyro.core : Pyro.hot))))
                    }
                }
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                voice: "mono"
                size: 11
                color: dock.damagePct >= 60 ? Pyro.ember
                    : (dock.damagePct >= 20 ? Pyro.flame : Pyro.ash)
                text: (dock.damagePct < 10 ? "0" : "") + dock.damagePct + "%"
            }
        }
    }

    // ── 3. 2x4 Tactile chamfered BoneSlab tool deck ───────────────────
    Item {
        id: gridArea
        anchors {
            left: parent.left
            right: parent.right
            top: telemetry.bottom
            topMargin: 5
            leftMargin: dock._gridLeft
            rightMargin: dock._gridLeft
            bottom: parent.bottom
            bottomMargin: 8
        }

        Repeater {
            model: dock.tools
            delegate: Item {
                id: cell
                required property var modelData
                required property int index

                readonly property int col: index % 4
                readonly property int row: Math.floor(index / 4)
                readonly property bool isArmed: !modelData.action && dock.activeTool === modelData.id
                readonly property bool isFlashing: modelData.action && dock._flashId === modelData.id
                readonly property bool isResetIdle: modelData.id === "reset" && dock.damagePct === 0 && !isFlashing

                x: col * (dock._cellW + dock._gapX)
                y: row * (dock._cellH + dock._gapY)
                width: dock._cellW
                height: dock._cellH

                BoneSlab {
                    id: slab
                    anchors.fill: parent
                    small: true
                    selected: cell.isArmed || cell.isFlashing
                    hovered: btnMouse.containsMouse
                    pressed: btnMouse.pressed
                    fill: selected ? Pyro.ember
                        : (cell.isResetIdle ? Pyro.char2 : Pyro.bone)

                    // Hand-authored crisp 9x7 pixel-art tool icon (exact integer 2x = 18x14, dead-centered)
                    Canvas {
                        id: iconCanvas
                        x: Math.floor((parent.width - 18) / 2)
                        y: 6
                        width: 9
                        height: 7
                        scale: 2
                        transformOrigin: Item.TopLeft
                        smooth: false
                        antialiasing: false
                        renderTarget: Canvas.Image
                        renderStrategy: Canvas.Immediate

                        readonly property color fg: slab.selected ? Pyro.bone
                            : (cell.isResetIdle ? Pyro.smoke : Pyro.ink)
                        readonly property color hi: slab.selected ? Pyro.hot
                            : (cell.isResetIdle ? Pyro.ash : Pyro.ember)
                        readonly property color hi2: slab.selected ? Pyro.core
                            : (cell.isResetIdle ? Pyro.smoke : Pyro.flame)

                        onFgChanged: requestPaint()
                        onHiChanged: requestPaint()
                        Component.onCompleted: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.imageSmoothingEnabled = false;
                            ctx.clearRect(0, 0, 9, 7);

                            function px(x, y, c) {
                                ctx.fillStyle = c;
                                ctx.fillRect(x, y, 1, 1);
                            }
                            function drawRows(rows, map) {
                                for (var ry = 0; ry < rows.length; ry++) {
                                    var r = rows[ry];
                                    for (var rx = 0; rx < r.length; rx++) {
                                        var ch = r.charAt(rx);
                                        if (map[ch]) px(rx, ry, map[ch]);
                                    }
                                }
                            }

                            var m = { "#": fg, "!": hi, "*": hi2 };
                            var tid = cell.modelData.id;
                            if (tid === "poke") {
                                drawRows([
                                    "..#......",
                                    "..##.....",
                                    "..###....",
                                    "..####...",
                                    "..#####..",
                                    "..##.#...",
                                    ".....#..."
                                ], m);
                            } else if (tid === "fire") {
                                // Pure asymmetric multi-tongue flame (no cauldron cup base)
                                drawRows([
                                    "....!....",
                                    "...!!....",
                                    "..!*!!...",
                                    ".!!**!!..",
                                    ".!*##*!..",
                                    "..!**!!..",
                                    "...!!!..."
                                ], m);
                            } else if (tid === "bomb") {
                                drawRows([
                                    ".....!*!.",
                                    "....#....",
                                    "..#####..",
                                    ".###*###.",
                                    ".#######.",
                                    ".#######.",
                                    "..#####.."
                                ], m);
                            } else if (tid === "bolt") {
                                // Dead-center bold lightning wedge
                                drawRows([
                                    "....###..",
                                    "...###...",
                                    "..###....",
                                    ".######!.",
                                    "....###..",
                                    "...##!...",
                                    "..#!....."
                                ], m);
                            } else if (tid === "meteor") {
                                // Small rocky core bottom-left + long wide diagonal comet tail
                                drawRows([
                                    ".....!*!*",
                                    "....!*!*.",
                                    "...!*!!..",
                                    "..##!*...",
                                    ".####....",
                                    ".####....",
                                    "..##....."
                                ], m);
                            } else if (tid === "wreck") {
                                // Crushed smoking car with tall front-hood blaze (unmistakable wreck!)
                                drawRows([
                                    "..!......",
                                    ".!*!.....",
                                    ".!**!###.",
                                    "!!*!#####",
                                    "#########",
                                    ".##...##.",
                                    "........."
                                ], m);
                            } else if (tid === "quake") {
                                // Two sheared building/ground halves split by a jagged zig-zag fault!
                                drawRows([
                                    "###!.###.",
                                    "###.!###.",
                                    "##!.####.",
                                    "###.!###.",
                                    "##!.####.",
                                    "###.!###.",
                                    "##...###."
                                ], m);
                            } else if (tid === "reset") {
                                drawRows([
                                    "..#####..",
                                    ".##...##.",
                                    ".#.....##",
                                    ".#....###",
                                    ".##......",
                                    "..#####..",
                                    "........."
                                ], m);
                            }
                        }
                    }

                    Label {
                        x: Math.floor((parent.width - implicitWidth) / 2)
                        y: parent.height - implicitHeight - 4
                        voice: "mono"
                        size: 11
                        color: slab.selected ? Pyro.bone
                            : (cell.isResetIdle ? Pyro.ash : Pyro.ink)
                        text: cell.modelData.label
                    }
                }

                MouseArea {
                    id: btnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (cell.modelData.id === "quake") {
                            dock._flashId = "quake";
                            flashTimer.restart();
                            dock.quakeRequested();
                        } else if (cell.modelData.id === "reset") {
                            dock._flashId = "reset";
                            flashTimer.restart();
                            dock.resetRequested();
                        } else {
                            // Clicking an already-armed destructive tool disarms back to Poke
                            var next = (dock.activeTool === cell.modelData.id && cell.modelData.id !== "poke")
                                ? "poke" : cell.modelData.id;
                            dock.toolSelected(next);
                        }
                    }
                }
            }
        }
    }
}
