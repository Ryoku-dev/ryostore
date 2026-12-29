import QtQuick

// The sound, drawn as a scene on a line (soundwave.frag), in the theme
// chosen in Settings → Sound: ice crystals, ribbons of aurora, a comb of
// embers, stars on a thread, or the Ryoku edition's engraved sun. Hand it the Sound service. It breathes low
// without music and stands still while nobody can see it.
ShaderEffect {
    id: root

    property var sound: null
    // Hidden or still, it follows nothing; a picture's sound (Settings) is
    // no service, and stays.
    readonly property var heard: root.listening || root.sound?.waves === undefined ? root.sound : null
    property string look: Settings.o.waveTheme
    // What a panel shows for the theme: in the Ryoku edition the ice, which
    // is the other edition's, gives way to the engraving.
    readonly property string inPanel: Theme.ryoku && Settings.o.waveTheme === "ice" ? "print" : Settings.o.waveTheme
    // These stand on their line; the others swing round it.
    readonly property bool stands: ["ice", "ember", "print"].includes(root.look)
    // Where the bass sits: "left", "right" or "middle".
    property string from: "middle"
    property real lineY: root.height * 0.72
    // Keeps the spectrum coming even with the bar's own reaction off.
    property bool ask: false
    property bool want: true
    property real fadeLen: 18

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real cy: root.lineY
    readonly property real up: Math.max(2, (root.lineY - 2) * root.tall)
    readonly property real down: Math.max(2, (root.height - root.lineY - 2) * root.tall)
    readonly property real t: pulse.t
    readonly property real theme: ({
            ice: 0,
            aurora: 1,
            ember: 2,
            astral: 3,
            print: 4
        })[root.look] ?? 0
    readonly property real side: root.from === "left" ? 0 : (root.from === "right" ? 1 : 2)
    readonly property real act: root.heard?.act ?? 0
    readonly property real bass: root.heard?.bass ?? 0
    readonly property real beat: root.heard?.beat ?? -1
    readonly property real glow: root.heard?.glow ?? 0
    readonly property real fade: Math.max(1, Math.min(root.fadeLen, root.width / 4))
    readonly property var none: Qt.vector4d(0, 0, 0, 0)
    readonly property vector4d l0: root.heard?.l0 ?? root.none
    readonly property vector4d l1: root.heard?.l1 ?? root.none
    readonly property vector4d l2: root.heard?.l2 ?? root.none
    readonly property vector4d l3: root.heard?.l3 ?? root.none
    readonly property vector4d p0: root.heard?.p0 ?? root.none
    readonly property vector4d p1: root.heard?.p1 ?? root.none
    readonly property vector4d p2: root.heard?.p2 ?? root.none
    readonly property vector4d p3: root.heard?.p3 ?? root.none
    // Ice stays ice under a warm accent.
    readonly property bool warm: Theme.rawAccent.hslHue <= 0.2 || Theme.rawAccent.hslHue >= 0.88
    readonly property color accent: root.look === "ice" && root.warm ? "#7cd4f0" : (root.look === "print" ? Theme.accent : Theme.rawAccent)
    // A fire is more than its red.
    readonly property vector4d shift: Theme.ryoku && root.look === "ember" ? Qt.vector4d(Theme.shift.x, Theme.shift.y, 2, Theme.shift.w) : (root.look === "print" ? Qt.vector4d(1, 0, 0, 0) : Theme.shift)
    readonly property color ink: Theme.text1
    readonly property color paper: Theme.deepest
    readonly property color gold: Theme.gold
    // A colour over the theme's own ("" for none), and the frost outside.
    property string dye: Settings.o.waveColor
    readonly property color own: root.dye === "" ? "#ffffff" : root.dye
    readonly property color tint: Qt.rgba(root.own.r, root.own.g, root.own.b, root.dye === "" ? 0 : 0.85)
    property real cold: 0
    // How much of the room it takes.
    property real tall: 1

    readonly property real day: Theme.light ? 1 : 0
    fragmentShader: Qt.resolvedUrl("../shaders/soundwave.frag.qsb")

    readonly property bool listening: pulse.on
    function listen(on) {
        if (!root.sound || on === root.counted)
            return;
        root.counted = on;
        root.sound.hold(root, on, root.ask);
        if (root.sound.waves !== undefined)
            root.sound.waves += on ? 1 : -1;
    }
    property bool counted: false
    onListeningChanged: root.listen(root.listening)
    Component.onCompleted: root.listen(root.listening)
    Component.onDestruction: root.listen(false)

    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.want
    }
}
