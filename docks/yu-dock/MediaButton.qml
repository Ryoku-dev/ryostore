import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// A previous, play, pause or next button in the style's voice: a square plate, a
// cut facet or an ink blot. Dimmed and inert while the player cannot do it.
Item {
    id: button

    required property var look
    property string glyph: "play"
    property bool main: false
    property bool usable: true
    signal act()

    opacity: button.usable ? 1 : 0.32

    // the flat plate of the main button: solid in the cut and facet styles
    readonly property bool solid: button.main && !button.look.settle
    readonly property bool lit: over.hovered && button.usable

    // A sign drawn into an s x s box.
    function sign(name, s) {
        const f = v => (v * s).toFixed(2);
        const poly = pts => "M " + pts.map(p => f(p[0]) + " " + f(p[1])).join(" L ") + " Z ";
        if (name === "pause")
            return poly([[0.18, 0.12], [0.40, 0.12], [0.40, 0.88], [0.18, 0.88]])
                + poly([[0.60, 0.12], [0.82, 0.12], [0.82, 0.88], [0.60, 0.88]]);
        if (name === "next")
            return poly([[0.10, 0.14], [0.64, 0.50], [0.10, 0.86]])
                + poly([[0.70, 0.14], [0.90, 0.14], [0.90, 0.86], [0.70, 0.86]]);
        if (name === "previous")
            return poly([[0.90, 0.14], [0.36, 0.50], [0.90, 0.86]])
                + poly([[0.10, 0.14], [0.30, 0.14], [0.30, 0.86], [0.10, 0.86]]);
        return poly([[0.20, 0.08], [0.90, 0.50], [0.20, 0.92]]);
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: button.solid ? button.look.alpha(button.look.accent, button.lit ? 0.84 : 1)
                : button.look.settle && button.main ? button.look.alpha(button.look.accent, button.lit ? 0.32 : 0.22)
                : button.look.alpha(button.look.accent, button.lit ? 0.22 : 0)
            strokeColor: "transparent"
            PathSvg {
                path: {
                    const w = button.width, h = button.height;
                    if (button.look.ink)
                        return Shapes.blob(w / 2, h / 2, w / 1.96, h / 1.96, button.main ? 5 : 9, 0.84, 0.24);
                    return Shapes.path(Shapes.chamfer(w, h, button.look.chamfered ? Math.round(w * 0.28) : 0,
                        button.look.diagonal));
                }
            }
        }
    }
    Shape {
        id: mark
        anchors.centerIn: parent
        // the play triangle sits a touch right of centre
        anchors.horizontalCenterOffset: button.glyph === "play" ? Math.round(button.width * 0.02) : 0
        readonly property real side: Math.round(Math.min(button.width, button.height) * (button.main ? 0.42 : 0.46))
        width: side
        height: side
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: button.solid ? button.look.plateInk : button.look.text
            strokeColor: "transparent"
            PathSvg { path: button.sign(button.glyph, mark.side) }
        }
    }
    HoverHandler {
        id: over
        enabled: button.usable
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler {
        enabled: button.usable
        onTapped: button.act()
    }
}
