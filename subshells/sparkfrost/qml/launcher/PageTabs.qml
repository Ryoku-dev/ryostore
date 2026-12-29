pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The launcher's tabs: cells of one width, so they stand evenly about the
// middle, and a lit pane that glides to the chosen one.
Item {
    id: root

    property var options: []
    property var current
    signal picked(var value)
    readonly property real cell: root.width / Math.max(1, root.options.length)
    readonly property int at: Math.max(0, root.options.findIndex(o => o.value === root.current))

    Rectangle {
        id: pane
        x: root.at * root.cell + 4
        width: root.cell - 8
        height: root.height
        color: Theme.alpha(Theme.lift, 0.8)
        border.width: 1
        border.color: Theme.alpha(Theme.khaki, 0.55)
        Behavior on x {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * (0.5 + 0.12 * Math.sin(pulse.t * 1.3))
            height: 2
            color: Theme.accent
        }
        Star {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - 1 - height / 2
            size: 12
            stretchY: 0.7
            color: Theme.select
            glow: 0.5 + 0.2 * Math.sin(pulse.t * 1.3)
        }
        Pulse {
            id: pulse
            anchors.fill: parent
        }
    }
    Repeater {
        model: root.options
        delegate: Item {
            id: tab
            required property var modelData
            required property int index
            readonly property bool on: tab.index === root.at
            x: tab.index * root.cell
            width: root.cell
            height: root.height
            Accessible.role: Accessible.PageTab
            Accessible.name: tab.modelData.label
            Txt {
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - 14)
                text: tab.modelData.label
                font.pixelSize: 13
                weight: Font.Medium
                color: tab.on ? Theme.select : (mouse.containsMouse ? Theme.text1 : Theme.text2)
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.t200
                    }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(tab.modelData.value)
            }
        }
    }
}
