import QtQuick
import "../common"

// Something on the bar you can click: no tile around it. Hover lifts it and
// lights a lens under it; an open panel keeps it lit. Click reports the
// centre x on screen, so the panel can open under it.
Item {
    id: root

    default property alias content: row.data
    property bool active: false
    property string label: ""
    // The panel a click opens, and the screen: built as the pointer arrives.
    property string opens: ""
    property var on: null
    // Its size, 1 = as drawn.
    property real k: 1
    readonly property bool hovered: mouse.containsMouse

    signal clicked(real centerX)
    signal rightClicked(real centerX)
    signal middleClicked
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth + 12 * root.k
    implicitHeight: 30

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked(root.mapToItem(null, root.width / 2, 0).x)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6 * root.k
    }

    // Under it a lens of light: a short one while the pointer is on it, a
    // full one while its panel is open, with a glint that wanders along it
    // and a soft glow rising behind the icon.
    readonly property bool lit: root.active || root.hovered || root.activeFocus
    onHoveredChanged: {
        if (root.opens !== "")
            ShellState.expect(root.opens, root.on, root.hovered);
        if (root.hovered && Theme.k > 0)
            arrive.restart();
    }

    Item {
        id: lens
        z: -1
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.width
        height: root.height
        opacity: root.lit ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }

        Glow {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height - 3 - height / 2
            width: root.width * 1.1
            height: root.height * 1.15
            color: root.active ? Theme.select : Theme.accent
            strength: root.active ? 0.30 + 0.08 * Math.sin(pulse.t * 2.2) : 0.24
        }
        Rectangle {
            id: blade
            property real reach: root.active ? 1 : (root.lit ? 0.72 : 0)
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.height - 3
            width: Math.round(root.width * blade.reach)
            height: root.active ? 2 : 1
            Behavior on reach {
                NumberAnimation {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: root.active ? Theme.select : Theme.hoverEdge
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
        Star {
            x: lens.width / 2 + (root.active ? blade.width * 0.34 * Math.sin(pulse.t * 0.9) : 0) - width / 2
            y: blade.y + blade.height / 2 - height / 2
            size: root.active ? 9 : 7
            stretchY: 1.5
            color: root.active ? Theme.select : Theme.text1
        }
    }
    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.active
    }
    // It lifts to meet the pointer.
    SequentialAnimation {
        id: arrive
        NumberAnimation {
            target: row
            property: "anchors.verticalCenterOffset"
            to: -2
            duration: Theme.t100
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: row
            property: "anchors.verticalCenterOffset"
            to: 0
            duration: Theme.t500
            easing.type: Easing.OutBack
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            const x = root.mapToItem(null, root.width / 2, 0).x;
            if (mouse.button === Qt.RightButton)
                root.rightClicked(x);
            else if (mouse.button === Qt.MiddleButton)
                root.middleClicked();
            else
                root.clicked(x);
        }
        onWheel: wheel => {
            const n = notches.take(wheel);
            if (n !== 0)
                root.scrolled(n);
        }
        Notches {
            id: notches
        }
    }
}
