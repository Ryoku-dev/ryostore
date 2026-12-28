pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The Terminal button, after the game's star emblem: a gold four-point star
// with a white-hot core, brush strokes of light and two swirling tails, on a
// dark disc inside a thin ring and a ring of fine dots (marked left, right
// and below). A small moon goes round the inner ring, sparks circle the
// star, a light runs round the dots, the halo breathes and now and then a
// glint flares across the star. Hovering lights it up and speeds it all up;
// a click sends two shockwaves and a burst of sparks and spins the star once.
// With music playing it can beat on the bass.
//
// Every part is chosen in Settings → Bar → Star. Everything moves on the
// ambient clock (one tick for the whole shell, not every refresh of the
// screen); in game mode or with animations off it stands still.
Item {
    id: root

    property var screen: null
    // In the settings preview a click only plays the effect.
    property bool preview: false
    property string look: Settings.o.starLook
    property string rings: Settings.o.starRings

    readonly property bool open: ShellState.openPanel === "terminal" && ShellState.panelScreen === root.screen
    readonly property bool alive: root.visible && Theme.live && !ShellState.coveredOutputs.includes(root.Screen.name)
    readonly property bool hot: root.open || mouse.containsMouse
    readonly property real s: Math.max(30, Math.min(46, Settings.o.starSize))
    readonly property real c: root.s / 2
    // The aurora's hues move slowly: a new tone twice a second is plenty, and
    // every other frame leaves the gradients alone.
    readonly property real auroraT: root.look === "aurora" ? Math.floor(AmbientClock.t * 2) / 2 : 0
    readonly property var tone: root.look === "aurora" ? StarTones.aurora(root.auroraT) : StarTones.of(root.look)
    readonly property real glowK: Math.max(0, Math.min(1, Settings.o.starGlow / 100))
    readonly property real speedK: Math.max(0.1, Settings.o.starSpeed / 100)
    readonly property bool dots: root.rings === "both" || root.rings === "dots"
    readonly property bool line: root.rings === "both" || root.rings === "line"

    // Motion time: seconds on the ambient clock, sped up by the speed
    // setting and by hovering. Every ring, moon and spark turns on it.
    property real phase: 0
    property real lastT: -1
    property real boost: root.hot ? 2.6 : 1
    readonly property real breath: 0.78 + 0.22 * Math.sin(root.phase * 2 * Math.PI / 3.6)

    // The bass of what plays, 0..1, rising at once and falling softly.
    readonly property bool listening: root.alive && Settings.o.starMusic && Media.playing
    property real beat: 0

    signal burst

    implicitWidth: root.s
    implicitHeight: root.s

    Behavior on boost {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }

    onAliveChanged: {
        AmbientClock.hold(root, root.alive);
        root.lastT = -1;
    }
    onListeningChanged: {
        Cava.watch(root.listening);
        if (!root.listening)
            root.beat = 0;
    }
    Component.onCompleted: {
        AmbientClock.hold(root, root.alive);
        if (root.listening)
            Cava.watch(true);
    }
    Component.onDestruction: {
        AmbientClock.hold(root, false);
        if (root.listening)
            Cava.watch(false);
    }

    Connections {
        target: AmbientClock
        enabled: root.alive

        function onTChanged() {
            const t = AmbientClock.t;
            let dt = root.lastT < 0 ? 0 : t - root.lastT;
            if (dt < 0)
                dt += 3600;
            root.lastT = t;
            root.phase = (root.phase + Math.min(0.25, dt) * root.speedK * root.boost) % 3600;
            if (root.listening) {
                const l = Cava.levels;
                const n = Math.min(4, l.length);
                let bass = 0;
                for (let i = 0; i < n; i++)
                    bass += l[i];
                bass = n > 0 ? bass / n : 0;
                root.beat = Math.max(bass, root.beat * 0.8);
            }
        }
    }

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: I18n.t("terminal")
    Keys.onReturnPressed: root.activate()

    function activate() {
        root.burst();
        if (!root.preview)
            ShellState.toggle("terminal", root.screen, root.mapToItem(null, root.width / 2, 0).x);
    }

    // ── The halo: breathes, brighter when lit, swells on the beat.
    Glow {
        anchors.centerIn: parent
        width: root.s * 1.6
        height: width
        color: root.tone.glow
        strength: 0.55
        core: 0.12
        opacity: Math.min(1, root.glowK * (root.hot ? 1 : 0.6) * root.breath + root.beat * 0.55)
        scale: 1 + root.beat * 0.3
    }

    // ── The dark disc.
    Rectangle {
        visible: Settings.o.starDisc
        anchors.centerIn: parent
        width: root.s - 2
        height: width
        radius: width / 2
        border.width: 1
        border.color: Theme.alpha(root.tone.ring, 0.16)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.raised, 0.92)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.deepest, 0.94)
            }
        }
    }

    // ── The ring of fine dots, slowly turning; four brighter ones. The dots
    // keep fixed opacities; the ring as a whole brightens on hover and on the
    // beat (one opacity, not 48 bindings a frame).
    Item {
        visible: root.dots
        anchors.centerIn: parent
        width: root.s
        height: root.s
        rotation: root.phase / 40 * 360 % 360
        opacity: Math.min(1, (root.hot ? 1 : 0.74) + root.beat * 0.35)

        Repeater {
            model: 48

            Rectangle {
                required property int index
                readonly property real a: index / 48 * 2 * Math.PI
                readonly property real r: root.c - 1.6
                width: index % 12 === 0 ? 1.8 : 1.15
                height: width
                radius: width / 2
                x: root.c + r * Math.cos(a) - width / 2
                y: root.c + r * Math.sin(a) - height / 2
                color: root.tone.ring
                opacity: index % 12 === 0 ? 1 : 0.62
            }
        }
    }

    // A light running round the dots: a head and a fading tail.
    Item {
        visible: root.dots && Settings.o.starMotes > 0
        anchors.centerIn: parent
        width: root.s
        height: root.s
        rotation: root.phase / 9 * 360 % 360

        Repeater {
            model: 7

            Rectangle {
                required property int index
                readonly property real a: -index * 0.075
                readonly property real r: root.c - 1.6
                width: 2.2 - index * 0.18
                height: width
                radius: width / 2
                x: root.c + r * Math.cos(a) - width / 2
                y: root.c + r * Math.sin(a) - height / 2
                color: index === 0 ? root.tone.core : root.tone.ring
                opacity: (1 - index / 7) * 0.95
            }
        }
    }

    // ── The thin ring, with its marks left, right and below.
    Rectangle {
        visible: root.line
        anchors.centerIn: parent
        width: root.s - 9
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(root.tone.ring, root.hot ? 0.8 : 0.5)
    }
    Repeater {
        model: root.line ? [0, 90, 180] : []

        Rectangle {
            required property var modelData
            readonly property real a: modelData * Math.PI / 180
            readonly property real r: (root.s - 9) / 2
            width: modelData === 90 ? 3.4 : 2.6
            height: width
            rotation: 45
            antialiasing: true
            x: root.c + r * Math.cos(a) - width / 2
            y: root.c + r * Math.sin(a) - height / 2
            color: root.tone.ring
        }
    }

    // ── The inner ring and its moon.
    Rectangle {
        anchors.centerIn: parent
        width: root.s * 0.62
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(root.tone.ring, 0.16)
    }
    Item {
        anchors.centerIn: parent
        width: root.s * 0.62
        height: width
        rotation: (root.phase / 12 * 360 + 300) % 360

        Rectangle {
            x: parent.width / 2 - width / 2
            y: -width / 2
            width: Math.max(4, root.s * 0.1)
            height: width
            radius: width / 2
            color: Theme.alpha(Theme.deepest, 0.6)
            border.width: 1
            border.color: Theme.alpha(root.tone.ring, 0.85)
        }
    }

    // ── Sparks circling the star, each at its own distance and pace,
    // twinkling as they go.
    Repeater {
        model: Math.max(0, Math.min(8, Settings.o.starMotes))

        Item {
            id: mote
            required property int index
            readonly property real r: root.s * (0.2 + (index * 0.37 % 1) * 0.16)
            readonly property real period: 5 + (index * 2.3 % 8)
            readonly property real dir: index % 2 === 0 ? 1 : -1
            anchors.centerIn: parent
            width: root.s
            height: root.s
            rotation: (mote.dir * root.phase / mote.period * 360 + index * 97) % 360

            Rectangle {
                readonly property real sz: 1.4 + (mote.index * 0.61 % 1)
                x: root.c + mote.r - sz / 2
                y: root.c - sz / 2
                width: sz
                height: sz
                radius: sz / 2
                color: root.tone.core
                opacity: 0.35 + 0.65 * Math.abs(Math.sin(root.phase * (1.3 + mote.index * 0.21) + mote.index))
            }
        }
    }

    // ── The star, rocking gently; it spins once on a click.
    Item {
        anchors.centerIn: parent
        width: root.s
        height: root.s
        rotation: Math.sin(root.phase * 2 * Math.PI / 7) * 6

        Item {
            id: flourish
            anchors.fill: parent

            StarGlyph {
                anchors.centerIn: parent
                size: root.s * 0.6
                stretchY: 1.3
                rotation: -4
                tone: root.tone
                tails: Settings.o.starTails
                core: 0.75 + 0.25 * root.breath
                scale: mouse.pressed ? 0.9 : (root.hot ? 1.07 : 1) + root.beat * 0.08

                Behavior on scale {
                    enabled: !root.listening
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }

    // ── A glint flaring across the star now and then: a white star and
    // two long thin rays.
    // About every 5 s (at speed 100) on the ambient clock: a 0.11 s rise and
    // a 0.65 s fade.
    readonly property real glintU: root.alive && Settings.o.starGlint ? AmbientClock.flashAt(AmbientClock.t * root.speedK, 5.3, 0.76, 0.37) : -1
    Item {
        id: glint
        readonly property real rise: 0.145
        anchors.centerIn: parent
        width: root.s
        height: root.s
        rotation: -4
        opacity: root.glintU < 0 ? 0 : (root.glintU < glint.rise ? 0.85 * AmbientClock.easeOut(root.glintU / glint.rise) : 0.85 * (1 - AmbientClock.easeOut((root.glintU - glint.rise) / (1 - glint.rise))))
        scale: root.glintU < 0 ? 0.6 : 0.6 + 0.52 * AmbientClock.easeOut(root.glintU / glint.rise)

        Rectangle {
            anchors.centerIn: parent
            width: root.s * 1.25
            height: 1
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: "white"
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
        Rectangle {
            anchors.centerIn: parent
            width: 1
            height: root.s * 1.25
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: "white"
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
        StarGlyph {
            anchors.centerIn: parent
            size: root.s * 0.6
            stretchY: 1.3
            tone: StarTones.of("silver")
            tails: false
            streaks: false
            core: 1
        }
    }

    // ── A click: two shockwaves, a burst of sparks, one turn of the star.
    Repeater {
        model: 2

        Rectangle {
            id: wave
            required property int index
            anchors.centerIn: parent
            width: root.s - 6
            height: width
            radius: width / 2
            color: "transparent"
            border.width: wave.index === 0 ? 1.5 : 1
            border.color: wave.index === 0 ? root.tone.glow : root.tone.ring
            opacity: 0

            Connections {
                target: root
                function onBurst() {
                    waveAnim.restart();
                }
            }
            SequentialAnimation {
                id: waveAnim

                PauseAnimation {
                    duration: wave.index * 130
                }
                ParallelAnimation {
                    NumberAnimation {
                        property: "scale"
                        target: wave
                        from: 0.6
                        to: wave.index === 0 ? 2.0 : 2.6
                        duration: Math.max(1, Theme.t500)
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        property: "opacity"
                        target: wave
                        from: 0.95
                        to: 0
                        duration: Math.max(1, Theme.t500)
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
    Repeater {
        model: 10

        Item {
            id: spark
            required property int index
            readonly property real a: spark.index / 10 * 2 * Math.PI + 0.3
            readonly property real reach: root.s * (0.62 + (spark.index % 3) * 0.12)
            x: root.c - width / 2
            y: root.c - height / 2
            width: 5
            height: 5
            opacity: 0

            Star {
                anchors.centerIn: parent
                size: spark.index % 2 === 0 ? 5 : 3.5
                color: spark.index % 3 === 0 ? root.tone.core : root.tone.mid
            }

            Connections {
                target: root
                function onBurst() {
                    sparkAnim.restart();
                }
            }
            ParallelAnimation {
                id: sparkAnim

                NumberAnimation {
                    property: "x"
                    target: spark
                    from: root.c - spark.width / 2
                    to: root.c - spark.width / 2 + spark.reach * Math.cos(spark.a)
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    property: "y"
                    target: spark
                    from: root.c - spark.height / 2
                    to: root.c - spark.height / 2 + spark.reach * Math.sin(spark.a)
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    property: "opacity"
                    target: spark
                    from: 1
                    to: 0
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.InQuad
                }
            }
        }
    }
    NumberAnimation {
        property: "rotation"
        id: spinOnce
        target: flourish
        from: 0
        to: 360
        duration: Math.max(1, Math.round(760 * Theme.k))
        easing.type: Easing.OutCubic
    }
    Connections {
        target: root
        function onBurst() {
            if (Theme.k > 0)
                spinOnce.restart();
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: {
            if (!root.preview)
                ShellState.expect("terminal", root.screen, mouse.containsMouse);
        }
        onClicked: root.activate()
    }
}
