import QtQuick

// Touch feedback in the game's manner: where you press, a thin ring of light
// spreads and fades, with a soft flash at its centre. A diamond outline
// instead of a ring for square controls. burst(x, y) plays it once; nothing runs between presses.
Item {
    id: root

    property color color: Theme.select
    // Final diameter of the ring.
    property real size: 46
    property bool diamond: false

    anchors.fill: parent

    function burst(px, py) {
        if (Theme.k <= 0)
            return;
        ring.x = px - ring.width / 2;
        ring.y = py - ring.height / 2;
        flash.x = px - flash.width / 2;
        flash.y = py - flash.height / 2;
        anim.restart();
    }

    function burstCentre() {
        root.burst(root.width / 2, root.height / 2);
    }

    Rectangle {
        id: flash
        width: root.size * 0.7
        height: width
        radius: width / 2
        opacity: 0
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(root.color, 0.34)
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }

    Rectangle {
        id: ring
        width: root.size
        height: width
        radius: root.diamond ? 0 : width / 2
        rotation: root.diamond ? 45 : 0
        antialiasing: true
        color: "transparent"
        border.width: 1.5
        border.color: root.color
        opacity: 0
        scale: 0.2
    }

    ParallelAnimation {
        id: anim

        NumberAnimation {
            property: "scale"
            target: ring
            from: 0.22
            to: 1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        SequentialAnimation {
            NumberAnimation {
                property: "opacity"
                target: ring
                from: 0
                to: 0.85
                duration: Math.max(1, Theme.t50)
            }
            NumberAnimation {
                property: "opacity"
                target: ring
                from: 0.85
                to: 0
                duration: Math.max(1, Theme.t500 - Theme.t50)
                easing.type: Easing.OutQuad
            }
        }
        SequentialAnimation {
            NumberAnimation {
                property: "opacity"
                target: flash
                from: 0
                to: 1
                duration: Math.max(1, Theme.t50)
            }
            NumberAnimation {
                property: "opacity"
                target: flash
                from: 1
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
        }
        NumberAnimation {
            property: "scale"
            target: flash
            from: 0.5
            to: 1.15
            duration: Math.max(1, Theme.t300)
            easing.type: Easing.OutCubic
        }
    }
}
