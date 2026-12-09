import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// The optional first slot of the plank: opens the app launcher. Drawn in the
// style's own language, with the first character of the style: the seal (cut), a
// rune on a cut plate (facet) or one brush character (ink). It never magnifies,
// and takes no part in its neighbours' magnification. It only asks: the plank
// opens the launcher.
Item {
    id: button

    required property var look
    required property string edge
    signal activated()

    readonly property bool horizontal: button.look.horizontal
    readonly property bool hovered: hover.hovered
    readonly property string glyph: button.look.glyphs.charAt(0)
    // which of the three drawings
    readonly property bool rune: button.look.chamfered
    readonly property bool brush: button.look.ink
    readonly property bool seal: !button.rune && !button.brush

    width: button.horizontal ? button.look.slot : button.look.depth
    height: button.horizontal ? button.look.depth : button.look.slot

    // Hover progress, at the style's pace.
    property real glide: button.hovered ? 1 : 0
    Behavior on glide {
        NumberAnimation { duration: button.look.hoverMs; easing.type: button.look.appearCurve }
    }
    // The facet light bar crosses the plate once when the pointer arrives.
    property real sweep: 1
    NumberAnimation {
        id: sweepRun
        target: button
        property: "sweep"
        from: 0
        to: 1
        duration: button.look.sweepMs
        easing.type: Easing.InOutCubic
    }
    onHoveredChanged: {
        if (button.hovered && button.look.facet && button.look.sweepMs > 0)
            sweepRun.restart();
    }

    // The icon's box, where a tile has its icon.
    Item {
        id: box
        width: button.look.iconSize
        height: width
        x: button.horizontal ? Math.round((button.width - width) / 2)
            : button.edge === "left" ? button.look.band : button.look.pad
        y: !button.horizontal ? Math.round((button.height - height) / 2)
            : button.edge === "top" ? button.look.band : button.look.pad
        // pressed, the seal gives a little, and comes back at the style's pace
        scale: tap.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: button.look.slideMs; easing.type: button.look.appearCurve } }

        // ── cut: the square seal ────────────────────────────────────────
        Rectangle {
            visible: button.seal
            anchors.fill: parent
            anchors.margins: button.look.px(3)
            radius: Math.max(1, button.look.px(2))
            color: button.look.alpha(button.look.accent, 0.12 + 0.20 * button.glide)
            border.width: Math.max(1, Math.round(2 * button.look.k))
            border.color: button.look.alpha(button.look.accent, 0.80 + 0.20 * button.glide)
        }

        // ── facet: a solid plate cut at two corners ─────────────────────
        Shape {
            visible: button.rune
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            readonly property real inset: button.look.px(4)
            readonly property real face: box.width - 2 * inset
            transform: Translate { x: button.look.px(4); y: button.look.px(4) }
            ShapePath {
                fillColor: button.look.accent
                strokeColor: "transparent"
                PathSvg {
                    path: button.rune ? Shapes.path(Shapes.chamfer(box.width - 2 * button.look.px(4),
                        box.height - 2 * button.look.px(4), button.look.px(9), true)) : "M 0 0"
                }
            }
            ShapePath {
                fillColor: button.look.alpha(button.look.plateInk,
                    button.sweep > 0 && button.sweep < 1 ? 0.28 : 0)
                strokeColor: "transparent"
                PathSvg {
                    path: {
                        if (!button.rune || button.sweep <= 0 || button.sweep >= 1)
                            return "M 0 0";
                        const side = box.width - 2 * button.look.px(4);
                        const bandW = button.look.px(14);
                        const head = button.sweep * (2 * side + bandW);
                        return Shapes.path(Shapes.band(Shapes.chamfer(side, side, button.look.px(9), true),
                            true, side, side, head - bandW, head));
                    }
                }
            }
        }
        // hover, facet style: the cut corners get their brackets
        Shape {
            visible: button.rune && button.glide > 0
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: button.glide
            ShapePath {
                fillColor: "transparent"
                strokeColor: button.look.accent
                strokeWidth: Math.max(1, Math.round(1.5 * button.look.k))
                PathSvg {
                    path: {
                        const w = box.width, a = button.look.px(8);
                        return "M 0 " + a + " L 0 0 L " + a + " 0 M " + w + " " + (w - a)
                            + " L " + w + " " + w + " L " + (w - a) + " " + w;
                    }
                }
            }
        }

        // ── ink: a wash gathers behind the brush character ──────────────
        Shape {
            visible: button.brush && button.glide > 0
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            opacity: button.glide
            ShapePath {
                fillColor: button.look.alpha(button.look.secondary, 0.28)
                strokeColor: "transparent"
                PathSvg {
                    path: button.brush && button.glide > 0 ? Shapes.blob(box.width * 0.5, box.height * 0.52,
                        box.width * 0.54 * (0.7 + 0.3 * button.glide), box.height * 0.52 * (0.7 + 0.3 * button.glide),
                        53, 0.76, 0.32) : "M 0 0"
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: button.glyph
            textFormat: Text.PlainText
            color: button.rune ? button.look.plateInk : button.look.accent
            font.family: button.rune ? button.look.runeFamily : button.look.cjkSerif
            font.weight: button.rune ? Font.Normal : Font.Bold
            font.pixelSize: Math.max(8, Math.round(box.width * (button.brush ? 0.74 : button.rune ? 0.46 : 0.48)))
        }
    }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tap
        acceptedButtons: Qt.LeftButton
        onTapped: button.activated()
    }
}
