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
    // As wide as it takes for the longest name to be read in full.
    property real widest: 0
    implicitWidth: (root.widest + 30) * root.options.length
    readonly property real cell: root.width / Math.max(1, root.options.length)
    readonly property int at: Math.max(0, root.options.findIndex(o => o.value === root.current))

    Rectangle {
        id: pane
        x: root.at * root.cell + 4
        width: root.cell - 8
        height: root.height
        color: Theme.alpha(Theme.lift, 0.8)
        Behavior on x {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: 2
            color: Theme.accent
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
                onImplicitWidthChanged: root.widest = Math.max(root.widest, implicitWidth)
                Component.onCompleted: root.widest = Math.max(root.widest, implicitWidth)
                width: Math.min(implicitWidth, parent.width - 14)
                text: tab.modelData.label
                font.pixelSize: 14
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
