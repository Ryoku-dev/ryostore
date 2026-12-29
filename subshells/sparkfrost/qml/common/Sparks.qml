pragma ComponentBehavior: Bound

import QtQuick

// A small burst of four-point stars, the game's confirm flourish: a flare at
// the centre and a few sparks flying out and fading. Place it at the point
// (it has no size) and call burst(). Render thread only.
Item {
    id: root

    property color color: Theme.select
    property real spread: 20
    property real spark: 6
    property real flareSize: 16
    property int count: 4

    signal fire

    width: 0
    height: 0

    function burst() {
        if (Theme.k <= 0)
            return;
        root.fire();
        flareAnim.restart();
    }

    Star {
        id: flare
        x: -width / 2
        y: -height / 2
        size: root.flareSize
        stretchY: 1.6
        color: root.color
        glow: 1
        opacity: 0
    }

    ParallelAnimation {
        id: flareAnim

        SequentialAnimation {
            NumberAnimation {
                property: "opacity"
                target: flare
                from: 0
                to: 1
                duration: Math.max(1, Theme.t50)
            }
            NumberAnimation {
                property: "opacity"
                target: flare
                from: 1
                to: 0
                duration: Math.max(1, Theme.t500)
                easing.type: Easing.OutCubic
            }
        }
        NumberAnimation {
            property: "scale"
            target: flare
            from: 0.3
            to: 1.15
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
    }

    Repeater {
        model: root.count

        delegate: Star {
            id: s
            required property int index
            // Diagonals first, so four sparks read as an X around the flare.
            readonly property real angle: (s.index * 2 * Math.PI / root.count) + Math.PI / 4
            readonly property real dist: root.spread * (0.8 + 0.4 * ((s.index * 37) % 10) / 10)

            x: -width / 2
            y: -height / 2
            size: root.spark
            color: root.color
            opacity: 0

            Connections {
                target: root
                function onFire() {
                    fly.restart();
                }
            }

            ParallelAnimation {
                id: fly

                NumberAnimation {
                    property: "x"
                    target: s
                    from: -s.width / 2
                    to: -s.width / 2 + Math.cos(s.angle) * s.dist
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    property: "y"
                    target: s
                    from: -s.height / 2
                    to: -s.height / 2 + Math.sin(s.angle) * s.dist
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
                SequentialAnimation {
                    NumberAnimation {
                        property: "opacity"
                        target: s
                        from: 0
                        to: 1
                        duration: Math.max(1, Theme.t50)
                    }
                    NumberAnimation {
                        property: "opacity"
                        target: s
                        from: 1
                        to: 0
                        duration: Math.max(1, Theme.t500)
                        easing.type: Easing.InQuad
                    }
                }
                NumberAnimation {
                    property: "scale"
                    target: s
                    from: 1.2
                    to: 0.4
                    duration: Math.max(1, Theme.t500 + Theme.t50)
                    easing.type: Easing.InCubic
                }
            }
        }
    }
}
