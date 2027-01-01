/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "../../../theme"
import "../../../primitives"

// Visual-only Hub preview for Pyromaniac PS2 Cartridge-Console Dock (720x250).
Item {
    id: preview

    implicitWidth: 720
    implicitHeight: 250
    clip: true

    property var settings: null
    signal editRequested(string key, var value)

    CharMesh {
        anchors.fill: parent
        cellSize: 44
        seed: 9.2
        lightAt: Qt.point(335, 165)
        lightReach: 440
        heat: 0.72
    }

    // Centered riveted PS2 cartridge-console deck (432x67)
    Item {
        id: deck
        anchors.horizontalCenter: parent.horizontalCenter
        y: 120
        width: 432
        height: 67

        // Tooltip centered squarely above active KT cartridge (slot index 1)
        Item {
            x: 70 + 1 * 54 + 23 - Math.round(width * 0.5)
            y: -44
            width: Math.max(72, tipTxt.implicitWidth + 20)
            height: 24
            z: 8
            Chamfer { x: 4; y: 4; width: parent.width; height: parent.height; cut: 4; fill: Pyro.ink; strokeW: 0 }
            Chamfer { anchors.fill: parent; cut: 4; fill: Pyro.ember; strokeColor: Pyro.ink; strokeW: 3 }
            Label { id: tipTxt; anchors.centerIn: parent; voice: "mono"; size: 11; color: Pyro.bone; text: "Kitty · 2" }
        }

        // Solid hard 6 px ink offset plinth shadow
        Chamfer { x: 6; y: 6; width: parent.width; height: parent.height; cut: 10; fill: Pyro.ink; strokeW: 0 }
        Chamfer { anchors.fill: parent; cut: 10; fill: Pyro.char1; strokeColor: Pyro.ink; strokeW: 3 }

        // Flat-shaded low-poly facets lit by the active cartridge flame
        Item {
            anchors.fill: parent
            anchors.margins: 4
            readonly property int cols: 14
            Repeater {
                model: parent.cols
                delegate: Item {
                    id: cf
                    required property int index
                    readonly property real dist: Math.abs((index * 30 + 15) - 147)
                    readonly property real heat: Math.max(0, 1 - dist / 170)
                    readonly property bool alt: (index & 1) === 0
                    x: Math.round(index * (parent.width / 14))
                    width: Math.ceil(parent.width / 14) + 1
                    height: parent.height
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.GeometryRenderer
                        antialiasing: false
                        ShapePath {
                            fillColor: cf.heat > 0.72 ? Pyro.char3 : (cf.heat > 0.38 ? Pyro.char2 : (cf.alt ? Pyro.char1 : Pyro.char0))
                            strokeColor: Pyro.ink; strokeWidth: 1
                            startX: 0; startY: 0
                            PathLine { x: cf.width; y: 0 }
                            PathLine { x: cf.alt ? cf.width : 0; y: cf.height }
                            PathLine { x: 0; y: 0 }
                        }
                        ShapePath {
                            fillColor: cf.heat > 0.62 ? Pyro.char2 : (cf.alt ? Pyro.char0 : Pyro.char1)
                            strokeColor: Pyro.ink; strokeWidth: 1
                            startX: cf.alt ? 0 : cf.width; startY: 0
                            PathLine { x: cf.width; y: cf.height }
                            PathLine { x: 0; y: cf.height }
                            PathLine { x: cf.alt ? 0 : cf.width; y: 0 }
                        }
                    }
                }
            }
        }

        Chamfer { anchors.fill: parent; cut: 10; fill: "transparent"; strokeColor: Pyro.ink; strokeW: 3; z: 2 }
        Rectangle { x: 9; y: 6; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: 9; y: parent.height - 9; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: parent.width - 12; y: 6; width: 3; height: 3; color: Pyro.ash; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { x: parent.width - 12; y: parent.height - 9; width: 3; height: 3; color: Pyro.smoke; border.color: Pyro.ink; border.width: 1; z: 3 }
        Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 16; rightMargin: 16; topMargin: 3 } height: 2; color: Pyro.char3; z: 3 }

        // Left matchbook strike-bay launcher trigger
        BoneSlab {
            x: 10; y: 9; width: 46; height: 46; small: true; interactive: false; fill: Pyro.char2; z: 4
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 5; rightMargin: 5; bottomMargin: 4 }
                height: 5; color: Pyro.coal; border.color: Pyro.ink; border.width: 1
                Row {
                    anchors.centerIn: parent; spacing: 3
                    Repeater { model: 5; Rectangle { width: 3; height: 2; color: Pyro.blood } }
                }
            }
            Item {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 7 }
                width: 20; height: 22
                Rectangle { x: 3; y: 13; width: 10; height: 3; color: Pyro.bone2; rotation: -42; border.color: Pyro.ink; border.width: 1 }
                Rectangle { x: 10; y: 4; width: 7; height: 7; color: Pyro.blood; border.color: Pyro.ink; border.width: 1 }
                Rectangle { x: 12; y: 6; width: 3; height: 3; color: Pyro.ember }
            }
        }

        // Recessed burn-bay well behind cartridges
        Rectangle { x: 64; y: 6; width: 274; height: 54; color: Pyro.char0; border.color: Pyro.ink; border.width: 2; z: 3 }

        // Cartridge app rack
        Row {
            x: 70; y: 9; spacing: 8; z: 5
            Repeater {
                model: [
                    { glyph: ">_", active: false, run: true,  pin: true, cnt: 1 },
                    { glyph: "KT", active: true,  run: true,  pin: true, cnt: 2 },
                    { glyph: "WW", active: false, run: true,  pin: true, cnt: 1 },
                    { glyph: "{}", active: false, run: false, pin: true, cnt: 0 },
                    { glyph: "[]", active: false, run: true,  pin: false, cnt: 1 }
                ]
                delegate: Item {
                    id: sItem
                    required property var modelData
                    required property int index
                    width: 46; height: 46

                    BoneSlab {
                        anchors.fill: parent
                        small: true
                        interactive: false
                        selected: sItem.modelData.active
                        fill: sItem.modelData.active ? Pyro.ember : (sItem.modelData.run ? Pyro.bone : Pyro.bone2)

                        Rectangle {
                            visible: sItem.modelData.active
                            anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 6; rightMargin: 6; topMargin: 3 }
                            height: 2; color: Pyro.core
                        }
                        Rectangle {
                            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 5 }
                            width: 30; height: 28
                            color: sItem.modelData.active ? Pyro.bone : Pyro.char0
                            border.color: Pyro.ink; border.width: 2
                            Label {
                                anchors.centerIn: parent
                                voice: "mono"; size: 11
                                color: sItem.modelData.active ? Pyro.ember : Pyro.core
                                text: sItem.modelData.glyph
                            }
                        }
                        Rectangle {
                            visible: sItem.modelData.pin && !sItem.modelData.active
                            x: parent.width - 8; y: 4; width: 4; height: 4; rotation: 45
                            color: Pyro.ash; border.color: Pyro.ink; border.width: 1
                        }
                        Row {
                            visible: sItem.modelData.run
                            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 3 }
                            spacing: 2
                            Repeater {
                                model: sItem.modelData.cnt
                                Rectangle { width: sItem.modelData.cnt === 1 ? 12 : 4; height: 3; color: sItem.modelData.active ? Pyro.core : Pyro.ember; border.color: Pyro.ink; border.width: 1 }
                            }
                        }
                    }

                    RetroFire {
                        visible: sItem.modelData.active
                        running: false
                        time: 2.1
                        z: 4
                        x: Math.round((parent.width - width) * 0.5)
                        y: -16
                        width: 24; height: 18
                        pixel: 2
                        intensity: 1.1
                        spread: 0.44
                        seed: 0.57
                    }
                }
            }
        }

        // Right wing: WS/window readout bezel + Overview 4-slab button
        Rectangle {
            x: 346; y: 9; width: 34; height: 46; color: Pyro.char0; border.color: Pyro.ink; border.width: 2; z: 4
            Column {
                anchors.centerIn: parent; spacing: 2
                Label { anchors.horizontalCenter: parent.horizontalCenter; voice: "mono"; size: 11; color: Pyro.flame; text: "W4" }
                Rectangle { width: 18; height: 2; color: Pyro.char3; anchors.horizontalCenter: parent.horizontalCenter }
                Label { anchors.horizontalCenter: parent.horizontalCenter; voice: "mono"; size: 9; color: Pyro.bone2; text: "05" }
            }
        }
        BoneSlab {
            x: 386; y: 9; width: 36; height: 46; small: true; interactive: false; fill: Pyro.char2; z: 4
            Grid {
                anchors.centerIn: parent; columns: 2; spacing: 2
                Repeater {
                    model: 4
                    Rectangle { width: 6; height: 6; color: Pyro.ash; border.color: Pyro.ink; border.width: 1 }
                }
            }
        }
    }
}
