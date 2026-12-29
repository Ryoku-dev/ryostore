import QtQuick
import "../common"
import "../services"

// The bar's ice (barends.frag), in the editions of ice: under the workspaces
// and the status, and where the landscape shows (`join`), one with it.
// Settings → Bar → Ice on the bar.
ShaderEffect {
    id: root

    // Where the left end stops and the right one starts, and the clock, x.
    property real from: 0
    property real to: 0
    property vector2d box: Qt.vector2d(root.width / 2, root.width / 2)
    property real foot: root.height - 1.5
    // The landscape it belongs to.
    property Landscape land: null
    // The bar has plates of its own under the words.
    property bool plated: false

    visible: Settings.o.barIce && !Theme.ryoku && Settings.o.barEnds > 0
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
    readonly property real strength: Settings.o.barEnds / 100
    readonly property real join: root.land?.join ?? 0
    // In winter the landscape's own snow lies along the whole foot.
    readonly property real ground: 1 - root.join * (root.land?.season.w ?? 0)
    readonly property real melt: root.land ? Math.min(1, root.join * Math.max(root.land.season.y, 0.7 * root.land.air.y)) : 0
    readonly property vector4d parts: Qt.vector4d(root.plated || !Settings.o.barIceSheet ? 0 : 1, Settings.o.barIcicles ? 1 : 0, Settings.o.barCrystals ? 1 : 0, Settings.o.barIceSheet ? 1 : 0)
    readonly property bool hears: Settings.o.reaction !== "off" && Theme.live
    readonly property real bass: root.hears ? Math.min(1, Sound.bass * Sound.act) : 0
    readonly property real beat: root.hears ? Sound.beat : -1
    readonly property color paper: Theme.deepest
    readonly property color ink: Theme.text2
    readonly property color accent: Theme.rawAccent
    readonly property vector4d shift: Theme.shift
    fragmentShader: Qt.resolvedUrl("../shaders/barends.frag.qsb")

    Pulse {
        id: pulse
        gentle: true
        anchors.fill: parent
    }
}
