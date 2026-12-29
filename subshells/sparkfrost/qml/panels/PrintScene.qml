pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"

// The Ryoku edition's own banner, for when no picture is chosen: a coloured
// woodblock print of a low sun, a snow-capped mountain, a sea and a gate.
// The engraving (engraving.frag) is cut from its light; the box shows its
// colours. The light on the water and the clouds move.
Item {
    id: root

    property bool running: true
    readonly property real u: root.width / 164
    readonly property real sea: root.height * 0.60

    clip: true

    Pulse {
        id: drift
        anchors.fill: parent
        want: root.running
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#0b1326"
            }
            GradientStop {
                position: 0.30
                color: "#2b3558"
            }
            GradientStop {
                position: 0.60
                color: "#94604f"
            }
        }
    }
    // The glow about the sun, then the sun, cut by the evening's bars.
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: root.width * 0.64
                centerY: root.height * 0.33
                focalX: centerX
                focalY: centerY
                centerRadius: 84 * root.u
                GradientStop {
                    position: 0
                    color: "#a8ffd7a0"
                }
                GradientStop {
                    position: 0.35
                    color: "#48f0a878"
                }
                GradientStop {
                    position: 1
                    color: "#00c98a6a"
                }
            }
            PathRectangle {
                width: root.width
                height: root.height
            }
        }
    }
    Item {
        x: root.width * 0.64 - width / 2
        y: root.height * 0.33 - height / 2
        width: 50 * root.u
        height: width
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "#ffe2b0"
            border.width: 1.5 * root.u
            border.color: "#e2342a"
        }
        Repeater {
            model: 3
            delegate: Rectangle {
                id: bar
                required property int index
                readonly property real at: [0.50, 0.68, 0.84][bar.index]
                readonly property real half: Math.sqrt(Math.max(0, 0.25 - Math.pow(bar.at - 0.5, 2))) * parent.width
                x: parent.width / 2 - bar.half
                y: parent.height * bar.at
                width: 2 * bar.half
                height: (2.5 + bar.index) * root.u
                color: "#3a1420"
            }
        }
    }
    // Clouds in long bands.
    Repeater {
        model: 4
        delegate: Rectangle {
            id: cloud
            required property int index
            width: (70 + 26 * (cloud.index % 3)) * root.u
            height: (4 + cloud.index % 2 * 3) * root.u
            radius: height / 2
            x: ((cloud.index * 61 + drift.t * (1.2 + cloud.index * 0.5)) % 260 - 90) * root.u
            y: root.height * [0.12, 0.20, 0.42, 0.50][cloud.index]
            color: ["#7f86a8", "#a99aa6", "#f0c8a0", "#ffdcb8"][cloud.index]
            opacity: 0.75
        }
    }
    // The mountain: a lit side, a shaded side and its snow.
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        component Side: ShapePath {
            property string d
            strokeColor: "transparent"
            PathSvg {
                path: d
            }
        }
        Side {
            fillGradient: LinearGradient {
                y1: root.height * 0.30
                y2: root.sea
                GradientStop {
                    position: 0
                    color: "#5a6a98"
                }
                GradientStop {
                    position: 1
                    color: "#1a2038"
                }
            }
            d: `M ${-30 * root.u} ${root.sea} Q ${22 * root.u} ${root.height * 0.50} ${46 * root.u} ${root.height * 0.30} L ${56 * root.u} ${root.height * 0.30} Q ${84 * root.u} ${root.height * 0.50} ${142 * root.u} ${root.sea} Z`
        }
        Side {
            fillColor: "#0c1022"
            d: `M ${-30 * root.u} ${root.sea} Q ${22 * root.u} ${root.height * 0.50} ${46 * root.u} ${root.height * 0.30} L ${50 * root.u} ${root.height * 0.36} L ${42 * root.u} ${root.height * 0.46} L ${52 * root.u} ${root.sea} Z`
        }
        Side {
            fillColor: "#fff2e0"
            d: `M ${46 * root.u} ${root.height * 0.30} L ${56 * root.u} ${root.height * 0.30} Q ${63 * root.u} ${root.height * 0.36} ${71 * root.u} ${root.height * 0.42} L ${63 * root.u} ${root.height * 0.405} L ${60 * root.u} ${root.height * 0.445} L ${54 * root.u} ${root.height * 0.40} L ${49 * root.u} ${root.height * 0.43} L ${50 * root.u} ${root.height * 0.36} Z`
        }
    }
    // The sea, with the sun's road on it.
    Rectangle {
        y: root.sea
        width: parent.width
        height: parent.height - y
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#8a6a68"
            }
            GradientStop {
                position: 0.25
                color: "#28365a"
            }
            GradientStop {
                position: 1
                color: "#070c1a"
            }
        }
    }
    Repeater {
        model: 9
        delegate: Rectangle {
            id: glint
            required property int index
            readonly property real wave: Math.sin(drift.t * 0.9 + glint.index * 1.9)
            width: (52 - glint.index * 3 + 14 * glint.wave) * root.u
            height: (1.6 + glint.index * 0.42) * root.u
            radius: height / 2
            x: root.width * 0.64 - width / 2 + 5 * root.u * Math.sin(drift.t * 0.6 + glint.index * 2.4)
            y: root.sea + (3 + glint.index * 7.6) * root.u
            color: "#ffd9a4"
            opacity: 0.95 - glint.index * 0.07
        }
    }
    // The gate, standing in the water.
    Item {
        x: 14 * root.u
        y: root.height * 0.52
        width: 46 * root.u
        height: 52 * root.u
        component Beam: Rectangle {
            color: "#d8402e"
            border.width: 1
            border.color: "#ffc9a0"
        }
        Beam {
            x: 7 * root.u
            y: 5 * root.u
            width: 5 * root.u
            height: parent.height - y
        }
        Beam {
            x: 34 * root.u
            y: 5 * root.u
            width: 5 * root.u
            height: parent.height - y
        }
        Beam {
            x: 3 * root.u
            y: 14 * root.u
            width: 40 * root.u
            height: 4 * root.u
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: "#ffc9a0"
                strokeWidth: 1
                fillColor: "#e2442f"
                PathSvg {
                    path: `M ${-3 * root.u} ${-2 * root.u} Q ${23 * root.u} ${5 * root.u} ${49 * root.u} ${-2 * root.u} L ${46 * root.u} ${6 * root.u} Q ${23 * root.u} ${9 * root.u} ${0} ${6 * root.u} Z`
                }
            }
        }
    }
}
