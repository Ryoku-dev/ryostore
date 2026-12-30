pragma ComponentBehavior: Bound

import QtQuick

// Segmented control for a few short choices: [{ label, value }].
Rectangle {
    id: root

    property var options: []
    property var current
    property string label: ""
    property bool fill: false

    // Counts the parts as they are made: `count` alone can come before them.
    property int made: 0

    // With `fill`: the room beside the words, shared evenly.
    readonly property real spare: {
        let words = 0;
        for (let i = 0; i < rep.count && root.made > 0; i++)
            words += rep.itemAt(i)?.wordW ?? 0;
        return (root.width - 4 - (root.options.length - 1) * 2 - words) / Math.max(1, root.options.length);
    }

    signal picked(var value)

    implicitHeight: 32
    implicitWidth: row.implicitWidth + 4
    radius: height / 2
    color: Theme.alpha(Theme.deepest, 0.6)
    border.width: 1
    border.color: Theme.hairline
    Accessible.role: Accessible.Grouping
    Accessible.name: root.label

    // The chosen part: a lit capsule that glides there from the last one,
    // with a flare on its lower edge.
    Rectangle {
        id: thumb
        readonly property Item chosen: {
            for (let i = 0; i < rep.count && root.made > 0; i++) {
                const it = rep.itemAt(i);
                if (it && it.on)
                    return it;
            }
            return null;
        }
        // It is simply there at first; only a change glides.
        property bool settled: false
        visible: thumb.chosen !== null
        x: row.x + (thumb.chosen?.x ?? 0)
        y: 2
        width: thumb.chosen?.width ?? 0
        height: root.height - 4
        radius: height / 2
        border.width: 1
        border.color: Theme.alpha(Theme.select, 0.7)
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.gold, 0.10)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.gold, 0.34)
            }
        }
        Timer {
            interval: 100
            running: true
            onTriggered: thumb.settled = true
        }
        Behavior on x {
            enabled: thumb.settled
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            enabled: thumb.settled
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Star {
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height - height / 2 - 0.5
            size: 9
            stretchY: 0.6
            color: Theme.select
            glow: 0.6
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            id: rep
            model: root.options
            onItemAdded: root.made++

            delegate: Rectangle {
                id: seg
                required property var modelData
                required property int index
                readonly property real wordW: label.implicitWidth
                readonly property bool on: seg.modelData.value === root.current

                height: 28
                width: label.implicitWidth + (root.fill ? Math.max(8, root.spare) : 24)
                radius: height / 2
                color: !seg.on && mouse.containsMouse ? Theme.hover : "transparent"
                border.width: seg.activeFocus ? 2 : 0
                border.color: Theme.accent
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: seg.modelData.label
                Accessible.checked: seg.on
                Keys.onReturnPressed: root.picked(seg.modelData.value)
                Keys.onSpacePressed: root.picked(seg.modelData.value)

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                    }
                }

                Txt {
                    id: label
                    anchors.centerIn: parent
                    text: seg.modelData.label
                    font.pixelSize: Theme.fsMeta
                    color: seg.on ? Theme.select : Theme.text2
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(seg.modelData.value)
                }
            }
        }
    }
}
