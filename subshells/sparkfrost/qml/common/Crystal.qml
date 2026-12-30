import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

// An ice plate: two cut corners, a cooler lighter top fading into the glass,
// a bright frost rim along the top edge, grain and frost along the edges, and
// now and then a slow beam of light through it. Hyprland blurs what is behind.
// One shader draws all of it, so a plate costs no offscreen layers, and
// nothing animates between beams.
//
// bloom() plays the opening: a four-point flare at the anchor, frost growing
// in from the edges and corners (1.4 s), and two points of light running
// round the outline (1 s).
Item {
    id: root

    property real cut: 8
    property color tint: Theme.glass
    property color tintTop: Theme.glassTop
    property bool sweep: Settings.o.lightSweep && Theme.live
    property bool frosted: true
    property bool glowEdge: false
    // 0..1 along the top edge: where the panel opened from.
    property real anchor: 0.5
    // A picture or GIF on the glass, under the plate's contents (Settings →
    // Appearance), cut to the plate; it moves only while artPlay allows.
    property url art: ""
    property real artOpacity: 0.3
    property bool artPlay: false
    // The living scene under the glass (Settings → Animations): on, with
    // this plate's own sky. The glass over it thins so the scene shows.
    property bool scene: false
    property real sceneSeed: 0.3
    property bool sceneMirrored: false
    property alias sceneCentred: sky.centred
    property bool constellation: true
    property alias sceneAim: sky.aim
    property alias sceneRunning: sky.running
    readonly property bool staged: root.scene && Settings.o.scenes && !ShellState.safe

    // Settings → Animations → Panel plates: each opening effect on or off,
    // the opening's own speed on top of the global one.
    readonly property real openK: Theme.k * 100 / Math.max(25, Settings.o.plateOpenSpeed)

    function bloom() {
        if (root.staged)
            sky.open();
        if (Theme.k <= 0) {
            plate.growth = 1;
            return;
        }
        plate.growth = Settings.o.plateGrow ? 0 : 1;
        plate.runner = -1;
        flare.opacity = 0;
        opening.restart();
    }

    onSweepChanged: {
        if (!root.sweep)
            plate.beam = -1;
    }

    Scene {
        id: sky
        anchors.fill: parent
        visible: root.staged
        cut: root.cut
        seed: root.sceneSeed
        mirrored: root.sceneMirrored
        constellation: root.constellation
        opacity: Math.min(0.97, root.tint.a + 0.03)
    }

    // Without a graphics card (Qt's software renderer) no shader draws: a
    // plain plate, so the words stay readable.
    Rectangle {
        anchors.fill: parent
        visible: GraphicsInfo.api === GraphicsInfo.Software
        color: Theme.alpha(Theme.deepest, 0.94)
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    ShaderEffect {
        id: plate

        anchors.fill: parent

        readonly property vector2d size: Qt.vector2d(plate.width, plate.height)
        readonly property real cut: root.cut
        readonly property real grain: root.frosted ? Theme.grain : 0
        property real beam: -1
        readonly property real glowEdge: root.glowEdge ? 1 : 0
        property real growth: 1
        property real runner: -1
        readonly property real anchor: root.anchor
        readonly property color tint: root.staged ? Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0.10) : root.tint
        readonly property color tintTop: root.staged ? Qt.rgba(root.tintTop.r, root.tintTop.g, root.tintTop.b, 0.14) : root.tintTop
        readonly property color hair: Theme.hairlineStrong
        readonly property color rim: Qt.rgba(Theme.rim.r, Theme.rim.g, Theme.rim.b, Math.min(1, Theme.rim.a * Settings.o.plateRim / 100))
        readonly property real beamStrength: Settings.o.sweepStrength / 100
        readonly property color beamColor: /^#[0-9a-fA-F]{6}$/.test(Settings.o.sweepColor) ? Settings.o.sweepColor : "transparent"
        readonly property color accent: Theme.accent
        readonly property real ice: Theme.ryoku ? 0 : 1
        readonly property real day: Theme.light ? 1 : 0

        fragmentShader: Qt.resolvedUrl("../shaders/crystal.frag.qsb")

    }

    // The picture sits on the glass, under everything the plate holds:
    // its strength is what the setting says, whatever the tint.
    Item {
        id: artBox
        anchors.fill: parent
        visible: root.art.toString() !== ""
        opacity: root.artOpacity
        layer.enabled: artBox.visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: artMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Art {
            anchors.fill: parent
            source: root.art
            loadHeight: Math.max(64, root.height * 2)
            play: root.artPlay
        }
    }
    Item {
        id: artMask
        anchors.fill: parent
        visible: false
        layer.enabled: artBox.visible

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: "transparent"
                fillColor: "white"
                startX: root.cut
                startY: 0
                PathLine { x: artMask.width; y: 0 }
                PathLine { x: artMask.width; y: artMask.height - root.cut }
                PathLine { x: artMask.width - root.cut; y: artMask.height }
                PathLine { x: 0; y: artMask.height }
                PathLine { x: 0; y: root.cut }
                PathLine { x: root.cut; y: 0 }
            }
        }
    }

    // Now and then a slow beam of light through the plate (12-30 s apart).
    // A timer waits, not a paused animation: an animation that waits still
    // has the window drawing at the screen's full rate.
    Timer {
        id: beamWait
        function next() {
            // Around Settings → Animations' interval: 0.6 to 1.4 times it.
            beamWait.interval = Math.round((0.6 + 0.8 * Math.random()) * Math.max(6, Settings.o.sweepEvery) * 1000);
            beamWait.restart();
        }
        readonly property bool wanted: root.sweep && root.visible && Theme.live
        onWantedChanged: {
            if (beamWait.wanted)
                beamWait.next();
            else
                beamWait.stop();
        }
        Component.onCompleted: if (beamWait.wanted)
            beamWait.next()
        onTriggered: {
            beamRun.restart();
            beamWait.next();
        }
    }
    // On the shared clock, like every slow ornament: the beam costs its
    // frames only, not the screen's own rate.
    Pulse {
        id: beamRun
        property real began: -1
        want: false
        function restart() {
            beamRun.began = -1;
            beamRun.want = true;
            // Nobody sees this plate now.
            if (!beamRun.on)
                beamRun.want = false;
        }
        function finish() {
            beamRun.want = false;
        }
        onTChanged: {
            if (!beamRun.want || !beamRun.on)
                return;
            if (beamRun.began < 0 || beamRun.t < beamRun.began)
                beamRun.began = beamRun.t;
            const u = (beamRun.t - beamRun.began) / Math.max(0.6, 1.5 * Theme.k);
            // Not from here: `t` itself depends on `want`.
            if (u >= 1)
                Qt.callLater(beamRun.finish);
            else
                plate.beam = 0.5 - 0.5 * Math.cos(Math.PI * u);
        }
        onOnChanged: if (!beamRun.on) {
            Qt.callLater(beamRun.finish);
            plate.beam = -1;
        }
    }

    // The flare where the panel opened from.
    Star {
        id: flare
        x: root.anchor * root.width - width / 2
        y: -height / 2
        size: 26
        stretchY: 2
        color: "white"
        glow: 1
        opacity: 0
    }

    ParallelAnimation {
        id: opening

        SequentialAnimation {
            PauseAnimation {
                duration: Theme.t50
            }
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    target: flare
                    from: 0
                    to: Settings.o.plateFlare ? 1 : 0
                    duration: 80
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    property: "scale"
                    target: flare
                    from: 0.4
                    to: 1.1
                    duration: Math.max(1, Math.round(500 * root.openK))
                    easing.type: Easing.OutCubic
                }
            }
            NumberAnimation {
                property: "opacity"
                target: flare
                from: Settings.o.plateFlare ? 1 : 0
                to: 0
                duration: Math.max(1, Math.round(500 * root.openK))
                easing.type: Easing.OutCubic
            }
        }
        SequentialAnimation {
            PauseAnimation {
                duration: Math.round(150 * root.openK)
            }
            NumberAnimation {
                target: plate
                property: "growth"
                from: Settings.o.plateGrow ? 0 : 1
                to: 1
                duration: Math.max(1, Math.round(1400 * root.openK))
                easing.type: Easing.OutCubic
            }
        }
        SequentialAnimation {
            PauseAnimation {
                duration: Math.round(450 * root.openK)
            }
            NumberAnimation {
                target: plate
                property: "runner"
                from: Settings.o.plateRunners ? 0 : -1
                to: Settings.o.plateRunners ? 1 : -1
                duration: Math.max(1, Math.round(1000 * root.openK))
                easing.type: Easing.InOutCubic
            }
            NumberAnimation {
                target: plate
                property: "runner"
                from: -1
                to: -1
                duration: 1
            }
        }
    }
}
