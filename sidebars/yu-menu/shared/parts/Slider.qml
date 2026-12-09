import QtQuick
import QtQuick.Shapes
import "../lib/draw.js" as Draw

// The style's slider: blocks and a marker, crystal shards, or a brush stroke.
// Drag, click or wheel. With `live` off (seeking) the value is only reported
// when the pointer is released.
Item {
    id: root

    property var look
    property real value: 0
    property bool usable: true
    property bool live: true
    property real step: 0.05
    signal moved(real value)

    readonly property real inset: root.look.brutal ? 3 : root.look.galdr ? 8 : 8
    // a value set from outside (the wheel, a click, the player) glides to its
    // place; under the pointer it follows at once
    property real eased: Math.max(0, Math.min(1, root.value))
    Behavior on eased {
        enabled: !drag.pressed && root.visible && root.look.lively
        NumberAnimation { duration: root.look.moveMs; easing.type: root.look.ease }
    }
    readonly property real shown: drag.pressed ? drag.held : root.eased
    // 0 to 1 while the pointer is on the handle's track or holds it: the
    // handle grows a little, in the style's way
    property real grip: root.usable && (drag.pressed || drag.containsMouse) ? 1 : 0
    Behavior on grip {
        enabled: root.visible
        NumberAnimation { duration: root.look.brutal ? 70 : root.look.hoverMs; easing.type: root.look.ease }
    }
    // the marker's centre
    readonly property real knob: root.inset + root.shown * Math.max(0, root.width - 2 * root.inset)

    function at(x) {
        return Math.max(0, Math.min(1, (x - root.inset) / Math.max(1, root.width - 2 * root.inset)));
    }
    function nudge(direction) {
        if (root.usable)
            root.moved(Math.max(0, Math.min(1, root.value + direction * root.step)));
    }

    implicitHeight: 24
    opacity: root.usable ? 1 : 0.45

    Loader {
        anchors.fill: parent
        sourceComponent: root.look.brutal ? blocks : root.look.galdr ? shards : brush
    }

    Component {
        id: blocks
        Item {
            Mark {
                d: Draw.segments(root.width, 0, root.knob - 4, 7, 10, 6, 3, 0)
                fill: root.look.accent
            }
            Mark {
                d: Draw.segments(root.width, root.knob + 4, root.width, 7, 10, 6, 3, 0)
                fill: root.look.faint
            }
            Rectangle {
                x: root.knob - 2.5; y: 1 - 2 * root.grip
                width: 5; height: 22 + 4 * root.grip
                color: root.look.text
            }
            Rectangle {
                x: root.knob - 5 - root.grip; y: -1 - 2 * root.grip
                width: 10 + 2 * root.grip; height: 6
                color: root.look.accentText
            }
        }
    }

    Component {
        id: shards
        Item {
            id: shardFace
            readonly property var gem: Draw.crystal(root.knob, 12, 17 + 3 * root.grip, 25 + 4 * root.grip)
            Shape {
                preferredRendererType: Shape.CurveRenderer
                visible: root.knob > 10
                ShapePath {
                    strokeColor: "transparent"
                    strokeWidth: -1
                    fillGradient: LinearGradient {
                        x1: 0; y1: 0; x2: Math.max(1, root.knob); y2: 0
                        GradientStop { position: 0; color: root.look.alpha(root.look.accent, 0.32) }
                        GradientStop { position: 1; color: root.look.accent }
                    }
                    PathSvg { path: Draw.segments(root.width - 4, 0, root.knob - 7, 7, 10, 7, 3, 4) }
                }
            }
            Mark {
                d: Draw.segments(root.width - 4, root.knob + 7, root.width - 4, 7, 10, 7, 3, 4)
                fill: root.look.alpha(root.look.text, 0.12)
            }
            Mark {
                d: Draw.ticks(root.width - 2, Math.max(20, (root.width - 2) / 6), 20, 4)
                fill: root.look.alpha(root.look.text, 0.26)
            }
            Mark { d: shardFace.gem.body; fill: root.look.accent }
            Mark { d: shardFace.gem.facets; stroke: root.look.surface; line: 1 }
        }
    }

    Component {
        id: brush
        Item {
            Mark {
                d: Draw.stroke(root.knob, root.width, 12, 2.4, 0.8, 7)
                fill: root.look.alpha(root.look.text, 0.2)
            }
            Mark {
                d: Draw.stroke(6, root.knob * 0.86, 6.5, 1.6, 0.6, 4)
                fill: root.look.alpha(root.look.text, 0.34)
            }
            Mark {
                d: Draw.stroke(5, root.knob - 3, 12.5, 8.5, 3.6, 2)
                fill: root.look.alpha(root.look.text, 0.93)
            }
            Mark {
                d: Draw.blob(root.knob, 12.5, 13.5 + 3 * root.grip, 11, 0.3)
                fill: root.look.alpha(root.look.text, 0.14 + 0.06 * root.grip)
            }
            Mark { d: Draw.blob(root.knob + 0.5, 12.5, 7.2 + 1.4 * root.grip, 5, 0.36); fill: root.look.text }
            Mark {
                d: Draw.circle(root.knob + 12, 3, 1.7) + Draw.circle(root.knob + 14, 17, 0.9)
                fill: root.look.alpha(root.look.text, 0.8)
            }
        }
    }

    MouseArea {
        id: drag
        property real held: 0
        anchors.fill: parent
        anchors.topMargin: -4
        anchors.bottomMargin: -4
        enabled: root.usable
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => {
            held = root.at(mouse.x);
            if (root.live)
                root.moved(held);
        }
        onPositionChanged: mouse => {
            if (!pressed)
                return;
            held = root.at(mouse.x);
            if (root.live)
                root.moved(held);
        }
        onReleased: root.moved(held)
        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0)
                root.nudge(wheel.angleDelta.y > 0 ? 1 : -1);
        }
    }
}
