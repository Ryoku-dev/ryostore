pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The buttons at a card's foot, on one thread: a star, or the red sun, goes
// along it to the one under the pointer and rests under the one that is open.
// [{ key, icon, label, count, most, mark }]
Item {
    id: root

    property var tabs: []
    property string open: ""
    signal picked(string key)

    implicitHeight: 54
    // Room left in the middle, for a portrait that stands there.
    property real apart: 0
    readonly property real cell: (root.width - root.apart) / Math.max(1, root.tabs.length)
    function from(i) {
        return i * root.cell + (i >= root.tabs.length / 2 ? root.apart : 0);
    }
    property int near: -1
    readonly property int chosen: root.tabs.findIndex(t => t.key === root.open)
    readonly property int to: root.near >= 0 && root.near < root.tabs.length ? root.near : root.chosen
    readonly property real middle: (root.to < 0 ? root.width / 2 : root.from(root.to) + root.cell / 2)
    property real bead: root.middle
    Behavior on bead {
        enabled: Theme.k > 0
        SpringAnimation {
            spring: 4.2
            damping: 0.36
            epsilon: 0.2
        }
    }

    // The light under the one that is open.
    Rectangle {
        visible: root.chosen >= 0
        x: root.bead - width / 2
        y: 0
        width: root.cell - 6
        height: 46
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.accent, 0.20)
            }
        }
    }

    Repeater {
        // By number: new counts must not make them anew under the pointer.
        model: root.tabs.length
        delegate: Item {
            id: tab
            required property int index
            readonly property var it: root.tabs[tab.index] ?? ({})
            readonly property bool on: tab.index === root.chosen
            readonly property bool hot: mouse.containsMouse || tab.activeFocus
            readonly property int count: tab.it.count ?? 0
            x: root.from(tab.index)
            width: root.cell
            height: root.height
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: (tab.it.label ?? "") + (tab.count > 0 ? " " + tab.count : "")
            Keys.onReturnPressed: root.picked(tab.it.key)

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                y: tab.hot ? 1 : 3
                spacing: 6
                Behavior on y {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: tab.it.icon ?? "bell"
                    size: 16
                    color: tab.it.mark ? Theme.accent : tab.on || tab.hot ? Theme.select : Theme.gold
                }
                Txt {
                    visible: tab.count > 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: tab.count > 99 ? "99+" : tab.count >= (tab.it.most ?? 100) ? tab.it.most + "+" : tab.count
                    font.pixelSize: 14
                    weight: Font.DemiBold
                    color: tab.it.mark ? Theme.accent : Theme.text1
                }
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                width: Math.min(implicitWidth, parent.width - 4)
                text: tab.it.label ?? ""
                font.pixelSize: 13
                weight: tab.on ? Font.DemiBold : Font.Normal
                color: tab.on || tab.hot ? Theme.select : Theme.text2
            }
            // Its knot on the thread.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: thread.y - 2
                width: 5
                height: 5
                rotation: 45
                antialiasing: true
                color: tab.it.mark ? Theme.accent : Theme.hairlineStrong
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onContainsMouseChanged: {
                    if (mouse.containsMouse)
                        root.near = tab.index;
                    else if (root.near === tab.index)
                        root.near = -1;
                }
                onClicked: root.picked(tab.it.key)
            }
        }
    }
    Rectangle {
        id: thread
        y: 47
        width: parent.width
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.12
                color: Theme.hairlineStrong
            }
            GradientStop {
                position: 0.88
                color: Theme.hairlineStrong
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
    // Lit where it is.
    Rectangle {
        x: root.bead - width / 2
        y: 47
        width: root.cell * 0.8
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: "transparent"
            }
            GradientStop {
                position: 0.5
                color: Theme.select
            }
            GradientStop {
                position: 1
                color: "transparent"
            }
        }
    }
    CardBead {
        x: root.bead - width / 2
        y: 47.5 - height / 2
        lit: root.to >= 0
    }
}
