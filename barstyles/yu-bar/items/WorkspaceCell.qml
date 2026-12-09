import QtQuick
import QtQuick.Shapes
import "../parts"
import "../lib/draw.js" as Draw
import "../lib/workspaces.js" as Spaces

// One workspace in the style's model (a, b or c), on a 30 x 40 cell.
Item {
    id: root

    property var look
    property string model: "a"
    property var slot: ({ number: 1, name: "1", active: false, occupied: false, urgent: false })
    readonly property bool active: root.slot.active === true
    readonly property bool occupied: !root.active && (root.slot.occupied === true || root.slot.urgent === true)
    // the pointer rests on it (set by WorkspaceRow)
    property bool hovered: false
    property color dim: root.look.alpha(root.look.text, root.hovered ? 0.62 : root.look.ink ? 0.4 : 0.26)
    Behavior on dim { enabled: root.look.fadeMs > 0; ColorAnimation { duration: root.look.fadeMs } }
    readonly property color soft: root.look.alpha(root.look.text, 0.74)

    // 0 to 1 as the cell becomes the active one. Arriving, Brutalismo stamps
    // its mark down, Galdr grows a facet and runs a light across it, Shizuka
    // lets the ink bloom; leaving, Brutalismo cuts and Shizuka dissolves.
    property real on: root.active ? 1 : 0
    Behavior on on {
        enabled: root.visible && root.look.lively && (root.active || !root.look.brutal)
        NumberAnimation {
            duration: root.look.brutal ? 150 : root.look.moveMs + 40
            easing.type: root.look.brutal ? Easing.OutQuart : root.look.ink ? Easing.OutSine : Easing.OutCubic
        }
    }
    // the size of a mark that arrives small and grows (or, for ink leaving,
    // spreads a little as it fades)
    function grow(from) {
        return root.active ? from + (1 - from) * root.on : 1 + (root.look.ink ? 0.25 : 0) * (1 - root.on);
    }
    // the light that crosses Galdr's plate once
    property real glint: 1
    onActiveChanged: if (root.active && root.look.galdr && root.visible && root.look.lively) crossing.restart()
    NumberAnimation {
        id: crossing
        target: root; property: "glint"; from: 0; to: 1
        duration: 420; easing.type: Easing.InOutCubic
    }

    implicitWidth: root.look.px(34)
    implicitHeight: root.look.px(42)

    // resting on an empty or occupied cell lights a plate behind it, as on
    // the other items of the bar
    Plate {
        anchors.centerIn: parent
        width: root.look.px(32)
        height: root.look.px(34)
        property real lift: root.hovered && !root.active ? 1 : 0
        Behavior on lift { NumberAnimation { duration: root.look.fadeMs; easing.type: root.look.ease } }
        opacity: lift
        visible: opacity > 0
        radius: root.look.ink ? width / 2 : root.look.radius
        chamfer: root.look.galdr ? root.look.px(7) : 0
        fill: root.look.hoverFill
    }

    // the marks are vectors drawn on the 34 x 42 cell and scaled with the bar;
    // their text uses curve rendering, which stays sharp when scaled
    Loader {
        width: 34
        height: 42
        anchors.centerIn: parent
        scale: root.look.unit
        sourceComponent: {
            if (root.look.brutal)
                return root.model === "b" ? stamp : root.model === "c" ? typeOnly : redPlate;
            if (root.look.galdr)
                return root.model === "b" ? crystals : root.model === "c" ? target : runePlate;
            return root.model === "b" ? circles : root.model === "c" ? brushed : drops;
        }
    }

    // an inline component cannot see this file's ids: they come as properties
    component Glyph: Text {
        property var cell
        property string set: "kanji"
        text: Spaces.glyph(set, cell.slot)
        textFormat: Text.PlainText
        renderType: Text.CurveRendering
        font.family: set === "runes" ? cell.look.runes : cell.look.serif
        font.pixelSize: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // ── Oriental Brutalismo ─────────────────────────────────────────────
    Component {
        id: redPlate
        Item {
            Rectangle {
                x: 2; y: 4; width: 30; height: 30
                visible: root.on > 0
                scale: 1.3 - 0.3 * root.on
                color: root.look.accent
            }
            Glyph {
                cell: root
                x: 2; y: 4; width: 30; height: 30
                color: root.active ? root.look.accentInk : root.occupied ? root.look.text : root.dim
                font.weight: root.active || root.occupied ? Font.Bold : Font.Normal
            }
            Rectangle {
                x: 2 + 15 * (1 - root.on); y: 37; width: 30 * root.on; height: 3
                visible: root.on > 0
                color: root.look.accentText
            }
            Rectangle { x: 14; y: 37; width: 6; height: 2; visible: root.occupied; color: root.look.accent }
        }
    }
    Component {
        id: stamp
        Item {
            Item {
                x: 2; y: 6; width: 30; height: 30
                visible: root.on > 0
                // the seal comes down from above the bar and lands turned
                scale: 1.6 - 0.6 * root.on
                opacity: Math.min(1, root.on * 2)
                rotation: -7 - 10 * (1 - root.on)
                antialiasing: true
                Rectangle {
                    anchors.fill: parent
                    antialiasing: true
                    color: root.look.alpha(root.look.accent, 0.22)
                    border.width: 3
                    border.color: root.look.accent
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 5
                    antialiasing: true
                    color: "transparent"
                    border.width: 1
                    border.color: root.look.accent
                }
            }
            Glyph {
                cell: root
                x: 2; y: 6; width: 30; height: 30
                rotation: root.active ? -7 : 0
                color: root.active ? root.look.accentText : root.occupied ? root.look.text : root.dim
                font.pixelSize: root.active ? 14 : 16
                font.weight: root.occupied ? Font.Bold : Font.Normal
            }
        }
    }
    Component {
        id: typeOnly
        Item {
            Rectangle {
                x: 4 + 13 * (1 - root.on); y: 1; width: 26 * root.on; height: 3
                visible: root.on > 0
                color: root.look.accent
            }
            Glyph {
                cell: root
                x: 0; y: root.active ? 4 : 6; width: 34; height: root.active ? 26 : 30
                color: root.active ? root.look.accentText : root.occupied ? root.look.text : root.dim
                font.pixelSize: root.active ? 21 : 16
                font.weight: root.occupied ? Font.Bold : Font.Normal
            }
            Text {
                y: 31; width: 34
                visible: root.active
                horizontalAlignment: Text.AlignHCenter
                text: Spaces.label(root.slot)
                textFormat: Text.PlainText
                renderType: Text.CurveRendering
                color: root.look.accentText
                font.family: root.look.mono
                font.pixelSize: 8
            }
        }
    }

    // ── Galdr ───────────────────────────────────────────────────────────
    Component {
        id: runePlate
        Item {
            Plate {
                x: 3; y: 8; width: 28; height: 26
                visible: root.on > 0
                opacity: root.on
                scale: root.grow(0.72)
                chamfer: 8
                fill: root.look.accent
            }
            // a 45-degree light crosses the plate once, inside its cut shape
            Shape {
                x: 3; y: 8; width: 28; height: 26
                visible: root.active && root.glint < 1
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: "transparent"
                    strokeWidth: -1
                    fillGradient: LinearGradient {
                        x1: -26 + 66 * root.glint; y1: 0
                        x2: x1 + 13; y2: 13
                        GradientStop { position: 0; color: root.look.alpha(root.look.surface, 0) }
                        GradientStop { position: 0.5; color: root.look.alpha(root.look.text, 0.55) }
                        GradientStop { position: 1; color: root.look.alpha(root.look.surface, 0) }
                    }
                    PathSvg { path: "M0 0H20L28 8V26H8L0 18Z" }
                }
            }
            Glyph {
                cell: root
                set: "runes"
                x: 3; y: 8; width: 28; height: 26
                color: root.on > 0.4 ? root.look.surface : root.occupied ? root.look.text : root.dim
                font.pixelSize: 15
            }
            Rectangle {
                x: 11; y: 36; width: 12; height: 2
                visible: root.occupied
                color: root.look.accent
            }
        }
    }
    Component {
        id: crystals
        Item {
            id: crystalFace
            readonly property var big: Draw.crystal(17, 21, 21, 31)
            readonly property var mid: Draw.crystal(17, 21, 15, 23)
            Item {
                width: 34; height: 42
                visible: root.on > 0
                opacity: root.on
                scale: root.grow(0.45)
                Mark { d: crystalFace.big.body; fill: root.look.accent }
                Mark { d: crystalFace.big.facets; stroke: root.look.surface; line: 1.2 }
            }
            Mark {
                visible: root.active
                d: Draw.ticks(1, 2, 19, 4) + "M32 19h1.4v4H32z"
                fill: root.look.accent
            }
            Mark { visible: root.occupied; d: crystalFace.mid.body; stroke: root.look.text; line: 1.6 }
            Mark {
                visible: root.occupied
                d: crystalFace.mid.facets
                stroke: root.look.alpha(root.look.text, 0.55); line: 1
            }
            Mark {
                visible: !root.active && !root.occupied
                d: "M17 15L22 21L17 27L12 21Z"
                stroke: root.look.alpha(root.look.text, 0.45); line: 1.3
            }
        }
    }
    Component {
        id: target
        Item {
            Item {
                width: 34; height: 42
                visible: root.on > 0
                opacity: root.on
                // the brackets close in on the rune
                scale: root.active ? 1.4 - 0.4 * root.on : 1
                Mark {
                    d: "M3 13V6H10M24 6H31V13M31 28V35H24M10 35H3V28"
                    stroke: root.look.accent; line: 2
                }
            }
            Glyph {
                cell: root
                set: "runes"
                x: 0; y: 5; width: 34; height: 30
                color: root.active ? root.look.accent : root.occupied ? root.look.text : root.dim
                font.pixelSize: root.active ? 19 : 14
            }
            Rectangle {
                x: 16; y: 36; width: 2; height: 4
                color: root.active ? root.look.accent : root.occupied ? root.look.text : root.dim
            }
            Mark {
                d: Draw.ticks(34, 8.5, 40, 1.4)
                fill: root.look.alpha(root.look.text, 0.28)
            }
        }
    }

    // ── Shizuka ─────────────────────────────────────────────────────────
    Component {
        id: drops
        Item {
            Item {
                width: 34; height: 42
                visible: root.on > 0
                opacity: root.on
                scale: root.grow(0.4)
                Mark {
                    d: Draw.blob(17, 21, 15.5, root.slot.number + 20, 0.26)
                    fill: root.look.alpha(root.look.text, 0.13)
                }
                Mark {
                    d: Draw.blob(17, 21, 9.4, root.slot.number, 0.34)
                    fill: root.look.text
                }
            }
            // the spatter lands a moment after the drop
            Mark {
                visible: root.on > 0.5
                opacity: root.on * 2 - 1
                d: Draw.circle(29.5, 13, 2.3) + Draw.circle(5.5, 29, 1.7) + Draw.circle(31, 27, 1.2)
                    + Draw.circle(4, 14, 0.9)
                fill: root.look.text
            }
            Mark {
                visible: root.occupied
                d: Draw.blob(17, 21, 6.8, root.slot.number + 4, 0.42) + Draw.circle(25.5, 26, 1.2)
                fill: root.soft
            }
            Mark {
                visible: !root.active && !root.occupied
                d: Draw.enso(17, 21, 4.8, 20, 300, 1.7)
                fill: root.dim
            }
        }
    }
    Component {
        id: circles
        Item {
            Item {
                width: 34; height: 42
                visible: root.on > 0
                opacity: root.on
                scale: root.grow(0.6)
                // the circle is brushed on a quarter turn
                rotation: root.active ? -90 * (1 - root.on) : 0
                Mark { d: Draw.enso(17, 21, 11, -55, 335, 4); fill: root.look.text }
            }
            Mark {
                visible: root.on > 0
                opacity: root.on
                d: Draw.blob(17, 21, 4.2, 3, 0.3)
                fill: root.look.text
            }
            Mark {
                visible: root.occupied
                d: Draw.enso(17, 21, 8, 30 + root.slot.number * 40, 315, 2.6)
                fill: root.soft
            }
            Mark {
                visible: !root.active && !root.occupied
                d: Draw.blob(17, 21, 2.6, root.slot.number, 0.4)
                fill: root.dim
            }
        }
    }
    Component {
        id: brushed
        Item {
            Item {
                width: 34; height: 42
                visible: root.on > 0
                opacity: root.on
                scale: root.grow(0.4)
                Mark {
                    d: Draw.blob(17, 21, 15, root.slot.number + 8, 0.3) + Draw.circle(30, 11, 2)
                        + Draw.circle(4, 30, 1.4)
                    fill: root.look.alpha(root.look.text, 0.9)
                }
            }
            Glyph {
                cell: root
                x: 0; y: 6; width: 34; height: 30
                // the glyph turns to paper as the ink reaches it
                color: root.on > 0.45 ? root.look.surface : root.occupied ? root.look.text : root.dim
                font.weight: Font.Light
            }
        }
    }
}
