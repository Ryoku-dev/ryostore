import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// A body in the style's shape, with no border and no shadow: rounded corners, or
// the crystal cut with its faint gradient. The music pill and card are made of it.
Item {
    id: slab

    required property var look
    // The screen edge the piece hugs; "" or floating shapes all four corners.
    property string edge: ""
    property bool floating: true
    property real radius: slab.look.radius
    property real cut: slab.look.chamfer
    property color fill: slab.look.surface
    // 0..1 progress of the facet wipe; 1 when fully drawn.
    property real reveal: 1
    // which way the wipe front runs
    property bool alongX: true

    function corner(edgeA, edgeB) {
        return slab.floating || slab.edge === "" || slab.edge === edgeA || slab.edge === edgeB ? slab.radius : 0;
    }

    Rectangle {
        visible: !slab.look.chamfered
        anchors.fill: parent
        topLeftRadius: slab.corner("bottom", "right")
        topRightRadius: slab.corner("bottom", "left")
        bottomLeftRadius: slab.corner("top", "right")
        bottomRightRadius: slab.corner("top", "left")
        color: slab.fill
    }

    Shape {
        visible: slab.look.chamfered
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: slab.width
                y2: slab.height
                GradientStop { position: 0.0; color: Qt.tint(slab.fill, slab.look.alpha(slab.look.accent, 0.10)) }
                GradientStop { position: 0.55; color: slab.fill }
                GradientStop { position: 1.0; color: Qt.tint(slab.fill, slab.look.alpha(slab.look.accent, 0.05)) }
            }
            PathSvg {
                path: {
                    if (!slab.look.chamfered)
                        return "M 0 0";
                    const all = Shapes.chamfer(slab.width, slab.height, slab.cut, slab.look.diagonal);
                    return Shapes.path(slab.reveal >= 1 ? all : Shapes.wiped(all, slab.alongX,
                        slab.width, slab.height, slab.reveal * (slab.width + slab.height)));
                }
            }
        }
    }
}
