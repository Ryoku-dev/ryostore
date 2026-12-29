import QtQuick
import "../services"

// The ribbon under the portrait: a strip of gold leaf in the Ryoku edition,
// one of polar night and ice in the frost one (ribbon.frag); or, with a `design`,
// any tag of the workshop saying its text. It moves on the shared ambient
// clock, only while it is seen (Theme.live).
Item {
    id: root

    property string text: ""
    property var design: null
    // The most it may take across; longer words grow smaller.
    property real room: 204

    readonly property bool ryoku: Theme.ryoku
    // From the words to each tip: a sun or a star has its place there.
    readonly property real ends: 46
    // Long words stand closer.
    readonly property bool tight: measure.advanceWidth + root.shown.length * 2 > root.room - 2 * root.ends
    readonly property real wide: Math.min(measure.advanceWidth + (root.tight ? 0 : root.shown.length * (root.ryoku ? 2 : 1.2)), root.room - 2 * root.ends)
    readonly property string shown: root.ryoku ? root.text.toLocaleUpperCase() : root.text

    implicitWidth: root.design ? (own.item?.implicitWidth ?? 0) : Math.ceil(Math.max(156, root.wide + 2 * root.ends))
    implicitHeight: root.design ? (own.item?.implicitHeight ?? 40) : 40

    readonly property bool moving: root.visible && !root.design && Theme.live
    property real stillT: 2
    readonly property real t: root.moving ? AmbientClock.t : root.stillT
    onMovingChanged: {
        AmbientClock.hold(root, root.moving);
        if (!root.moving)
            root.stillT = AmbientClock.t;
    }
    Component.onCompleted: AmbientClock.hold(root, root.moving)
    Component.onDestruction: AmbientClock.hold(root, false)

    TextMetrics {
        id: measure
        text: root.shown
        font.family: label.font.family
        font.weight: label.font.weight
        font.pixelSize: 12
    }

    Loader {
        id: own
        active: !!root.design
        sourceComponent: TitleTag {
            design: Object.assign({}, root.design, {
                text: root.text
            })
        }
    }

    // Without a graphics card no shader draws.
    Rectangle {
        anchors.fill: parent
        visible: !root.design && GraphicsInfo.api === GraphicsInfo.Software
        color: root.ryoku ? "#D09A3C" : "#0B2233"
        border.width: 1
        border.color: root.ryoku ? "#F5D88A" : "#A8E6F5"
    }
    ShaderEffect {
        id: strip
        visible: !root.design
        readonly property real margin: 10
        x: -strip.margin
        y: -strip.margin
        width: root.width + 2 * strip.margin
        height: root.height + 2 * strip.margin
        readonly property vector2d size: Qt.vector2d(strip.width, strip.height)
        readonly property real words: root.wide / 2
        readonly property real ryoku: root.ryoku ? 1 : 0
        readonly property real t: root.t
        fragmentShader: Qt.resolvedUrl("../shaders/ribbon.frag.qsb")
    }
    Txt {
        id: label
        visible: !root.design
        anchors.centerIn: parent
        // The plate stands above its folded ends.
        anchors.verticalCenterOffset: -3
        width: root.wide + 2
        horizontalAlignment: Text.AlignHCenter
        text: root.shown
        // The same by day: the strip keeps its own colours.
        color: root.ryoku ? "#1E0F06" : "#F4FBFF"
        style: root.ryoku ? Text.Raised : Text.Outline
        styleColor: root.ryoku ? "#66FFF0C0" : "#A0061420"
        weight: root.ryoku ? Font.Bold : Font.DemiBold
        fontSizeMode: Text.HorizontalFit
        minimumPixelSize: 7
        font.pixelSize: 12
        font.letterSpacing: root.tight ? 0 : root.ryoku ? 2 : 1.2
    }
}
