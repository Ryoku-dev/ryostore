import QtQuick
import QtQuick.Shapes

// The blade of light that stands beside a chosen item: a thin lens of pale
// gold, bright in the middle, that breathes, with a star that climbs it.
Item {
    id: root

    property bool lit: true
    property color color: Theme.select

    implicitWidth: 10
    opacity: root.lit ? 1 : 0
    scale: root.lit ? 1 : 0.3
    transformOrigin: Item.Center
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t300
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.t500
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: 34
        height: parent.height * 0.8
        opacity: 0.10 + 0.06 * Math.sin(pulse.t * 2.1)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.5
                color: root.color
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                y1: 0
                y2: root.height
                GradientStop {
                    position: 0
                    color: Theme.alpha(root.color, 0)
                }
                GradientStop {
                    position: 0.5
                    color: root.color
                }
                GradientStop {
                    position: 1
                    color: Theme.alpha(root.color, 0)
                }
            }
            PathSvg {
                path: `M ${root.width / 2} 0 Q ${root.width / 2 + 3.4} ${root.height / 2} ${root.width / 2} ${root.height} Q ${root.width / 2 - 1.2} ${root.height / 2} ${root.width / 2} 0 Z`
            }
        }
    }
    Star {
        readonly property real u: (pulse.t * 0.22) % 1
        x: root.width / 2 - width / 2
        y: root.height * (0.92 - 0.84 * u) - height / 2
        size: 7
        stretchY: 1.7
        color: "white"
        opacity: Math.sin(u * Math.PI) * 0.9
    }
    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.lit
    }
}
