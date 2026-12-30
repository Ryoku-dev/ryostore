import QtQuick
import "../common"

// One choice of the power menu: its seal (powerseal.frag), its sign and its
// name. Plain rings without the effect.
Item {
    id: root

    property string glyph: ""
    property string text: ""
    property string digit: ""
    property bool drawn: true
    property bool picked: false
    property bool armed: false
    property real come: 1
    property real seed: 0
    property real clock: 0
    // The seal's own radius; the rest of it reaches past the item.
    property real rad: 58
    function blend(a, b, k) {
        const x = Qt.color(a), y = Qt.color(b);
        return Qt.rgba(x.r + (y.r - x.r) * k, x.g + (y.g - x.g) * k, x.b + (y.b - x.b) * k, 1);
    }
    signal hovered
    signal pressed

    width: root.rad * 3.4
    height: root.rad * 3.4 + 58

    property real lit: root.picked ? 1 : 0
    Behavior on lit {
        NumberAnimation {
            duration: Theme.t300 + 120
            easing.type: Easing.OutCubic
        }
    }
    property real arm: root.armed ? 1 : 0
    Behavior on arm {
        NumberAnimation {
            duration: root.armed ? Theme.t500 : Theme.t200
            easing.type: Easing.InOutCubic
        }
    }

    Loader {
        id: art
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.rad * 3.8
        height: width
        y: (root.rad * 3.4 - height) / 2
        active: root.drawn
        sourceComponent: ShaderEffect {
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real rad: root.rad
            readonly property real kind: Theme.ryoku ? 1 : 0
            readonly property real come: root.come
            readonly property real lit: root.lit
            readonly property real arm: root.arm
            readonly property real t: root.clock
            readonly property real seed: root.seed
            readonly property color accent: Theme.accent
            readonly property color metal: Theme.gold
            readonly property vector4d shift: Theme.shift
            fragmentShader: Qt.resolvedUrl("../shaders/powerseal.frag.qsb")
        }
    }
    Rectangle {
        visible: !root.drawn
        anchors.centerIn: art
        width: root.rad * 2
        height: width
        radius: width / 2
        color: Theme.alpha(Theme.raised, 0.9)
        border.width: root.armed ? 3 : root.picked ? 2 : 1
        border.color: root.armed ? Theme.critical : root.picked ? Theme.gold : Theme.hairlineStrong
        opacity: root.come
    }
    Icon {
        anchors.centerIn: art
        name: root.glyph
        // One size, grown by scale: Qt loses an outline whose width changes in
        // the frame it is made.
        size: 36
        stroke: 1.9
        scale: root.rad * (0.62 + 0.06 * root.lit) / 36
        color: root.blend(Theme.light ? "#D6DDE2" : Theme.text2, "#ffffff", root.lit)
        opacity: Math.max(0, root.come * 2 - 1)
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.rad * 3.4 + 12
        spacing: 3
        opacity: Math.max(0, root.come * 2 - 1)

        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.text
            font.pixelSize: 17
            weight: Font.Medium
            color: root.blend(Theme.text2, Theme.text1, root.lit)
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.digit
            mono: true
            font.pixelSize: 14
            color: root.blend(Theme.text2, Theme.gold, root.lit)
        }
    }

    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Accessible.onPressAction: root.pressed()
    MouseArea {
        id: mouse
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.rad * 2.6
        height: root.height
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // Only a pointer that moves picks: the page may open under a still one.
        onPositionChanged: root.hovered()
        onClicked: {
            root.hovered();
            root.pressed();
        }
    }
}
