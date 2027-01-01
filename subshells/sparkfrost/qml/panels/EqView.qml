pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../services/EqPresets.js" as Presets

// The equalizer page of the sound panel, laid out as a menu in the game: on
// the left the picture of what is running (the game, else the music), on the
// right the response as a gold curve, what the ten bands do together as you
// hear it (neighbours add up, so it is not the line through the sliders),
// from the sub-bass to the air; the ten bands as star sliders (double-click
// returns one to zero), which move to a picked preset as a wave; and the
// presets: music, games (the one that suits the game in front is marked,
// never applied by itself) and, last, your own.
Item {
    id: root

    readonly property bool on: Settings.o.eqEnabled
    readonly property bool wide: root.width >= 700
    readonly property real artWidth: root.wide ? Math.round(root.width * 0.41) : 0

    implicitHeight: col.implicitHeight
    // What it scrolls in (PanelFrame).
    property Flickable scroller: null
    function findScroller() {
        let p = root.parent;
        while (p && !(p instanceof Flickable))
            p = p.parent;
        root.scroller = p;
    }

    // Programs making sound are looked at for a game while this page shows.
    readonly property bool live: ShellState.openPanel === "media"
    Watching {
        panel: "media"
        onLooking: on => Mixer.use(on)
    }
    Component.onCompleted: {
        root.findScroller();
        root.fromG = Array.from(Settings.o.eqGains);
        root.toG = Array.from(Settings.o.eqGains);
    }

    // New gains (a preset, a reset) arrive as a wave across the bands: each
    // band sets off a little after the one on its left, overshoots a touch
    // and settles, the curve and its diamonds with it; a star runs along the
    // curve ahead of the wave, and each band that moves sparks as it lands.
    // A band dragged by hand follows the hand at once.
    // Set once, then only by the handler below: as bindings they would take
    // the new gains before the wave could start from the old ones.
    property var fromG: []
    property var toG: []
    property real wave: 1
    // The last band sets off after this share of the wave.
    readonly property real stagger: 0.5
    property var landed: []

    function local(i) {
        return Math.max(0, Math.min(1, root.wave * (1 + root.stagger) - root.stagger * i / 9));
    }
    // A gentle overshoot (about 7 %), then home.
    function settle(t) {
        const c1 = 1.25, c3 = c1 + 1, u = t - 1;
        return 1 + c3 * u * u * u + c1 * u * u;
    }
    readonly property var shownG: {
        const out = [];
        for (let i = 0; i < 10; i++) {
            const a = root.fromG[i] ?? 0, b = root.toG[i] ?? 0;
            out.push(a + (b - a) * root.settle(root.local(i)));
        }
        return out;
    }
    // Where the wave front is, in bands (0 … 9), and how bright the star is.
    readonly property real front: Math.min(9, 9 * root.wave * (1 + root.stagger) / root.stagger)
    readonly property real frontLight: root.wave >= 1 ? 0 : Math.min(1, root.wave * 12) * Math.max(0, 1 - Math.max(0, root.wave - 0.3) / 0.25)

    onWaveChanged: {
        for (let i = 0; i < 10; i++) {
            if (root.landed[i] || root.local(i) < 0.72)
                continue;
            root.landed[i] = true;
            if (Math.abs((root.toG[i] ?? 0) - (root.fromG[i] ?? 0)) >= 1)
                bands.itemAt(i)?.land();
        }
    }

    Connections {
        target: Settings.o
        function onEqGainsChanged() {
            let byHand = false;
            for (let i = 0; i < bands.count; i++)
                byHand = byHand || (bands.itemAt(i)?.pressed ?? false);
            const next = Array.from(Settings.o.eqGains);
            if (byHand || Theme.k <= 0) {
                cascade.stop();
                root.fromG = next;
                root.toG = next;
                root.wave = 1;
                return;
            }
            root.fromG = root.shownG.slice();
            root.toG = next;
            root.landed = [];
            cascade.restart();
            curveSheen.play();
        }
    }
    NumberAnimation {
        id: cascade
        target: root
        property: "wave"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(950 * Theme.k))
        easing.type: Easing.Linear
    }

    // The page's own clock and ear.
    Pulse {
        id: pulse
        anchors.fill: parent
        onOnChanged: Sound.hold(root, pulse.on, true)
        Component.onCompleted: Sound.hold(root, pulse.on, true)
        Component.onDestruction: Sound.hold(root, false, true)
    }

    ArtPane {
        visible: root.wide
        // On a small screen this page scrolls: the picture is as tall as what
        // is seen and stays there, so its words are never under the edge.
        readonly property real seen: root.scroller ? root.scroller.height - Math.max(0, root.scroller.contentHeight - col.implicitHeight) : col.implicitHeight
        width: root.artWidth
        height: Math.min(col.implicitHeight, Math.max(360, seen))
        y: root.scroller ? Math.max(0, Math.min(col.implicitHeight - height, root.scroller.contentY)) : 0
    }

    Column {
        id: col
        x: root.wide ? root.artWidth + 24 : 0
        width: root.width - x
        spacing: 12

        // ── State
        Reveal {
            width: col.width
            order: 0

            Item {
                width: col.width
                height: 58

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - power.width - 16
                    spacing: 2

                    Txt {
                        width: parent.width
                        text: root.on ? I18n.t("eqOnSystem") : I18n.t("eqOffNote")
                        font.pixelSize: 14
                        color: root.on ? Theme.select : Theme.text1
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    Txt {
                        visible: Eq.preampDb < 0
                        width: parent.width
                        text: I18n.t("headroom") + " " + Eq.preampDb.toFixed(1).replace("-", "−") + " dB, " + I18n.t("equalLoud")
                        font.pixelSize: 12
                        color: Theme.text2
                        elide: Text.ElideRight
                    }
                    // The layer of the device it plays into, and the bass
                    // given back at low volume; a click opens their settings.
                    Txt {
                        width: parent.width
                        text: I18n.t("eqLayer") + ": " + I18n.t("layer_" + Eq.deviceLayer) + (Eq.loudDb > 0 ? ", " + I18n.t("eqLoudNow") + " +" + Eq.loudDb.toFixed(1) + " dB" : "")
                        font.pixelSize: 12
                        color: layerMouse.containsMouse ? Theme.select : Theme.text3
                        elide: Text.ElideRight

                        MouseArea {
                            id: layerMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ShellState.openSettings("sound")
                        }
                    }
                }
                Pill {
                    id: power
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "bolt"
                    iconColor: root.on ? Theme.select : Theme.gold
                    value: root.on ? I18n.t("on") : I18n.t("off")
                    active: root.on
                    label: I18n.t("equalizer")
                    onClicked: {
                        if (!root.on) {
                            powerSpark.burst();
                            curveSheen.play();
                        }
                        Eq.setEnabled(!root.on);
                    }

                    Sparks {
                        id: powerSpark
                        x: 12
                        y: power.height / 2
                        spread: 18
                    }
                }
            }
        }

        Txt {
            visible: Eq.failed
            width: col.width
            wrapMode: Text.Wrap
            text: I18n.t("eqFailed")
            color: Theme.badge
            font.pixelSize: 12
        }

        // ── The curve
        Reveal {
            width: col.width
            order: 1

            Item {
                id: curveBox
                width: col.width
                height: 104
                opacity: root.on ? 1 : 0.5

                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.t300
                    }
                }

                readonly property real zeroY: height / 2
                // Octaves across the box: band i at (i + 0.5) tenths, so
                // the left edge is about 22 Hz and the right one 22 kHz.
                function px(i) {
                    return (i + 0.5) * width / 10;
                }
                function freqAt(bands) {
                    return 31.25 * Math.pow(2, bands);
                }
                function py(g) {
                    return Math.max(2, Math.min(curveBox.height - 2, curveBox.zeroY - g / 12 * (curveBox.height / 2 - 6)));
                }
                // The response on 48 points across the box, and at the ten
                // band centres for the diamonds.
                readonly property int samples: 48
                readonly property var grid: {
                    const f = [];
                    for (let j = 0; j < curveBox.samples; j++)
                        f.push(curveBox.freqAt(10 * j / (curveBox.samples - 1) - 0.5));
                    return f;
                }
                // With the layer of the device it plays into and its
                // high-pass: what reaches the ear.
                readonly property var played: Eq.layeredOf(root.shownG)
                readonly property var extra: ({
                        highpass: Eq.highpass
                    })
                readonly property var heard: Presets.responseDb(curveBox.played, curveBox.grid, curveBox.extra)
                readonly property var knots: Presets.responseDb(curveBox.played, Presets.frequencies, curveBox.extra)
                // The curve's heights, four to a uniform.
                function four(i) {
                    const h = curveBox.heard, y = j => curveBox.py(h[j] ?? 0) / curveBox.height;
                    return Qt.vector4d(y(4 * i), y(4 * i + 1), y(4 * i + 2), y(4 * i + 3));
                }

                ShaderEffect {
                    anchors.fill: parent
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property real t: pulse.t
                    readonly property real live: root.on ? 1 : 0
                    readonly property real act: Sound.act
                    readonly property real bass: Sound.bass
                    readonly property real beat: Sound.beat
                    readonly property real glow: Sound.glow
                    readonly property vector4d l0: Sound.l0
                    readonly property vector4d l1: Sound.l1
                    readonly property vector4d l2: Sound.l2
                    readonly property vector4d l3: Sound.l3
                    readonly property vector4d c0: curveBox.four(0)
                    readonly property vector4d c1: curveBox.four(1)
                    readonly property vector4d c2: curveBox.four(2)
                    readonly property vector4d c3: curveBox.four(3)
                    readonly property vector4d c4: curveBox.four(4)
                    readonly property vector4d c5: curveBox.four(5)
                    readonly property vector4d c6: curveBox.four(6)
                    readonly property vector4d c7: curveBox.four(7)
                    readonly property vector4d c8: curveBox.four(8)
                    readonly property vector4d c9: curveBox.four(9)
                    readonly property vector4d c10: curveBox.four(10)
                    readonly property vector4d c11: curveBox.four(11)
                    readonly property color accent: Theme.rawAccent
                    readonly property vector4d shift: Theme.shift
                    readonly property color gold: Theme.gold
                    readonly property real day: Theme.light ? 1 : 0
                    fragmentShader: Qt.resolvedUrl("../shaders/eqcurve.frag.qsb")
                }

                // A diamond on each band; the one in hand lights and grows.
                Repeater {
                    model: 10

                    delegate: Rectangle {
                        id: knot
                        required property int index
                        readonly property bool hot: bands.count > knot.index && (bands.itemAt(knot.index)?.hot ?? false)
                        x: curveBox.px(knot.index) - width / 2
                        y: curveBox.py(curveBox.knots[knot.index] ?? 0) - height / 2
                        width: 7
                        height: 7
                        rotation: 45
                        antialiasing: true
                        color: knot.hot ? Theme.select : Theme.gold
                        scale: knot.hot ? 1.6 : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: Theme.t200
                                easing.type: Easing.OutBack
                            }
                        }
                    }
                }

                // The star ahead of the wave, riding the curve.
                Star {
                    readonly property real at: root.front
                    readonly property real g: root.frontLight > 0.01 ? Presets.responseDb(curveBox.played, [curveBox.freqAt(at)], curveBox.extra)[0] : 0
                    x: (at + 0.5) * curveBox.width / 10 - width / 2
                    y: curveBox.py(g) - height / 2
                    size: 16
                    stretchY: 1.5
                    color: Theme.select
                    glow: 1
                    opacity: root.frontLight
                    visible: opacity > 0.01
                }

                // The two ends of what you hear.
                Txt {
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    text: I18n.cap(I18n.t("eqSubBass"))
                    font.pixelSize: 11
                    color: Theme.text3
                }
                Txt {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    text: I18n.cap(I18n.t("eqAir"))
                    font.pixelSize: 11
                    color: Theme.text3
                }

                Sheen {
                    id: curveSheen
                    color: Qt.rgba(1, 0.95, 0.75, 0.18)
                }
            }
        }

        // A curve of your own that lifts 2–5 kHz too far.
        Txt {
            visible: Eq.harsh
            width: col.width
            wrapMode: Text.Wrap
            text: I18n.t("eqHarsh")
            color: Theme.gold
            font.pixelSize: 11
        }

        // ── The bands
        Reveal {
            width: col.width
            order: 2

            Row {
                width: col.width

                Repeater {
                    id: bands
                    model: 10

                    delegate: Column {
                        id: band
                        required property int index
                        readonly property bool hot: slider.hot
                        readonly property bool pressed: slider.pressed
                        function land() {
                            slider.land();
                        }
                        width: col.width / 10
                        spacing: 6

                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: {
                                const g = Settings.o.eqGains[band.index] ?? 0;
                                return (g > 0 ? "+" : "") + g;
                            }
                            mono: true
                            font.pixelSize: 10
                            color: band.hot ? Theme.select : Theme.text3
                        }
                        VSlider {
                        wheels: !(root.scroller?.interactive ?? false)
                            id: slider
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 112
                            dim: !root.on
                            seed: band.index / 10
                            // Its share of the sixteen heard, at the gain it
                            // is given.
                            sound: root.on ? Math.min(1, Sound.act * (Sound.bands[Math.round(band.index * 15 / 9)] ?? 0) * Math.pow(10, slider.value / 40)) : 0
                            label: I18n.t("band") + " " + (band.index + 1)
                            // The wave moves it; the hand sets it.
                            glide: false
                            value: slider.pressed ? (Settings.o.eqGains[band.index] ?? 0) : (root.shownG[band.index] ?? 0)
                            onMoved: v => Eq.setGain(band.index, v)
                        }
                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: {
                                const f = Settings.eqFrequencies[band.index];
                                return f >= 1000 ? (f / 1000) + "k" : String(f);
                            }
                            mono: true
                            font.pixelSize: 10
                            color: band.hot ? Theme.select : Theme.text2
                        }
                    }
                }
            }
        }


        // ── Presets: music, games, then yours.
        SectionLabel {
            width: col.width
            text: I18n.t("presetsMusic")
            order: 3
        }
        Reveal {
            width: col.width
            order: 4

            Flow {
                width: col.width
                spacing: 7

                Repeater {
                    model: Presets.inGroup("music")

                    delegate: PresetPill {
                        required property var modelData
                        key: modelData.key
                    }
                }
            }
        }
        SectionLabel {
            width: col.width
            text: I18n.t("presetsGames")
            order: 5
        }
        Reveal {
            width: col.width
            order: 6

            Flow {
                width: col.width
                spacing: 7

                Repeater {
                    model: Presets.inGroup("game")

                    delegate: PresetPill {
                        required property var modelData
                        key: modelData.key
                    }
                }
            }
        }
        Reveal {
            width: col.width
            order: 7

            Row {
                spacing: 10

                PresetPill {
                    key: "custom"
                    icon: "sliders"
                }
                Txt {
                    visible: Settings.o.eqPreset === "custom"
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("resetCustom")
                    font.pixelSize: 12
                    color: resetMouse.containsMouse ? Theme.select : Theme.gold

                    MouseArea {
                        id: resetMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Eq.resetCustom()
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Settings.o.eqPreset !== "custom"
                    text: I18n.t("customHint")
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }
        }
    }

    // A preset as a pill; the one that suits the game in front carries a
    // star.
    component PresetPill: Pill {
        id: pp

        property string key: ""
        readonly property bool suggested: pp.key === Games.genre && Games.present

        pad: 11
        icon: pp.suggested ? "star" : ""
        iconColor: Theme.select
        value: I18n.t("eq_" + pp.key)
        active: Settings.o.eqPreset === pp.key
        label: pp.suggested ? value + " · " + I18n.t("recommended") : value
        onClicked: Eq.applyPreset(pp.key)
    }
}
