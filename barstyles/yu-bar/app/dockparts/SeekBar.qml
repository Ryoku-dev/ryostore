import QtQuick
import QtQuick.Shapes
import "lib/shapes.js" as Shapes

// The track's progress in the style's hand: equal dots and a straight playhead,
// tick marks and a cut gem, or a brush stroke ending in a drop. A click or a drag
// asks for a new position when `usable`.
Item {
    id: seek

    required property var look
    property real unit: 1
    // 0..1 through the track
    property real fraction: 0
    property bool usable: false
    // where the pointer holds it while dragging, -1 otherwise
    property real drag: -1
    signal sought(real at)

    readonly property real shown: seek.drag >= 0 ? seek.drag : Math.max(0, Math.min(1, seek.fraction))
    readonly property real head: seek.shown * seek.width
    function u(n) { return Math.round(n * seek.unit); }

    height: seek.u(20)

    // ── cut: equal dots, a straight playhead ────────────────────────────
    Repeater {
        id: dots
        readonly property int count: Math.max(2, Math.floor(seek.width / Math.max(5, seek.u(7))))
        readonly property real step: seek.width / Math.max(1, dots.count)
        model: seek.look.cut ? dots.count : 0
        delegate: Rectangle {
            required property int index
            readonly property real mid: (index + 0.5) * dots.step
            width: Math.max(2, seek.u(4))
            height: width
            radius: width / 2
            x: mid - width / 2
            y: (seek.height - height) / 2
            color: mid <= seek.head ? seek.look.accent : seek.look.alpha(seek.look.text, 0.26)
        }
    }
    Rectangle {
        visible: seek.look.cut
        width: Math.max(2, seek.u(4))
        height: seek.u(16)
        x: Math.max(0, Math.min(seek.width - width, seek.head - width / 2))
        y: (seek.height - height) / 2
        color: seek.look.accent
    }

    // ── facet: tick marks, a cut gem ────────────────────────────────────
    Repeater {
        id: ticks
        readonly property int count: Math.max(2, Math.floor(seek.width / Math.max(4, seek.u(6))) + 1)
        readonly property real step: (seek.width - 1) / Math.max(1, ticks.count - 1)
        model: seek.look.facet ? ticks.count : 0
        delegate: Rectangle {
            required property int index
            readonly property real at: index * ticks.step
            width: Math.max(1, Math.round(seek.unit))
            height: seek.u(index % 4 === 0 ? 12 : 7)
            x: Math.round(at)
            y: seek.u(16) - height
            color: at <= seek.head ? seek.look.accent : seek.look.alpha(seek.look.text, 0.28)
        }
    }
    Shape {
        visible: seek.look.facet
        width: seek.u(10)
        height: seek.u(20)
        x: Math.max(0, Math.min(seek.width - width, seek.head - width / 2))
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: seek.look.accent
            strokeColor: "transparent"
            PathSvg {
                path: {
                    const w = seek.u(10), h = seek.u(20);
                    return Shapes.path([[w / 2, 0], [w, h * 0.28], [w / 2, h], [0, h * 0.28]]);
                }
            }
        }
    }

    // ── settle: a faint stroke, the played part in ink, a drop ahead ────
    Shape {
        visible: seek.look.settle
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: seek.look.alpha(seek.look.text, 0.16)
            strokeColor: "transparent"
            PathSvg { path: seek.look.settle ? Shapes.brush(0, seek.width, seek.height / 2, seek.u(6), 13) : "M 0 0" }
        }
        ShapePath {
            fillColor: seek.look.accent
            strokeColor: "transparent"
            PathSvg { path: seek.look.settle ? Shapes.brush(0, seek.head, seek.height / 2, seek.u(9), 29) : "M 0 0" }
        }
        ShapePath {
            fillColor: seek.look.accent
            strokeColor: "transparent"
            PathSvg {
                path: {
                    if (!seek.look.settle)
                        return "M 0 0";
                    const r = seek.u(6), x = Math.max(r, Math.min(seek.width - r, seek.head));
                    return Shapes.blob(x, seek.height / 2, r, r * 0.94, 7, 0.86, 0.26) + " "
                        + Shapes.blob(Math.min(seek.width - 2, x + r * 1.7), seek.height / 2 + r * 0.7,
                            r * 0.26, r * 0.24, 3, 0.7, 0.4);
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        anchors.topMargin: -seek.u(4)
        anchors.bottomMargin: -seek.u(4)
        enabled: seek.usable
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        function at(x) { return Math.max(0, Math.min(1, x / Math.max(1, width))); }
        onPressed: mouse => seek.drag = at(mouse.x)
        onPositionChanged: mouse => { if (pressed) seek.drag = at(mouse.x); }
        onReleased: mouse => {
            const to = at(mouse.x);
            seek.drag = -1;
            seek.sought(to);
        }
        onCanceled: seek.drag = -1
        onEnabledChanged: if (!enabled) seek.drag = -1
    }
}
