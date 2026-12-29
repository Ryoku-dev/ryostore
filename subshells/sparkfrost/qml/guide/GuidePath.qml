pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// How far along the guide is: a seal for each page on one thread. The thread
// freezes, or takes ink, up to the page you are on.
Item {
    id: root

    property var icons: []
    property int at: 0
    property bool drawn: true
    property real come: 1
    property real clock: 0
    readonly property real gap: root.width / Math.max(1, root.icons.length)
    readonly property real rad: 17
    signal picked(int index)

    implicitHeight: 64

    property real reach: root.at
    Behavior on reach {
        NumberAnimation {
            duration: Theme.t500
            easing.type: Easing.InOutCubic
        }
    }

    Rectangle {
        x: root.gap / 2
        y: root.height / 2
        width: (root.width - root.gap) * root.come
        height: 1
        color: Theme.hairline
    }
    Rectangle {
        id: done
        x: root.gap / 2
        y: root.height / 2 - 0.5
        width: root.gap * root.reach * root.come
        height: 2
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.accent, 0.25)
            }
            GradientStop {
                position: 1
                color: Theme.accent
            }
        }
    }

    Repeater {
        model: root.icons

        delegate: Item {
            id: step
            required property string modelData
            required property int index
            readonly property real here: Math.max(0, Math.min(1, root.reach - step.index + 1))
            property real lit: step.index === root.at ? 1 : 0
            Behavior on lit {
                NumberAnimation {
                    duration: Theme.t500
                    easing.type: Easing.OutCubic
                }
            }
            x: root.gap * step.index
            width: root.gap
            height: root.height

            Loader {
                anchors.centerIn: parent
                width: root.rad * 3.8
                height: width
                active: root.drawn
                sourceComponent: ShaderEffect {
                    readonly property vector2d size: Qt.vector2d(width, height)
                    readonly property real rad: root.rad
                    readonly property real kind: Theme.ryoku ? 1 : 0
                    readonly property real come: root.come
                    readonly property real lit: step.lit
                    readonly property real arm: 0
                    readonly property real t: root.clock
                    readonly property real seed: 0.13 + 0.09 * step.index
                    readonly property color accent: Theme.accent
                    readonly property color metal: Theme.gold
                    readonly property vector4d shift: Theme.shift
                    fragmentShader: Qt.resolvedUrl("../shaders/powerseal.frag.qsb")
                }
            }
            Rectangle {
                visible: !root.drawn
                anchors.centerIn: parent
                width: root.rad * 2
                height: width
                radius: root.rad
                color: Theme.raised
                border.width: step.index === root.at ? 2 : 1
                border.color: step.index === root.at ? Theme.gold : Theme.hairlineStrong
            }
            Icon {
                anchors.centerIn: parent
                name: step.modelData
                size: 15
                color: step.lit > 0.5 || Theme.light ? "#ffffff" : step.here >= 1 ? Theme.text1 : Theme.text3
                opacity: root.come
            }
            MouseArea {
                anchors.centerIn: parent
                width: 48
                height: 48
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(step.index)
            }
        }
    }
}
