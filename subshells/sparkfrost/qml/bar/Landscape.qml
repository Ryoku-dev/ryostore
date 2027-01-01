import QtQuick
import "../common"
import "../services"

// The bar's landscape: a sea cut in lines, the sun by day and the moon by
// night (SkyClock.qml), the weather outside, the season, a mountain and a
// gate. On its own it is the engraved bar's plate; `free` lays it over
// another style's ground, only in the open stretches, in that theme's ink.
ShaderEffect {
    id: root

    // The open stretches either side of the clock and the clock's own box, x
    // from and to.
    property vector2d gapL: Qt.vector2d(0, 0)
    property vector2d gapR: Qt.vector2d(0, 0)
    property vector2d box: Qt.vector2d(0, 0)
    property real born: 1
    // 1: no plate, no scale on its edge.
    property real free: 0
    // With `free`, how dark the ground behind the landscape is.
    property real veil: 0
    // One with the rest of the bar (Settings → Bar): it goes on under the
    // groups and the clock instead of ending at them.
    property bool joins: false
    readonly property real join: root.joins && Settings.o.barJoin ? root.land : 0
    readonly property alias ready: sky.ready
    // For a picture of one sky, see SkyClock.
    property alias modeOf: sky.mode
    property alias seasonOf: sky.wanted
    property alias codeOf: sky.code
    property alias picture: sky.picture
    property alias dayOf: sky.day
    property alias moonOf: sky.moonLook

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real sunk: (1 - root.land) * (sky.sunR + 26)
    readonly property vector2d sun: Qt.vector2d(sky.sun.x, sky.sun.y + root.sunk)
    readonly property vector2d moon: Qt.vector2d(sky.moon.x, sky.moon.y + root.sunk)
    // Making room for the sound, the sun and the moon go down, the weather
    // clears and the branch draws in; what is laid over a bar fades away.
    property real land: Scenery.land
    readonly property vector2d up: Qt.vector2d(sky.sunUp * root.land, sky.moonUp * root.land)
    opacity: root.free > 0 ? Math.min(1, root.land * 1.6) : 1
    visible: root.opacity > 0
    readonly property vector2d glow: Qt.vector2d(sky.glow.x, sky.glow.y * root.land)
    readonly property real sunR: sky.sunR
    // No rain and no lightning in game mode, and the branch only breathes.
    property real dry: ShellState.quiet && !root.picture ? 1 : 0
    Behavior on dry {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: 400
        }
    }
    readonly property vector4d air: Qt.vector4d(sky.cloud * root.land, sky.rain * root.land * (1 - root.dry), sky.snow * root.land, sky.storm * root.land * (1 - root.dry))
    property bool sights: Settings.o.skyScene
    readonly property real scene: root.sights ? root.land : 0
    readonly property real big: sky.big
    readonly property vector4d season: sky.season.times(root.land)
    readonly property real moonAt: sky.moonAt
    readonly property real moonLit: sky.moonLit
    readonly property real south: sky.south ? -1 : 1
    readonly property real mist: sky.mist * root.land * (1 - root.dry)
    readonly property vector4d fest: Qt.vector4d(sky.works * sky.late, sky.lights, sky.lanterns, sky.bats).times(root.land * (1 - root.dry))
    readonly property real hearts: sky.hearts * root.land * (1 - root.dry)
    readonly property vector2d haze: Qt.vector2d(sky.fog * root.land, sky.wind)
    // How hard the branch is shaken: by the wind, and by rain and storm.
    readonly property real gust: Math.min(1, Math.max(sky.wind, 0.8 * sky.rain, sky.storm, 0.3 * sky.snow)) * (1 - 0.85 * root.dry)
    readonly property real t: pulse.t
    // The way the wind has gone, a sum: a new speed never moves what is
    // already in the sky.
    property real gone: 0
    property real lastT: -1
    onTChanged: {
        const step = root.t - root.lastT;
        if (root.lastT >= 0 && step > 0 && step < 1)
            root.gone = (root.gone + step * sky.wind) % 3600;
        root.lastT = root.t;
    }
    readonly property real solid: root.free > 0 ? root.veil : Math.max(0.80, Theme.glassAlpha + 0.25)
    readonly property real strength: (ShellState.openPanel !== "" ? 0.75 : 1) * ((Scenery.choice === "stars" ? 0.12 : 0.28) + (Scenery.choice === "stars" ? 0.88 : 0.72) * Math.max(root.land, 1 - Scenery.wave))
    readonly property real act: Settings.o.reaction === "off" || !Theme.live ? 0 : Sound.act
    readonly property real bass: Sound.bass
    readonly property real beat: Sound.beat
    readonly property real loud: root.act > 0 ? Math.min(1, Sound.swell) : 0
    readonly property vector4d l0: Sound.l0
    readonly property vector4d l1: Sound.l1
    readonly property vector4d l2: Sound.l2
    readonly property vector4d l3: Sound.l3
    readonly property color paper: Theme.deepest
    property color ink: Theme.text2
    // Petals, berries, the gate; and the sun with the maple. A cold accent
    // leaves the warm ones to the theme's gold.
    property color accent: Theme.accent
    readonly property bool cold: Theme.accent.hslHue > 0.2 && Theme.accent.hslHue < 0.88
    property color fire: root.cold ? Theme.warmGold : Theme.accent
    // The wallpaper's colour on the branch, and how much of it.
    readonly property bool dyed: Settings.o.skyBranch === "wallpaper" && WallAccent.ready
    readonly property color dye: root.dyed ? Qt.rgba(WallAccent.color.r, WallAccent.color.g, WallAccent.color.b, 1) : Qt.rgba(1, 1, 1, 0)

    fragmentShader: Qt.resolvedUrl("../shaders/barengrave.frag.qsb")

    readonly property bool listening: pulse.on && Theme.live && Settings.o.reaction !== "off"
    onListeningChanged: Sound.hold(root, root.listening, true)
    Component.onCompleted: Sound.hold(root, root.listening, true)
    Component.onDestruction: Sound.hold(root, false, true)
    Pulse {
        id: pulse
        gentle: true
        anchors.fill: parent
    }
    SkyClock {
        id: sky
        before: root.gapL
        after: root.gapR
        foot: root.height - 4
        // Beyond 1 only opens the drawing farther from the clock.
        born: Math.min(1, root.born)
    }
}
