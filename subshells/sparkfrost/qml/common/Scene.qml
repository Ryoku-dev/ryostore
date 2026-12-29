import QtQuick

// The living scene behind a panel (scene.frag): a night sky with a nebula,
// stars at three depths, motes, and a constellation of metal stars on a
// bundle of orbits. Every panel has its own sky (seed). It leans a little
// after the pointer. Strengths in Settings → Animations → Panel scenes.
ShaderEffect {
    id: root

    property real cut: 12
    property real seed: 0.3
    property bool mirrored: false
    // The sun of the Ryoku edition in the middle.
    property bool centred: false
    // How far the constellation has been drawn; open() draws it in.
    property real grown: 1
    property bool constellation: true
    // The pointer, -1..1 from the middle; the scene follows it slowly.
    property point aim: Qt.point(0, 0)
    property bool running: true

    function open() {
        if (Theme.k <= 0) {
            root.grown = 1;
            return;
        }
        root.grown = 0;
        draw.restart();
    }

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    property vector2d pointer: Qt.vector2d(0, 0)
    readonly property real t: pulse.t
    readonly property real flip: root.mirrored ? 1 : (root.centred ? 0.5 : 0)
    readonly property real stars: Settings.o.sceneStars / 100
    readonly property real orbits: root.constellation ? Settings.o.sceneOrbits / 100 : 0
    readonly property real haze: Settings.o.sceneHaze / 100
    property real bass: 0
    readonly property color accent: Theme.ryoku ? Theme.accent : Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    readonly property color gold: Theme.gold

    readonly property real day: Theme.light ? 1 : 0
    readonly property vector4d wash: Theme.wash
    fragmentShader: Qt.resolvedUrl(Theme.ryoku ? "../shaders/sceneengrave.frag.qsb" : "../shaders/scene.frag.qsb")

    Pulse {
        id: pulse
        want: root.running
        onTChanged: {
            const p = root.pointer, k = 0.12;
            const dx = root.aim.x - p.x, dy = root.aim.y - p.y;
            if (Math.abs(dx) + Math.abs(dy) > 0.002)
                root.pointer = Qt.vector2d(p.x + dx * k, p.y + dy * k);
        }
    }
    NumberAnimation {
        id: draw
        target: root
        property: "grown"
        from: 0
        to: 1
        duration: Math.max(1, Math.round(1700 * Theme.k))
        easing.type: Easing.OutCubic
    }
}
