import QtQuick
import QtQuick.Shapes

// The four-point flare of Wuthering Waves' effects: thin pinched arms that
// reach 0.8 of the half size, a small core. stretchY > 1 lengthens the
// vertical arms, like the game's resonance flare (2x). glow adds a soft halo.
Item {
    id: root

    property color color: Theme.accent
    property real size: 8
    property real stretchY: 1
    property real glow: 0

    implicitWidth: root.size
    implicitHeight: root.size * root.stretchY

    Rectangle {
        // A dark halo on snow would be a smudge.
        visible: root.glow > 0 && !Theme.light
        anchors.centerIn: parent
        width: root.size * 1.3
        height: width
        radius: width / 2
        opacity: Math.min(1, root.glow)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.rgba(root.color.r, root.color.g, root.color.b, 0.45)
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }

    Shape {
        width: 20
        height: 20
        anchors.centerIn: parent
        transform: Scale {
            origin.x: 10
            origin.y: 10
            xScale: root.size / 20
            yScale: root.size * root.stretchY / 20
        }
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            // Cubic arms that hug the axes: tips at the edges, core ~1/5.
            PathSvg {
                path: "M10 0C10.3 8 12 9.7 20 10C12 10.3 10.3 12 10 20C9.7 12 8 10.3 0 10C8 9.7 9.7 8 10 0Z"
            }
        }
    }
}
