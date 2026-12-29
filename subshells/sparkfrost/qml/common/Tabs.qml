pragma ComponentBehavior: Bound

import QtQuick

// Tabs as in the game's menus: plain labels on a hairline; the chosen one
// turns pale yellow behind a gold diamond, and a 2 px khaki line glides
// under it from the last one.
Item {
    id: root

    // [{ label, value, icon? }]
    property var options: []
    property var current

    signal picked(var value)

    implicitHeight: 34
    implicitWidth: row.implicitWidth

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.alpha(Theme.text1, 0.16)
    }

    Row {
        id: row
        height: parent.height
        spacing: 24

        Repeater {
            id: rep
            model: root.options

            delegate: Item {
                id: tab
                required property var modelData
                required property int index
                readonly property bool on: tab.modelData.value === root.current

                width: label.implicitWidth + 12
                height: row.height
                activeFocusOnTab: true
                Accessible.role: Accessible.PageTab
                Accessible.name: tab.modelData.label
                Keys.onReturnPressed: root.picked(tab.modelData.value)
                Keys.onSpacePressed: root.picked(tab.modelData.value)

                Rectangle {
                    anchors.verticalCenter: label.verticalCenter
                    x: 0
                    width: 5
                    height: 5
                    rotation: 45
                    antialiasing: true
                    color: Theme.gold
                    opacity: tab.on ? 1 : 0
                    scale: tab.on ? 1 : 0.2

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.t200
                        }
                    }
                    Behavior on scale {
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutBack
                        }
                    }
                }

                Txt {
                    id: label
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -1
                    text: tab.modelData.label
                    font.pixelSize: 14
                    weight: Font.Medium
                    color: tab.on ? Theme.select : (mouse.containsMouse || tab.activeFocus ? Theme.text1 : Theme.text2)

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

    Rectangle {
        id: line

        readonly property Item chosen: {
            for (let i = 0; i < rep.count; i++) {
                const it = rep.itemAt(i);
                if (it && it.on)
                    return it;
            }
            return null;
        }

        anchors.bottom: parent.bottom
        x: line.chosen ? line.chosen.x : 0
        width: line.chosen ? line.chosen.width : 0
        height: 2
        color: Theme.khaki

        // The flare that rides the line, and its wash of light.
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: 26
            opacity: 0.16 + 0.05 * Math.sin(pulse.t * 1.7)
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 1
                    color: Theme.select
                }
            }
        }
        Star {
            x: parent.width * (0.5 + 0.42 * Math.sin(pulse.t * 0.8)) - width / 2
            anchors.verticalCenter: parent.verticalCenter
            size: 13
            stretchY: 0.8
            color: Theme.select
            glow: 0.5
        }
        Pulse {
            id: pulse
            anchors.fill: parent
        }

        Behavior on x {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
    }
}
