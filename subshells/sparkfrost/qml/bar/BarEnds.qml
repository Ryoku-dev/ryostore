import QtQuick
import "../common"
import "../services"

// What the bar wears in the editions of ice, and in Ryoku's when ice is
// what was chosen for the sound (frostbar.frag): an aurora that
// stands on the sea and rises with the sound, icicles along the screen's edge
// and crystals where the groups end and by the clock. It lies over the plate
// of the landscape. Settings → Bar → Ice on the bar.
ShaderEffect {
    id: root

    // Where the left end stops and the right one starts, and the clock, x.
    property real from: 0
    property real to: 0
    property vector2d box: Qt.vector2d(root.width / 2, root.width / 2)
    property real foot: root.height - 1.5
    // The landscape it belongs to.
    property Landscape land: null

    visible: Settings.o.barIce && (!Theme.ryoku || Scenery.aurora) && Settings.o.barEnds > 0 && GraphicsInfo.api !== GraphicsInfo.Software
    // A step to new places glides: the groups change width as they work.
    readonly property vector2d ends: Qt.vector2d(root.near, root.far)
    property real near: root.from
    property real far: root.width - root.to
    Behavior on near {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    Behavior on far {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real t: pulse.t
    readonly property real strength: picture.status === Image.Ready ? Settings.o.barEnds / 100 : 0
    readonly property real melt: root.land ? Math.min(1, Math.max(root.land.season.y, 0.7 * root.land.air.y)) : 0
    readonly property vector4d parts: Qt.vector4d(Settings.o.barIcicles ? 1 : 0, Settings.o.barCrystals ? 1 : 0, 0, 0)
    // The sound stands in it when ice is what you chose for it; beside the
    // waves or the stars, and while a panel is open, it steps back.
    property real sky: !Settings.o.barIceSheet ? 0 : ShellState.openPanel !== "" ? 0.45 : Scenery.choice === "waves" || Scenery.choice === "stars" ? 1 - 0.6 * Scenery.wave : 1
    Behavior on sky {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t500
        }
    }
    readonly property bool hears: pulse.on && Theme.live && Settings.o.barIceSheet && Scenery.aurora
    onHearsChanged: Sound.hold(root, root.hears, true)
    Component.onCompleted: Sound.hold(root, root.hears, true)
    Component.onDestruction: Sound.hold(root, false, true)
    readonly property real act: root.hears ? Sound.act : 0
    readonly property real beat: root.hears ? Sound.beat : -1
    readonly property vector4d l0: Sound.l0
    readonly property vector4d l1: Sound.l1
    readonly property vector4d l2: Sound.l2
    readonly property vector4d l3: Sound.l3
    readonly property real day: Theme.light ? 1 : 0
    readonly property color paper: Theme.deepest
    // A red sun has no part in an aurora: there it keeps its own green.
    readonly property color accent: Theme.ryoku && Theme.rawAccent.r > Theme.rawAccent.b ? "#5fd8c8" : Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    readonly property var ice: picture
    fragmentShader: Qt.resolvedUrl("../shaders/frostbar.frag.qsb")

    Image {
        id: picture
        visible: false
        asynchronous: true
        mipmap: true
        source: root.visible ? Qt.resolvedUrl("../assets/bar/ice.png") : ""
    }
    Pulse {
        id: pulse
        gentle: true
        anchors.fill: parent
    }
}
