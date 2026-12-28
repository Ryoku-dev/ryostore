import QtQuick
import QtQuick.Shapes

// An ice shard: an angled plate with a deep teal body, a bright rim along
// its upper edges, faint facet seams to an inner point and a glint at one
// vertex that flares now and then. Inside it (shard.frag) stars, planes that
// catch the light in turn, and a light that runs round the rim.
//   kind: "start" (cut top-left, pointed right), "prism" (pointed both ends),
//         "mid" (pointed left, cut top-right), "end" (pointed left, cut
//         bottom-right).
Item {
    id: root

    property string kind: "start"
    property real tip: 18
    property real cut: 14
    property bool glint: true
    property real bass: 0

    readonly property real w: root.width
    readonly property real h: root.height
    readonly property var points: {
        const w = root.w, h = root.h, t = root.tip, c = root.cut;
        switch (root.kind) {
        case "prism":
            return [[0, h / 2], [t, 0], [w - t, 0], [w, h / 2], [w - t, h], [t, h]];
        case "mid":
            return [[0, h / 2], [t, 0], [w - c, 0], [w, c], [w, h], [t, h]];
        case "end":
            return [[0, h / 2], [t, 0], [w, 0], [w, h - c], [w - c, h], [t, h]];
        default:
            return [[0, c], [c, 0], [w - t, 0], [w, h / 2], [w - t, h], [0, h]];
        }
    }
    // The top edge runs from the first vertex to the end of the top side.
    readonly property int rimTo: 2
    readonly property int glintAt: root.kind === "start" ? 3 : 2

    function poly(pts) {
        if (!pts || pts.length < 3)
            return "";
        let d = `M ${pts[0][0]} ${pts[0][1]}`;
        for (let i = 1; i < pts.length; i++)
            d += ` L ${pts[i][0]} ${pts[i][1]}`;
        return d + " Z";
    }
    readonly property var core: [root.w * 0.55, root.h * 0.6]

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.hairlineStrong, 0.85)
            strokeWidth: 1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: root.h
                GradientStop {
                    position: 0
                    color: Theme.asMain(Qt.rgba(0.11, 0.24, 0.29, Math.max(0.8, Theme.glassAlpha + 0.25)))
                }
                GradientStop {
                    position: 0.5
                    color: Theme.asMain(Qt.rgba(0.05, 0.11, 0.14, Math.max(0.82, Theme.glassAlpha + 0.27)))
                }
                GradientStop {
                    position: 1
                    color: Theme.asMain(Qt.rgba(0.03, 0.07, 0.09, Math.max(0.84, Theme.glassAlpha + 0.29)))
                }
            }
            PathSvg {
                path: root.poly(root.points)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.accent, 0.13)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: {
                    const p = root.points, c = root.core;
                    let d = "";
                    for (let i = 0; i < p.length; i += 2)
                        d += `M ${p[i][0]} ${p[i][1]} L ${c[0]} ${c[1]} `;
                    return d;
                }
            }
        }
        ShapePath {
            strokeColor: Theme.asMain(Qt.rgba(0.86, 0.97, 1.0, 0.8))
            strokeWidth: 1
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: {
                    const p = root.points;
                    let d = `M ${p[0][0]} ${p[0][1] + 0.5}`;
                    for (let i = 1; i <= root.rimTo; i++)
                        d += ` L ${p[i][0]} ${p[i][1] + 0.5}`;
                    return d;
                }
            }
        }
    }

    // Stars, planes that catch the light, a gleam and a light on the rim.
    ShaderEffect {
        anchors.fill: parent
        visible: Settings.o.barSky > 0
        opacity: Math.min(1, Settings.o.barSky / 100)
        readonly property vector2d size: Qt.vector2d(width, height)
        readonly property real tip: root.tip
        readonly property real cut: root.cut
        readonly property real kind: ["start", "prism", "mid", "end"].indexOf(root.kind)
        readonly property real seed: root.seed
        readonly property real t: root.sparkling ? AmbientClock.t : 7
        readonly property real bass: root.bass
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        fragmentShader: Qt.resolvedUrl("../shaders/shard.frag.qsb")
    }

    Star {
        id: spark
        visible: root.glint
        x: root.points[root.glintAt][0] - width / 2
        y: root.points[root.glintAt][1] - height / 2
        size: 13
        stretchY: 1.6
        color: "white"
        glow: 1
        // About every 6 s on the ambient clock: an 80 ms flare and a 0.5 s
        // fade, each shard at its own moment.
        readonly property real u: root.sparkling ? AmbientClock.flashAt(AmbientClock.t, 6, 0.58, root.seed) : -1
        opacity: spark.u < 0 ? 0.55 : (spark.u < 0.138 ? 0.55 + 0.45 * spark.u / 0.138 : 1 - 0.45 * AmbientClock.easeOut((spark.u - 0.138) / 0.862))
    }
    readonly property bool sparkling: root.visible && root.glint && Theme.live && !ShellState.coveredOutputs.includes(root.Screen.name)
    // Shards flare apart: a number from where the shard sits.
    readonly property real seed: Math.abs(Math.sin((root.x + 1) * 0.071 + root.width * 0.013 + root.kind.length)) % 1
    onSparklingChanged: AmbientClock.hold(root, root.sparkling)
    Component.onCompleted: AmbientClock.hold(root, root.sparkling)
    Component.onDestruction: AmbientClock.hold(root, false)
}
