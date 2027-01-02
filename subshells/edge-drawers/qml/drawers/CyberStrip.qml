pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "kit"
import "cyber.js" as Cyber

// The body of an edge strip in the Cyber style: a plate with slanted ends, slashes before
// the far one and a line alongside. Ends and slashes stop growing where a strip gets
// thick. All of it is at most 6 px deeper than the strip's body.
Shape {
    id: cy
    required property Item strip

    readonly property real len: cy.strip.length
    readonly property real b: cy.strip.body
    // free at each end, beside the name or face
    readonly property real side: cy.len / 2 - (cy.strip.content > 0 ? cy.strip.content / 2 + 7 : 0)
    readonly property real cut: Math.min(cy.b * 0.9, 16, cy.len / 4)

    function turn(lines) { return lines.map(l => cy.strip.path(l)); }
    // the plate's side that faces into the screen, `by` px in
    function profile(by) {
        const b = cy.b - by, c = cy.cut, l = cy.len, up = cy.b - c / 0.9;     // straight up to there
        return [[by, 0], [by, up], [c + by, b], [l - c - by, b], [l - by, up], [l - by, 0]];
    }

    preferredRendererType: Shape.CurveRenderer
    component Filled: ShapePath {
        property var lines: []
        strokeColor: "transparent"
        PathMultiline { paths: cy.turn(lines) }
    }
    component Line: ShapePath {
        property var lines: []
        fillColor: "transparent"
        strokeWidth: 1.3
        capStyle: ShapePath.FlatCap
        joinStyle: ShapePath.MiterJoin
        PathMultiline { paths: cy.turn(lines) }
    }

    Filled {
        fillColor: cy.strip.solid ? Theme.accent : cy.strip.ground
        lines: [cy.profile(0).concat([[0, 0]])]
    }
    // not solid: an outline, open towards the screen's edge, on a dark rim
    Line { strokeColor: cy.strip.filled ? "transparent" : cy.strip.shade; strokeWidth: 3.5; lines: [cy.profile(0.75)] }
    Line { strokeColor: cy.strip.solid ? "transparent" : Theme.accent; strokeWidth: 1.5; lines: [cy.profile(0.75)] }
    Line {
        strokeColor: Theme.accent
        strokeWidth: 1.2
        lines: [[[cy.len * 0.3, cy.b + 5], [cy.len * 0.7, cy.b + 5], [cy.len * 0.7 + 5, cy.b]]]
    }
    // three slashes, when the name leaves room
    Line {
        readonly property real h: Math.min(cy.b - 8, 14)
        readonly property real lean: h * 0.7
        readonly property real from: cy.len - cy.cut - lean - 17
        readonly property bool fits: cy.b >= 12 && from > cy.len - cy.side
        readonly property real y: (cy.b - h) / 2
        strokeColor: !fits ? "transparent" : cy.strip.ink
        strokeWidth: cy.strip.filled ? 2.5 : 1.5
        lines: !fits ? [] : [0, 7, 14].map(i => [[from + i, y + h], [from + i + lean, y]])
    }
}
