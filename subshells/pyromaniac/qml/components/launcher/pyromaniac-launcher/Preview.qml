/* SPDX-License-Identifier: GPL-3.0-only */
pragma ComponentBehavior: Bound
import QtQuick
import "../../../theme"
import "../../../primitives"

// Visual-only Hub preview for Pyromaniac Launcher (720x250, zero processes).
Item {
    id: preview

    implicitWidth: 720
    implicitHeight: 250
    clip: true

    property var settings: null
    signal editRequested(string key, var value)

    CharMesh {
        anchors.fill: parent
        cellSize: 42
        seed: 5.5
        lightAt: Qt.point(195, 130)
        lightReach: 420
        heat: 0.7
    }

    // Stylised static cigarette silhouette entering from left
    Item {
        x: -10; y: 120; width: 205; height: 26
        rotation: -3
        // Hard ink shadow
        Rectangle { x: 4; y: 5; width: 196; height: 20; color: Pyro.ink }
        // Cork-speckled filter
        Rectangle { x: 0; y: 2; width: 56; height: 18; color: Pyro.ash; border.width: 3; border.color: Pyro.ink }
        Rectangle { x: 8; y: 6; width: 10; height: 4; color: Pyro.bone2 }
        Rectangle { x: 26; y: 12; width: 12; height: 4; color: Pyro.smoke }
        Rectangle { x: 38; y: 5; width: 8; height: 4; color: Pyro.bone2 }
        // Blood + ink band
        Rectangle { x: 54; y: 2; width: 7; height: 18; color: Pyro.blood; border.width: 2; border.color: Pyro.ink }
        Rectangle { x: 60; y: 2; width: 3; height: 18; color: Pyro.ink }
        // Paper tube + charred coal collar
        Rectangle { x: 62; y: 2; width: 116; height: 18; color: Pyro.bone; border.width: 3; border.color: Pyro.ink }
        Rectangle { x: 175; y: 2; width: 7; height: 18; color: Pyro.coal; border.width: 2; border.color: Pyro.ink }
        // Lit ember tip + ash cap
        Rectangle { x: 181; y: 3; width: 10; height: 16; color: Pyro.ember; border.width: 2; border.color: Pyro.ink }
        Rectangle { x: 186; y: 5; width: 6; height: 12; color: Pyro.core }
        Rectangle { x: 190; y: 7; width: 3; height: 8; color: Pyro.hot }
        Rectangle { x: 192; y: 5; width: 6; height: 12; color: Pyro.ash; border.width: 2; border.color: Pyro.ink }
        // Static pixel smoke puffs
        Rectangle { x: 196; y: -14; width: 8; height: 8; color: Pyro.bone2; border.width: 2; border.color: Pyro.ink }
        Rectangle { x: 206; y: -30; width: 10; height: 10; color: Pyro.ash; border.width: 2; border.color: Pyro.ink }
        Rectangle { x: 198; y: -48; width: 12; height: 12; color: Pyro.smoke; border.width: 2; border.color: Pyro.ink }
    }

    // Static faceted cloud panel slice with 4 sample bone tiles
    CloudPanel {
        x: 230; y: 18; width: 470; height: 214
        seed: 4
        lobes: 6
        depth: 16
        breathing: false
        lightAt: Qt.point(-35, 112)
        heat: 0.65
        shadow: 7

        Label {
            id: pTitle
            x: 24; y: 14
            voice: "display"
            size: 32
            color: Pyro.bone
            text: "Apps"

            Rectangle {
                x: pTitle.contentWidth + 6
                y: 6
                width: 14
                height: 22
                color: Pyro.ember
            }
        }

        Label {
            anchors { left: pTitle.left; top: pTitle.bottom }
            voice: "mono"
            size: 11
            color: Pyro.ash
            text: "128 apps   \u2190\u2191\u2192\u2193 move   \u21B5 light it"
        }

        Row {
            x: 24; y: 86
            spacing: 16

            Repeater {
                model: [
                    { name: "Terminal", glyph: ">_", sel: true },
                    { name: "Browser",  glyph: "WW", sel: false },
                    { name: "Editor",   glyph: "{}", sel: false },
                    { name: "Files",    glyph: "[]", sel: false }
                ]
                delegate: Item {
                    id: sampleTile
                    required property var modelData
                    required property int index
                    width: 92; height: 96

                    RetroFire {
                        visible: sampleTile.modelData.sel
                        running: false
                        time: 2.3
                        z: -1
                        x: -14; y: -14
                        width: parent.width + 28
                        height: parent.height + 28
                        mode: "frame"
                        edge: 14
                        pixel: 3
                        intensity: 1.0
                        seed: 0.37
                    }

                    BoneSlab {
                        id: sSlab
                        anchors.fill: parent
                        small: true
                        interactive: false
                        selected: sampleTile.modelData.sel

                        Rectangle {
                            x: 10; y: 10; width: 32; height: 32
                            color: sSlab.selected ? Pyro.bone : Pyro.char0
                            border.width: 2; border.color: Pyro.ink

                            Label {
                                anchors.centerIn: parent
                                voice: "mono"
                                size: 13
                                color: sSlab.selected ? Pyro.ember : Pyro.core
                                text: sampleTile.modelData.glyph
                            }
                        }

                        Label {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 10 }
                            voice: "label"
                            size: 12
                            color: sSlab.textColor
                            text: sampleTile.modelData.name
                        }
                    }
                }
            }
        }
    }
}
