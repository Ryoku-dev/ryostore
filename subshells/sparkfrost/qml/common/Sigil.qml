import QtQuick

// A medallion for an icon (sigil.frag): a dark lens in a hairline ring; lit,
// a ring of flowing gold with a turning scale and two small circles riding
// it. `star` sets the icon on a faceted metal star instead, a node of a
// constellation.
Item {
    id: root

    property string icon: ""
    property bool lit: false
    property bool hot: false
    property bool star: false
    // The ring alone, round something else (a portrait).
    property bool bare: false
    // Lights up at once (a thing picked with the keys).
    property bool swift: false
    property real radius: 20
    property real iconSize: 20
    property color iconColor: root.lit || root.hot ? Theme.select : Theme.text1
    property alias glyph: glyph

    implicitWidth: root.radius * 2
    implicitHeight: root.radius * 2

    property real onNow: root.lit ? 1 : 0
    property real hotNow: root.hot ? 1 : 0
    Behavior on onNow {
        NumberAnimation {
            duration: root.swift ? Theme.t200 : Theme.t500
            easing.type: Easing.OutCubic
        }
    }
    Behavior on hotNow {
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    ShaderEffect {
        anchors.centerIn: parent
        width: Math.round(root.radius * 2 + (root.star ? root.radius * 2.9 : Math.max(40, root.radius * 1.6)))
        height: width
        readonly property real px: width
        readonly property real radius: root.radius
        readonly property real t: pulse.t
        readonly property real on: root.onNow
        readonly property real hover: root.hotNow
        readonly property real kind: root.bare ? 2 : (root.star ? 1 : 0)
        readonly property real bone: Theme.ryoku ? 1 : 0
        readonly property real seed: {
            let h = 7;
            for (let i = 0; i < root.icon.length; i++)
                h = (h * 31 + root.icon.charCodeAt(i)) % 991;
            return h / 991;
        }
        readonly property vector4d shift: Theme.shift
        readonly property color gold: root.lit ? Qt.tint(Theme.select, Theme.alpha(Theme.gold, 0.55)) : Theme.select
        readonly property color line: Theme.text2
        readonly property real day: Theme.light ? 1 : 0
        fragmentShader: Qt.resolvedUrl("../shaders/sigil.frag.qsb")
    }
    Icon {
        id: glyph
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        stroke: 1.5
        color: root.iconColor
        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }
    // A still medallion looks the same drawn once: only the lit, the
    // pointed at and the metal ones (their gleam) need the clock.
    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.lit || root.hot || root.star || root.onNow > 0.01
    }
}
