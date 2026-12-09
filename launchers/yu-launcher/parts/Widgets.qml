import QtQuick

// Image and weather, now playing and Bluetooth, stacked. `joined` is the side
// column glued to the centred panel; otherwise each card stands alone.
Item {
    id: root

    property var look
    property var prefs
    property bool joined: false
    // side by side: the image on the left, the other cards stacked beside it
    property bool wide: false
    property bool live: false

    readonly property var on: root.prefs.value
    readonly property bool any: on.hero || on.media || on.bluetooth
    readonly property real gap: root.joined ? 0 : 16
    readonly property real radius: root.look.style.radius
    // without the image card the others sit at the bottom, on a plain plate
    readonly property real below: (on.media ? 204 + root.gap : 0) + (on.bluetooth ? 92 + root.gap : 0)
    readonly property bool paired: root.wide && on.hero && (on.media || on.bluetooth)
    readonly property real beside: root.paired ? Math.round((root.width - root.gap) * 0.55) + root.gap : 0

    function corners(top, bottom) {
        return root.joined ? [top, false, false, bottom] : [true, true, true, true];
    }

    Surface {
        anchors.fill: parent
        visible: root.joined
        radius: root.radius
        rounded: [true, false, false, true]
        chamfer: root.look.galdr ? root.look.style.chamferSize : 0
        cuts: [false, false, false, true]
        fill: root.look.surface
    }

    HeroCard {
        visible: root.on.hero
        width: root.paired ? root.beside - root.gap : parent.width
        height: root.wide ? parent.height : parent.height - root.below
        look: root.look
        image: root.prefs.image
        topLeftRadius: root.radius
        topRightRadius: root.joined ? 0 : root.radius
        bottomRightRadius: root.joined ? 0 : root.radius
        bottomLeftRadius: !root.joined || root.below === 0 ? root.radius : 0
    }

    NowPlayingCard {
        visible: root.on.media
        x: root.beside
        y: root.wide ? (root.on.bluetooth ? 0 : parent.height - height)
            : root.on.hero ? parent.height - root.below + root.gap : 0
        width: parent.width - x
        height: 204
        look: root.look
        live: root.live && visible
        radius: root.radius
        rounded: root.corners(!root.on.hero, !root.on.bluetooth && root.on.hero)
    }

    BluetoothCard {
        visible: root.on.bluetooth
        x: root.beside
        y: parent.height - height
        width: parent.width - x
        height: 92
        look: root.look
        radius: root.radius
        rounded: root.corners(false, true)
        chamfer: root.look.galdr ? root.look.style.chamferSize : 0
        cuts: [false, false, false, true]
        fill: root.look.ink && !root.joined ? root.look.raised : root.look.brutal && !root.joined
            ? root.look.raised : root.look.surface

        Rectangle {
            visible: root.joined
            width: parent.width; height: 1
            color: root.look.line
        }
    }
}
