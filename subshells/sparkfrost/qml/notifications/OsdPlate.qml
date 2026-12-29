pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"

// What shows when the volume, the microphone or the brightness changes: a
// row of ice blades filled up to the level, with a wave that runs out from
// where it stands at every step. At full volume the plate cracks.
Crystal {
    id: root

    // "volume" | "mic" | "brightness"
    property string kind: "volume"
    property real value: 0
    property bool muted: false
    property bool shown: false
    readonly property real level: Math.max(0, Math.min(1, root.value))
    readonly property bool strained: root.kind === "volume" && !root.muted && root.value >= 0.995
    readonly property int count: 29
    // 1 right after a step, settling to 0.
    property real kick: 0
    property real head: root.level

    function hit() {
        if (Theme.k <= 0)
            return;
        settle.restart();
        if (root.strained)
            sparks.burst();
    }

    implicitWidth: 372
    implicitHeight: 76
    cut: 12
    tint: Theme.panel
    tintTop: Theme.panelTop
    scene: true
    constellation: false
    sceneSeed: 0.37
    sceneRunning: root.shown

    NumberAnimation {
        id: settle
        target: root
        property: "kick"
        from: 1
        to: 0
        duration: Math.max(1, Math.round(620 * Theme.k))
        easing.type: Easing.OutCubic
    }
    Behavior on head {
        enabled: root.shown && Theme.k > 0
        NumberAnimation {
            duration: Math.max(1, Theme.t200)
            easing.type: Easing.OutCubic
        }
    }

    Sigil {
        id: sign
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        radius: 19
        icon: root.kind === "brightness" ? "sun" : root.kind === "mic" ? (root.muted ? "micOff" : "mic") : root.muted ? "volumeMute" : "volume"
        iconSize: 19
        lit: !root.muted
    }

    Item {
        id: field
        x: 78
        width: root.width - 78 - 80
        height: parent.height

        Repeater {
            model: root.count

            delegate: Rectangle {
                id: blade
                required property int index
                readonly property real at: blade.index / (root.count - 1)
                readonly property bool on: !root.muted && blade.at <= root.head + 0.001 && root.head > 0
                readonly property real off: (blade.at - root.head) * 9
                // The ring that leaves the head and fades on its way out.
                readonly property real wave: root.kick * Math.exp(-Math.pow(Math.abs(blade.off) - (1 - root.kick) * 5, 2) * 1.4)

                x: Math.round(blade.at * (field.width - 3))
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 9 + 13 * Math.pow(Math.sin(Math.PI * (0.12 + 0.76 * blade.at)), 2) + (blade.index % 2 ? 3 : 0) + 15 * blade.wave
                radius: 1.5
                antialiasing: true
                color: blade.on ? Qt.tint(Theme.gold, Theme.alpha(Theme.select, blade.at)) : Theme.alpha(Theme.text1, 0.17 + 0.3 * blade.wave)
            }
        }
        Star {
            x: root.head * (field.width - 3) + 1.5 - width / 2
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.muted
            size: 15 + 7 * root.kick
            stretchY: 1.5
            color: Theme.select
            glow: 1
        }
    }

    Txt {
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.value * 100)
        font.pixelSize: 22
        weight: Font.Medium
        color: root.muted ? Theme.text3 : Theme.text1
    }

    // The cracks, from the right end inward.
    Shape {
        anchors.fill: parent
        opacity: root.strained ? 1 : 0
        visible: opacity > 0
        preferredRendererType: Shape.CurveRenderer

        Behavior on opacity {
            NumberAnimation {
                duration: Math.max(1, Theme.t200)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.select, 0.55)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: `M ${root.width} 21 l -17 6 l -9 -8 l -21 5 l -13 -9 l -24 3 M ${root.width - 26} 19 l -4 -10 l -13 -9 M ${root.width - 47} 24 l -8 11 l -15 3 M ${root.width} 57 l -22 -4 l -10 8 l -24 -2 l -16 9 M ${root.width - 32} 61 l -5 9 l -3 6`
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.text1, 0.22)
            strokeWidth: 3
            fillColor: "transparent"
            PathSvg {
                path: `M ${root.width} 21 l -17 6 l -9 -8 l -21 5 M ${root.width} 57 l -22 -4 l -10 8`
            }
        }
    }
    Sparks {
        id: sparks
        x: root.width - 44
        y: root.height / 2
        spread: 30
        spark: 6
        flareSize: 20
    }
}
