pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import inir.modules.common.functions

// The data drawn as the Day draws the sun: a line through the values with the face's colour fading under it.
// `curve(t)` gives the height (0 baseline, 1 top) at t in 0..1 across the width; the line runs `from`..`upTo` (where
// the data stops: now), the fade under the whole `from`..`to`. An Item around the Shape: a Shape sizes itself from its
// paths, and these come from its size.
Item {
    id: area
    required property var face
    property var curve: t => 0
    property real from: 0
    property real to: 1
    property real upTo: area.to
    property color tint: area.face.accent
    property real fade: 0.26
    // The quiet line along the whole width, as the Day's night.
    property bool rest: false
    property bool guide: true
    readonly property real pad: area.face.dp(4)
    readonly property real base: area.height - area.face.dp(1)

    // Read once per pass, not once per point: a binding keeps a record of every property read inside it.
    function heights(): var {
        const base = area.base, room = base - area.pad, curve = area.curve
        return t => base - Math.max(0, Math.min(1, curve(t))) * room
    }
    function yAt(t: real): real { return area.heights()(t) }
    // The fade starts at the shape's own top, not the box's: a low line had almost none under it.
    readonly property real crest: {
        const yAt = area.heights(), from = area.from, span = area.to - from
        let top = area.base
        for (let i = 0; i <= 48; i++) top = Math.min(top, yAt(from + span * i / 48))
        return top
    }
    function trace(a: real, b: real): string {
        const width = area.width
        if (width <= 0 || b <= a)
            return ""
        const yAt = area.heights()
        const steps = Math.max(2, Math.ceil((b - a) * 96))
        let d = ""
        for (let i = 0; i <= steps; i++) {
            const t = a + (b - a) * i / steps
            d += (i === 0 ? "M " : " L ") + (t * width) + " " + yAt(t)
        }
        return d
    }

    readonly property string line: area.trace(area.from, Math.min(area.to, area.upTo))
    Rectangle {
        visible: area.guide
        width: parent.width
        height: 1
        y: Math.round(area.base)
        color: area.face.hairline
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: area.crest; x2: 0; y2: area.base
                GradientStop { position: 0; color: ColorUtils.applyAlpha(area.tint, area.fade) }
                GradientStop { position: 1; color: ColorUtils.applyAlpha(area.tint, 0) }
            }
            PathSvg {
                path: {
                    const d = area.upTo >= area.to ? area.line : area.trace(area.from, area.to)
                    return d.length > 0 ? d + " L " + area.to * area.width + " " + area.base + " L " + area.from * area.width + " " + area.base + " Z" : ""
                }
            }
        }
        ShapePath {
            strokeColor: area.rest ? area.face.fillActive : "transparent"
            strokeWidth: area.face.dp(2)
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"
            PathSvg { path: area.rest ? area.trace(0, 1) : "" }
        }
        ShapePath {
            strokeColor: area.tint
            strokeWidth: area.face.dp(2)
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"
            PathSvg { path: area.line }
        }
    }
}
