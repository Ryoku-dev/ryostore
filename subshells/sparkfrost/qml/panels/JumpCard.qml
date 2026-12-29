pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"
import "../services"

// A way straight into a page of the sound panel, showing what waits there:
// "play", the sound of the moment as bars mirrored about a line; "mix", the
// volume and the programs playing, as faders where they stand; "eq", your
// curve, with a light running along it while music plays.
Item {
    id: root

    property string page: "play"
    property string text: ""

    signal clicked

    readonly property bool hot: mouse.containsMouse || root.activeFocus
    readonly property color ink: root.hot ? Theme.select : Theme.gold

    implicitHeight: 62
    scale: mouse.pressed ? 0.97 : 1
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Behavior on scale {
        NumberAnimation {
            duration: Theme.t100
            easing.type: Easing.OutCubic
        }
    }

    // ── Plate: Ryoku's marked box, or a pane with ticks that open out
    Loader {
        anchors.fill: parent
        active: Theme.ryoku
        sourceComponent: MarkedBox {
            lit: root.hot
        }
    }
    Rectangle {
        visible: !Theme.ryoku
        anchors.fill: parent
        color: Theme.alpha(Theme.raised, root.hot ? 0.95 : 0.6)
        border.width: 1
        border.color: root.hot ? Theme.hoverEdge : Theme.hairline
        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }
    Repeater {
        model: Theme.ryoku ? 0 : 4
        delegate: Item {
            id: tick
            required property int index
            readonly property int sx: tick.index % 2 === 0 ? 1 : -1
            readonly property int sy: tick.index < 2 ? 1 : -1
            property real away: root.hot ? 3 : 0
            x: tick.sx > 0 ? -tick.away : root.width - 1 + tick.away
            y: tick.sy > 0 ? -tick.away : root.height - 1 + tick.away
            Behavior on away {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Rectangle {
                x: tick.sx > 0 ? 0 : -7
                width: 8
                height: 1
                color: root.ink
            }
            Rectangle {
                y: tick.sy > 0 ? 0 : -7
                width: 1
                height: 8
                color: root.ink
            }
        }
    }

    // ── Picture
    Pulse {
        id: pulse
        anchors.fill: parent
        want: ShellState.panelOpen && Media.playing
        onOnChanged: Sound.hold(root, pulse.on && root.page === "play", true)
        Component.onCompleted: Sound.hold(root, pulse.on && root.page === "play", true)
        Component.onDestruction: Sound.hold(root, false, true)
    }
    Loader {
        id: pic
        x: 12
        y: 9
        width: root.width - 24
        height: 26
        sourceComponent: root.page === "mix" ? faders : (root.page === "eq" ? curve : bars)
    }

    Component {
        id: bars
        Item {
            Rectangle {
                y: parent.height / 2
                width: parent.width
                height: 1
                color: Theme.alpha(root.ink, 0.35)
            }
            Repeater {
                model: 15
                delegate: Rectangle {
                    id: bar
                    required property int index
                    // The deep notes in the middle, the high ones outward.
                    readonly property int far: Math.abs(bar.index - 7)
                    readonly property real v: pulse.on ? Math.min(1, Sound.bands[Math.round(bar.far * 1.9)] ?? 0) : 0.10 + 0.34 * Math.abs(Math.cos(bar.far * 0.9)) * (1 - bar.far / 11)
                    x: Math.round(bar.index * (pic.width - 2) / 14)
                    width: 2
                    height: Math.max(2, pic.height * bar.v)
                    y: Math.round((pic.height - bar.height) / 2)
                    color: bar.far === 0 ? Theme.select : root.ink
                    opacity: 1 - bar.far * 0.07
                }
            }
        }
    }
    Component {
        id: faders
        Item {
            readonly property var rows: {
                const out = [Audio.muted ? 0 : Audio.volume];
                for (const s of Mixer.streams.slice(0, 4))
                    out.push(s.audio?.muted ? 0 : (s.audio?.volume ?? 0));
                while (out.length < 5)
                    out.push(-1);
                return out;
            }
            id: desk
            Repeater {
                model: 5
                delegate: Item {
                    id: fader
                    required property int index
                    readonly property real v: desk.rows[fader.index]
                    readonly property bool used: fader.v >= 0
                    property real at: fader.used ? Math.min(1, fader.v) : 0.5
                    x: Math.round((fader.index + 0.5) * pic.width / 5)
                    height: pic.height
                    opacity: fader.used ? 1 : 0.3
                    Behavior on at {
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                    Rectangle {
                        width: 1
                        height: parent.height
                        color: Theme.alpha(root.ink, 0.4)
                    }
                    Rectangle {
                        y: knob.y + 2
                        width: 1
                        height: fader.height - y
                        color: fader.index === 0 ? Theme.select : root.ink
                    }
                    Rectangle {
                        id: knob
                        x: -5
                        y: Math.round((1 - fader.at) * (fader.height - 5))
                        width: 11
                        height: 5
                        color: fader.index === 0 ? Theme.select : root.ink
                        border.width: 1
                        border.color: Theme.deepest
                    }
                }
            }
        }
    }
    Component {
        id: curve
        Item {
            id: plot
            readonly property var g: Settings.o.eqGains
            function yAt(i) {
                const v = Settings.o.eqEnabled ? (plot.g[Math.max(0, Math.min(plot.g.length - 1, i))] ?? 0) : 0;
                return pic.height / 2 - Math.max(-1, Math.min(1, v / 9)) * (pic.height / 2 - 2);
            }
            readonly property real gap: pic.width / Math.max(1, plot.g.length - 1)
            // One smooth line through the bands (Catmull-Rom as Béziers).
            readonly property string line: {
                let d = "M 0 " + plot.yAt(0).toFixed(1);
                for (let i = 0; i < plot.g.length - 1; i++) {
                    const x = i * plot.gap, s = plot.gap / 3;
                    const a = plot.yAt(i) + (plot.yAt(i + 1) - plot.yAt(i - 1)) / 6;
                    const b = plot.yAt(i + 1) - (plot.yAt(i + 2) - plot.yAt(i)) / 6;
                    d += " C " + [x + s, a, x + plot.gap - s, b, x + plot.gap, plot.yAt(i + 1)].map(n => n.toFixed(1)).join(" ");
                }
                return d;
            }
            Rectangle {
                y: pic.height / 2
                width: parent.width
                height: 1
                color: Theme.alpha(root.ink, 0.25)
            }
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: root.ink
                    strokeWidth: 1.6
                    fillColor: "transparent"
                    PathSvg {
                        path: plot.line
                    }
                }
            }
            Repeater {
                model: plot.g.length
                delegate: Rectangle {
                    id: bead
                    required property int index
                    // The light passes over the beads, left to right.
                    readonly property real near: pulse.on ? Math.max(0, 1 - Math.abs((pulse.t * 0.45 % 1.4) * plot.g.length - bead.index) / 1.6) : 0
                    x: bead.index * plot.gap - 1.5
                    y: plot.yAt(bead.index) - 1.5
                    width: 3
                    height: 3
                    rotation: 45
                    antialiasing: true
                    scale: 1 + 1.1 * bead.near
                    color: bead.near > 0.3 ? Theme.select : root.ink
                }
            }
        }
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - height - 7
        width: Math.min(implicitWidth, root.width - 12)
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        font.pixelSize: 12
        weight: Font.Medium
        color: root.hot ? Theme.select : Theme.text1
    }

    Ripple {
        id: ripple
        size: 80
        color: Theme.khaki
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: m => {
            ripple.burst(m.x, m.y);
            root.clicked();
        }
    }
}
