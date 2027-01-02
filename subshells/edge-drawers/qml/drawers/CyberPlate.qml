pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "kit"
import "cyber.js" as Cyber

// What a Plate is in the Cyber style: armour with a circuit on it. The panel draws up
// to 6 px outside itself, and inside itself only where nothing is written.
Item {
    id: cy
    required property Item plate
    readonly property real r: width - 0.5
    readonly property real b: height - 0.5
    readonly property bool row: cy.plate.part === "row" || cy.plate.part === "tile"

    component Filled: ShapePath {
        property var lines: []
        strokeColor: "transparent"
        PathMultiline { paths: lines.map(l => l.map(p => Qt.point(p[0], p[1]))) }
    }
    component Line: ShapePath {
        property var lines: []
        fillColor: "transparent"
        strokeWidth: 1.2
        joinStyle: ShapePath.MiterJoin
        PathMultiline { paths: lines.map(l => l.map(p => Qt.point(p[0], p[1]))) }
    }
    function veil(a) { return Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, a); }

    Loader { anchors.fill: parent; sourceComponent: cy.plate.panel ? panel : small }

    Component {
        id: panel
        Shape {
            id: p
            readonly property real cut: 20
            readonly property real drop: 10      // how much lower the plate is past the title
            readonly property real rise: 8       // and how much higher its foot is
            readonly property real tab: width * 0.44
            readonly property real foot: width * 0.38
            preferredRendererType: Shape.CurveRenderer
            Line {
                fillColor: cy.plate.base
                strokeColor: Theme.accent
                lines: [[[0.5, 13], [13, 0.5], [p.tab, 0.5], [p.tab + p.drop, p.drop], [p.width - 8, p.drop], [cy.r, p.drop + 8], [cy.r, p.height - p.cut], [p.width - p.cut, cy.b],
                    [p.foot, cy.b], [p.foot - p.rise, p.height - p.rise], [0.5, p.height - p.rise], [0.5, 13]]]
            }
            // hatching where the plate steps down, and under its foot
            Filled { fillColor: Theme.accent; lines: Cyber.hatch(p.tab + 12, p.tab + 12 + 54, 1, 7.5, -1).concat(Cyber.hatch(10, 10 + 34, p.height - 6, 6, 1)) }
            // a trace around the cut corner outside, from pad to pad
            Line {
                readonly property real x: p.width * 0.58
                readonly property real y: p.height * 0.66
                strokeColor: Theme.accent
                lines: [[[x + 2, p.height + 3.5], [p.width - p.cut + 2, p.height + 3.5], [p.width + 3.5, p.height - p.cut + 2], [p.width + 3.5, y + 2]],
                    Cyber.pad(x, p.height + 3.5, 2), Cyber.pad(p.width + 3.5, y, 2)]
            }
            // and two fainter ones in the margin inside it
            Line {
                strokeColor: cy.veil(0.35)
                lines: [5, 8].map((d, i) => [[p.width * (0.68 + i * 0.07), p.height - d], [p.width - p.cut - d * 0.4, p.height - d], [p.width - d, p.height - p.cut - d * 0.4], [p.width - d, p.height * (0.76 + i * 0.05)]])
            }
            // a bar that says which is the front
            Filled { fillColor: Theme.accent; lines: [Cyber.box(0, p.height * 0.5, 3, Math.min(90, p.height * 0.2))] }
        }
    }

    Component {
        id: small
        Shape {
            id: s
            readonly property real cut: Math.min(cy.row ? 9 : 7, height / 3)
            preferredRendererType: Shape.CurveRenderer
            Line {
                fillColor: cy.plate.base
                strokeColor: cy.plate.lit ? (cy.plate.split > 0 ? cy.veil(0.6) : "transparent") : cy.plate.solid && cy.plate.chosen ? Theme.bright
                    : cy.plate.chosen ? Theme.accent : cy.row && cy.plate.hovered ? cy.veil(0.5) : cy.plate.boxed ? Theme.hair : "transparent"
                strokeWidth: cy.plate.filled && cy.plate.chosen ? 2 : 1
                lines: [[[0.5, 0.5], [cy.r - s.cut, 0.5], [cy.r, s.cut], [cy.r, cy.b], [s.cut, cy.b], [0.5, cy.b - s.cut], [0.5, 0.5]]]
            }
            // a field has a bar before it
            Filled {
                fillColor: !cy.plate.well ? "transparent" : cy.plate.chosen ? Theme.accent : cy.veil(0.5)
                lines: cy.plate.well ? [Cyber.box(0, 2, 3, s.height - s.cut - 4)] : []
            }
            // a chosen row: its solid part, or if that is all of it, a chip in the cut
            // corner, which is how Lithic marks one
            Filled {
                readonly property bool on: cy.plate.lit && cy.row
                readonly property real to: Math.min(cy.plate.split, s.width)
                readonly property real low: cy.plate.head > 0 ? Math.min(cy.plate.head, s.height) : s.height
                readonly property bool whole: low === s.height
                fillColor: on ? Theme.accent : "transparent"
                lines: !on ? [] : to > 0 ? [[[0, 0], [to, 0], [to - 9, low], [whole ? s.cut : 0, low], [0, whole ? low - s.cut : low], [0, 0]]]
                    : [[[s.width - s.cut + 2.5, 0], [s.width, 0], [s.width, s.cut - 2.5], [s.width - s.cut + 2.5, 0]]]
            }
        }
    }
}
