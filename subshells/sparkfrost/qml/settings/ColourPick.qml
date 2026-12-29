pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// Any colour: its hue, how strong and how light on three strips, or a hex
// code. `flat` leaves out the light, for plates that stay dark.
Row {
    id: root

    property string value: "#9be7eb"
    property bool flat: false
    property string label
    signal picked(string hex)

    spacing: 10

    readonly property color current: Theme.hex(root.value, Theme.usual.sparkfrost.main)
    // Kept apart: grey has no hue to come back to.
    property real hue: 0
    readonly property real sat: root.current.hslSaturation
    readonly property real light: root.current.hslLightness
    onCurrentChanged: root.learn()
    Component.onCompleted: root.learn()
    function learn() {
        if (root.current.hslHue >= 0 && !hueStrip.held)
            root.hue = root.current.hslHue;
    }
    function put(h, s, l) {
        const c = Qt.hsla(h, s, l, 1), f = v => Math.round(v * 255).toString(16).padStart(2, "0");
        root.picked("#" + f(c.r) + f(c.g) + f(c.b));
    }

    component Strip: Item {
        id: strip
        property real at: 0
        property list<color> shades
        property string label
        readonly property alias held: grab.pressed
        signal moved(real v)
        height: 14
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: strip.label
        Keys.onLeftPressed: strip.moved(Math.max(0, strip.at - 0.02))
        Keys.onRightPressed: strip.moved(Math.min(1, strip.at + 0.02))

        Row {
            anchors.fill: parent
            Repeater {
                model: strip.shades.length - 1
                delegate: Rectangle {
                    required property int index
                    width: strip.width / (strip.shades.length - 1)
                    height: strip.height
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop {
                            position: 0
                            color: strip.shades[index]
                        }
                        GradientStop {
                            position: 1
                            color: strip.shades[index + 1]
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.width: 1
            border.color: strip.activeFocus ? Theme.khaki : Theme.hairline
        }
        Rectangle {
            x: Math.max(0, Math.min(1, strip.at)) * strip.width - width / 2
            y: -3
            width: 5
            height: strip.height + 6
            radius: 2
            color: "transparent"
            border.width: 1.5
            border.color: Theme.text1
        }
        MouseArea {
            id: grab
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            preventStealing: true
            onPressed: m => strip.moved(Math.max(0, Math.min(1, (m.x - 4) / strip.width)))
            onPositionChanged: m => {
                if (pressed)
                    strip.moved(Math.max(0, Math.min(1, (m.x - 4) / strip.width)));
            }
        }
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9
        Strip {
            id: hueStrip
            width: 220
            label: root.label + ", " + I18n.t("pickHue")
            at: root.hue
            shades: [0, 1, 2, 3, 4, 5, 6].map(i => Qt.hsla(Math.min(0.999, i / 6), 0.75, 0.6, 1))
            onMoved: v => {
                root.hue = Math.min(0.999, v);
                root.put(root.hue, Math.max(0.08, root.sat), root.light);
            }
        }
        Row {
            spacing: 10
            Strip {
                width: root.flat ? 220 : 105
                label: root.label + ", " + I18n.t("pickStrength")
                at: root.sat
                shades: [Qt.hsla(root.hue, 0, Math.max(0.3, root.light), 1), Qt.hsla(root.hue, 1, Math.max(0.3, root.light), 1)]
                onMoved: v => root.put(root.hue, v, root.light)
            }
            Strip {
                visible: !root.flat
                width: 105
                label: root.label + ", " + I18n.t("pickLight")
                at: (root.light - 0.2) / 0.7
                shades: [0.2, 0.55, 0.9].map(l => Qt.hsla(root.hue, root.sat, l, 1))
                onMoved: v => root.put(root.hue, root.sat, 0.2 + 0.7 * v)
            }
        }
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 18
        height: 18
        rotation: 45
        antialiasing: true
        color: root.current
        border.width: 1
        border.color: Theme.hairlineStrong
    }
    Field {
        anchors.verticalCenter: parent.verticalCenter
        width: 100
        text: root.value
        placeholderText: "#9be7eb"
        onEditingFinished: {
            const t = text.trim();
            if (/^#?[0-9a-fA-F]{6}$/.test(t))
                root.picked((t.startsWith("#") ? t : "#" + t).toLowerCase());
        }
    }
}
