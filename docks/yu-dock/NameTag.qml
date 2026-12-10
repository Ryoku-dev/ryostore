import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// The hovered app's name, beside the plank, with the style's own mark before it:
// an accent slab and a straight wipe, a rune and a facet reveal, or an ink drop,
// a slow drift and a brush line that draws itself. No border and no shadow.
// Never takes input.
Item {
    id: tag

    required property var look
    required property string edge
    required property string name

    readonly property bool shown: tag.name !== ""
    // The last name stays while the tag leaves.
    property string held: ""
    onNameChanged: if (tag.name !== "") tag.held = tag.name
    Component.onCompleted: if (tag.name !== "") tag.held = tag.name

    property real reveal: tag.shown ? 1 : 0
    Behavior on reveal {
        NumberAnimation { duration: tag.look.tagMs; easing.type: tag.look.appearCurve }
    }

    readonly property bool runes: tag.look.has("runes") && tag.look.glyphs.length > 0
    // room before the name for the style's mark, and after it
    readonly property real before: Math.max(14, tag.look.px(tag.look.cut ? 16 : 26))
    readonly property real after: Math.max(10, tag.look.px(tag.look.chamfered ? 18 : tag.look.settle ? 18 : 14))

    width: Math.round(tag.before + label.width + tag.after)
    height: Math.round(label.implicitHeight + tag.look.px(tag.look.settle ? 16 : 14))
    visible: tag.reveal > 0

    // chamfer of the tag: smaller than the plank's
    readonly property real cutSize: Math.min(tag.look.px(8), tag.height * 0.4)
    readonly property real corner: Math.min(tag.look.radiusSmall, tag.height / 2)

    Item {
        id: frame
        // "cut": a straight edge uncovers the tag
        readonly property bool wiping: tag.look.cut && tag.reveal < 1
        clip: frame.wiping
        width: frame.wiping ? tag.width * tag.reveal : tag.width
        height: tag.height

        Item {
            id: face
            width: tag.width
            height: tag.height
            // "settle": drifts out from the plank while it fades in
            readonly property real drift: tag.look.settle ? (1 - tag.reveal) * tag.look.px(14) : 0
            opacity: tag.look.settle ? tag.reveal : 1
            transform: Translate {
                x: tag.edge === "left" ? -face.drift : tag.edge === "right" ? face.drift : 0
                y: tag.edge === "top" ? -face.drift : tag.edge === "bottom" ? face.drift : 0
            }

            Rectangle {
                visible: !tag.look.chamfered
                anchors.fill: parent
                radius: tag.corner
                color: tag.look.surface
            }

            Shape {
                visible: tag.look.chamfered
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: Qt.tint(tag.look.surface, tag.look.alpha(tag.look.accent, 0.08))
                    strokeColor: "transparent"
                    PathSvg {
                        path: {
                            if (!tag.look.chamfered)
                                return "M 0 0";
                            const all = Shapes.chamfer(tag.width, tag.height, tag.cutSize, tag.look.diagonal);
                            return Shapes.path(tag.reveal >= 1 ? all : Shapes.wiped(all, true,
                                tag.width, tag.height, tag.reveal * (tag.width + tag.height)));
                        }
                    }
                }
                // the light bar rides the facet front
                ShapePath {
                    fillColor: tag.look.alpha(tag.look.accent, 0.30)
                    strokeColor: "transparent"
                    PathSvg {
                        path: {
                            if (!tag.look.facet || tag.reveal <= 0 || tag.reveal >= 1)
                                return "M 0 0";
                            const head = tag.reveal * (tag.width + tag.height);
                            return Shapes.path(Shapes.band(Shapes.chamfer(tag.width, tag.height, tag.cutSize,
                                tag.look.diagonal), true, tag.width, tag.height, head - tag.look.px(12), head));
                        }
                    }
                }
            }

            // a 2 px filet along the bottom, between the cut and the corner
            Rectangle {
                visible: tag.look.chamfered
                x: tag.cutSize
                y: face.height - height
                width: (face.width - tag.cutSize) * tag.reveal
                height: 2
                color: tag.look.accent
            }

            // a single targeting mark on the square top-left corner
            Item {
                visible: tag.look.has("brackets")
                x: tag.look.px(3)
                y: tag.look.px(3)
                opacity: tag.reveal
                Rectangle { width: tag.look.px(6); height: 1; color: tag.look.accent }
                Rectangle { width: 1; height: tag.look.px(6); color: tag.look.accent }
            }

            // cut: a solid slab of accent at the start
            Rectangle {
                visible: tag.look.cut
                width: Math.max(3, tag.look.px(5))
                height: parent.height
                topLeftRadius: tag.corner
                bottomLeftRadius: tag.corner
                color: tag.look.accent
            }
            // facet: a rune of the style, one per name
            Text {
                visible: tag.runes
                x: tag.look.px(11)
                anchors.verticalCenter: parent.verticalCenter
                text: tag.runes ? tag.look.glyphs.charAt(Shapes.seedFrom(tag.held) % tag.look.glyphs.length) : ""
                font.family: tag.look.runeFamily
                font.pixelSize: Math.max(10, tag.look.px(13))
                color: tag.look.accent
                opacity: tag.reveal
            }
            // settle: a pale wash, an ink drop and a brush line under the name
            Shape {
                visible: tag.look.ink
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: tag.look.alpha(tag.look.secondary, 0.13)
                    strokeColor: "transparent"
                    PathSvg {
                        path: tag.look.ink ? Shapes.blob(face.width * 0.72, face.height * 0.5, face.width * 0.22,
                            face.height * 0.42, 19, 0.68, 0.38) : "M 0 0"
                    }
                }
                ShapePath {
                    fillColor: tag.look.accent
                    strokeColor: "transparent"
                    PathSvg {
                        path: {
                            if (!tag.look.ink)
                                return "M 0 0";
                            const r = tag.look.px(5) * (0.4 + 0.6 * tag.reveal);
                            return Shapes.blob(tag.look.px(15), face.height / 2, r, r * 0.95, 7, 0.76, 0.40) + " "
                                + Shapes.blob(tag.look.px(20), face.height * 0.28, r * 0.24, r * 0.22, 3, 0.7, 0.4);
                        }
                    }
                }
                ShapePath {
                    fillColor: tag.look.alpha(tag.look.accent, 0.70)
                    strokeColor: "transparent"
                    PathSvg {
                        path: tag.look.ink ? Shapes.brush(tag.before, tag.before + label.width * tag.reveal,
                            face.height - tag.look.px(5), Math.max(2, tag.look.px(2)), 41) : "M 0 0"
                    }
                }
            }

            Text {
                id: label
                x: tag.before
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: tag.look.settle ? -tag.look.px(2) : 0
                width: Math.min(implicitWidth, 180)
                elide: Text.ElideRight
                text: tag.look.label(tag.held)
                textFormat: Text.PlainText
                color: tag.look.text
                opacity: tag.look.facet ? tag.reveal : 1
                font.family: tag.look.family
                font.pixelSize: Math.max(10, Math.min(13, tag.look.px(11)))
                font.weight: tag.look.cut ? Font.Bold : tag.look.fontWeight
                font.letterSpacing: tag.look.letterSpacing
            }
        }
    }
}
