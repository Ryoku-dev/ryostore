import QtQuick
import QtQuick.Shapes

// The Terminal star of the game, drawn in detail: a four-point star with
// full, pinched arms, filled from a white-hot core through gold to amber
// tips (or the colours of another look, see StarTones), with brush strokes
// of light along the arms and two swirling tails that hug the top and the
// left arm. Drawn once: everything that moves it (turning, breathing,
// beating) is a transform or an opacity on the item.
Item {
    id: root

    // Width in pixels; the height is size * stretchY.
    property real size: 24
    property real stretchY: 1.3
    property var tone: StarTones.of("gold")
    property bool tails: true
    property bool streaks: true
    // 0..1: a soft halo behind the star.
    property real glow: 0
    // 0..1: the small white-hot glow in the middle.
    property real core: 0.9

    implicitWidth: root.size
    implicitHeight: root.size * root.stretchY

    Glow {
        visible: root.glow > 0
        anchors.centerIn: parent
        width: root.size * 1.9
        height: width
        color: root.tone.glow
        strength: 0.55 * Math.min(1, root.glow)
    }

    Shape {
        width: 100
        height: 100
        anchors.centerIn: parent
        preferredRendererType: Shape.CurveRenderer
        transform: Scale {
            origin.x: 50
            origin.y: 50
            xScale: root.size / 100
            yScale: root.size * root.stretchY / 100
        }

        // The tails: one off the top arm curling right, its mirror off the
        // left arm curling down, as in the game's emblem.
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 50
                centerY: 50
                centerRadius: 50
                focalX: 50
                focalY: 50
                GradientStop {
                    position: 0.3
                    color: root.tone.mid
                }
                GradientStop {
                    position: 0.7
                    color: root.tone.deep
                }
                GradientStop {
                    position: 1
                    color: root.tone.edge
                }
            }
            PathSvg {
                path: root.tails ? "M52 4C70 4 84 18 66 40C72 22 66 12 52 4Z M4 52C4 70 18 84 40 66C22 72 12 66 4 52Z" : "M50 50Z"
            }
        }

        // The star.
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: 50
                centerY: 50
                centerRadius: 50
                focalX: 50
                focalY: 50
                GradientStop {
                    position: 0
                    color: root.tone.core
                }
                GradientStop {
                    position: 0.07
                    color: root.tone.core
                }
                GradientStop {
                    position: 0.24
                    color: root.tone.mid
                }
                GradientStop {
                    position: 0.55
                    color: root.tone.deep
                }
                GradientStop {
                    position: 1
                    color: root.tone.edge
                }
            }
            PathSvg {
                path: "M50 0C53 34 66 47 100 50C66 53 53 66 50 100C47 66 34 53 0 50C34 47 47 34 50 0Z"
            }
        }

        // Brush strokes of light along the arms.
        ShapePath {
            strokeColor: root.streaks ? Qt.rgba(1, 1, 1, 0.5) : "transparent"
            strokeWidth: 2.4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: "M51 9C52 28 53 40 55 60 M47 22C48 36 46 52 44 72 M14 51C32 50 44 47 64 46"
            }
        }
    }

    // The white-hot core. Its strength is fixed and `core` sets its opacity:
    // a breathing core then costs an opacity change per frame, not a new
    // gradient.
    Glow {
        visible: root.core > 0
        anchors.centerIn: parent
        width: root.size * 0.34
        height: width
        color: root.tone.core
        strength: 0.8
        core: 0.25
        opacity: Math.min(1, root.core)
    }
}
