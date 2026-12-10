import QtQuick
import "../dockparts/lib/shapes.js" as Shapes

// Five workspaces in one of the active style's three models: the second is the
// current one, the first and fourth have windows, the others are empty.
Item {
    id: root

    property var look
    property string model: "a"    // a | b | c

    readonly property color ink: root.look.text
    readonly property color dim: root.look.alpha(root.look.muted, 0.55)

    function occupied(i) { return i === 0 || i === 3; }

    Item {
        width: 220
        height: 68
        anchors.centerIn: parent

        Repeater {
            model: 5

            Item {
                id: slot
                required property int index
                readonly property bool on: index === 1
                readonly property bool used: root.occupied(index)

                x: 28 + index * 41
                y: 34

                Loader {
                    sourceComponent: root.look.galdr ? galdr : root.look.ink ? ink : brutal
                }

                // ── Oriental Brutalismo: kanji numbers ──────────────────
                Component {
                    id: brutal
                    Item {
                        // a: red plate
                        Rectangle {
                            visible: root.model === "a" && slot.on
                            x: -18; y: -18; width: 36; height: 36
                            color: root.look.accent
                        }
                        Rectangle {
                            visible: root.model === "a" && slot.on
                            x: -18; y: 21; width: 36; height: 3
                            color: root.look.accentText
                        }
                        Rectangle {
                            visible: root.model === "a" && !slot.on && slot.used
                            x: -4; y: 16; width: 8; height: 3
                            color: root.look.accent
                        }
                        // b: stamped seal
                        Rectangle {
                            visible: root.model === "b" && slot.on
                            x: -20; y: -20; width: 40; height: 40
                            rotation: -8
                            color: root.look.alpha(root.look.accent, 0.18)
                            border.width: 3
                            border.color: root.look.accent
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: 6
                                color: "transparent"
                                border.width: 1
                                border.color: root.look.accent
                            }
                        }
                        // c: type only
                        Rectangle {
                            visible: root.model === "c" && slot.on
                            x: -20; y: -27; width: 40; height: 4
                            color: root.look.accent
                        }
                        Text {
                            visible: root.model === "c" && slot.on
                            x: -width / 2; y: 15
                            text: "02"
                            color: root.look.accentText
                            font.family: root.look.mono
                            font.pixelSize: 9
                            font.letterSpacing: 1
                        }
                        Text {
                            x: -width / 2
                            y: -height / 2 - (root.model === "c" && slot.on ? 2 : 0)
                            text: "一二三四五".charAt(slot.index)
                            color: slot.on ? (root.model === "a" ? root.look.accentInk : root.look.accentText)
                                : slot.used ? root.ink : root.dim
                            font.family: root.look.serif
                            font.weight: Font.Bold
                            font.pixelSize: root.model === "c" && slot.on ? 24 : 18
                        }
                    }
                }

                // ── Galdr: runes and crystals ───────────────────────────
                Component {
                    id: galdr
                    Item {
                        // a: runes on plates
                        Plate {
                            visible: root.model === "a" && slot.on
                            x: -17; y: -16; width: 34; height: 32
                            look: root.look
                            facet: 7
                            fill: root.look.accent
                        }
                        Rectangle {
                            visible: root.model === "a" && !slot.on && slot.used
                            x: -7; y: 15; width: 14; height: 2
                            color: root.look.accent
                        }
                        // c: rune sight, brackets over a tick ruler
                        Poly {
                            visible: root.model === "c" && slot.on
                            x: -18; y: -23; width: 36; height: 40
                            d: "M0 9 L0 0 L9 0 M27 0 L36 0 L36 9 M36 31 L36 40 L27 40 M9 40 L0 40 L0 31"
                            stroke: root.look.accent
                            line: 2
                        }
                        Rectangle {
                            visible: root.model === "c"
                            x: -1; y: slot.on ? 20 : 18; width: 2; height: slot.on ? 7 : 5
                            color: slot.on ? root.look.accent : slot.used ? root.ink : root.dim
                        }
                        Repeater {
                            model: root.model === "c" ? 4 : 0
                            Rectangle {
                                required property int index
                                x: -16 + index * 10.25; y: 25; width: 2; height: 2
                                color: root.dim
                            }
                        }
                        Text {
                            visible: root.model !== "b"
                            x: -width / 2
                            y: -height / 2 - (root.model === "c" ? 3 : 0)
                            text: "ᚠᚢᚦᚨᚱ".charAt(slot.index)
                            color: slot.on ? (root.model === "a" ? root.look.controlInk : root.look.accentText)
                                : slot.used ? root.ink : root.dim
                            font.family: root.look.runes
                            font.pixelSize: root.model === "c" && slot.on ? 22 : 16
                        }
                        // b: crystals
                        Poly {
                            visible: root.model === "b" && !slot.on && slot.used
                            x: -10; y: -15; width: 20; height: 30
                            d: "M10 1 L19 10 L16 23 L10 29 L4 23 L1 10 Z"
                            stroke: root.ink
                            line: 1.8
                        }
                        Poly {
                            visible: root.model === "b" && !slot.on && slot.used
                            x: -10; y: -15; width: 20; height: 30
                            d: "M1 10 L10 12 L19 10 M10 1 L10 12 L10 29"
                            stroke: root.dim
                            line: 1
                        }
                        Poly {
                            visible: root.model === "b" && slot.on
                            x: -15; y: -22; width: 30; height: 44
                            d: "M15 0 L30 14 L25 36 L15 44 L5 36 L0 14 Z"
                            fill: root.look.accent
                        }
                        Poly {
                            visible: root.model === "b" && slot.on
                            x: -15; y: -22; width: 30; height: 44
                            d: "M0 14 L15 17 L30 14 M15 0 L15 17 L18 44 M15 17 L25 36"
                            stroke: root.look.surface
                            line: 1.2
                        }
                        Poly {
                            visible: root.model === "b" && !slot.used && !slot.on
                            x: -6; y: -8; width: 12; height: 16
                            d: "M6 1 L11 8 L6 15 L1 8 Z"
                            stroke: root.dim
                            line: 1.4
                        }
                        Rectangle {
                            visible: root.model === "b" && slot.index < 2
                            x: 20; y: -3; width: 2; height: 6
                            color: root.look.alpha(root.look.accent, 0.8)
                        }
                    }
                }

                // ── Shizuka: ink ────────────────────────────────────────
                Component {
                    id: ink
                    Item {
                        // a: drops
                        Poly {
                            visible: root.model === "a" && slot.on
                            d: Shapes.blob(0, 0, 25, 24, 41, 0.72, 0.34)
                            fill: root.look.alpha(root.ink, 0.16)
                        }
                        Poly {
                            visible: root.model === "a" && (slot.on || slot.used)
                            d: slot.on ? Shapes.blob(0, 0, 13, 12, 7, 0.74, 0.36)
                                : Shapes.blob(0, 0, 10, 10, 23 + slot.index, 0.72, 0.36)
                            fill: slot.on ? root.ink : root.look.alpha(root.ink, 0.72)
                        }
                        Repeater {
                            model: root.model === "a" && slot.on
                                ? [[13, -12, 3], [-14, 13, 2], [17, 7, 2], [-17, -7, 1.5]]
                                : root.model === "c" && slot.on ? [[17, -13, 2.5], [-18, 12, 2]]
                                : root.model === "a" && slot.used ? [[9, 8, 1.5]] : []
                            Rectangle {
                                required property var modelData
                                x: modelData[0] - width / 2; y: modelData[1] - height / 2
                                width: 2 * modelData[2]; height: width; radius: width / 2
                                color: root.ink
                            }
                        }
                        Poly {
                            visible: root.model === "a" && !slot.on && !slot.used
                            d: "M4.3 -4.3 A6 6 0 1 0 5.8 1.5"
                            stroke: root.dim
                            line: 1.5
                        }
                        // b: ensō circles
                        Poly {
                            visible: root.model === "b" && !slot.on && slot.used
                            d: slot.index === 0 ? "M5.7 -7 A9 9 0 1 0 8.9 1" : "M-5 7.5 A9 9 0 1 1 4 8"
                            stroke: root.look.alpha(root.ink, 0.72)
                            line: 2.6
                        }
                        Poly {
                            visible: root.model === "b" && slot.on
                            d: "M7.5 -10.7 A13 13 0 1 1 -2 -12.8"
                            stroke: root.ink
                            line: 4
                        }
                        Poly {
                            visible: root.model === "b" && slot.on
                            d: Shapes.blob(0, 1, 5.5, 5, 13, 0.74, 0.36)
                            fill: root.ink
                        }
                        Rectangle {
                            visible: root.model === "b" && !slot.on && !slot.used
                            x: -2.5; y: -2.5; width: 5; height: 5; radius: 2.5
                            color: root.dim
                        }
                        // c: brush numbers
                        Poly {
                            visible: root.model === "c" && slot.on
                            d: Shapes.blob(0, 0, 21, 19, 29, 0.74, 0.34)
                            fill: root.look.alpha(root.ink, 0.92)
                        }
                        Text {
                            visible: root.model === "c"
                            x: -width / 2; y: -height / 2
                            text: "一二三四五".charAt(slot.index)
                            color: slot.on ? root.look.surface : slot.used ? root.ink : root.dim
                            font.family: root.look.serif
                            font.weight: Font.Light
                            font.pixelSize: 18
                        }
                    }
                }
            }
        }
    }
}
