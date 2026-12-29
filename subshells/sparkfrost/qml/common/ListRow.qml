import QtQuick

// A list row in the game's language: square corners, a 1 px border. Hover
// warms the border; selected is a 2 px khaki border with pale-yellow text
// and the sound-wave marker, which slides in outside the left edge. With
// hoverSelects the selection follows the pointer, as it does in the game.
// Becoming selected sends a gleam across; a press leaves a ripple.
Item {
    id: root

    default property alias content: body.data
    property bool selected: false
    property bool marker: true
    property bool hoverSelects: false
    property bool pressable: true
    // Rows that answer the right and middle buttons too (the tray's).
    property int acceptedButtons: Qt.LeftButton
    // A hover handler sees the pointer over the row's own buttons too.
    readonly property bool hovered: hoverHandler.hovered
    readonly property bool lit: root.selected || (root.hoverSelects && root.hovered)

    signal clicked
    signal rightClicked
    signal middleClicked

    implicitHeight: 56

    onLitChanged: {
        if (root.lit)
            sheen.play();
    }

    Marker {
        x: root.lit ? -28 : -38
        anchors.verticalCenter: parent.verticalCenter
        opacity: root.marker && root.lit ? 1 : 0

        Behavior on x {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.lit ? Theme.alpha(Theme.lift, 0.92) : Theme.alpha(Theme.raised, root.hovered ? 0.80 : 0.62)
        border.width: root.lit ? 2 : 1
        border.color: root.lit ? Theme.khaki : (root.hovered ? Theme.hoverEdge : Theme.hairline)

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Blade {
        x: -width / 2
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height * 1.25
        lit: root.lit
    }

    HoverHandler {
        id: hoverHandler
    }

    Sheen {
        id: sheen
    }

    Item {
        id: body
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
    }

    Ripple {
        id: ripple
        size: Math.min(120, root.width * 0.4)
        color: Theme.khaki
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: root.acceptedButtons
        cursorShape: root.pressable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: mouse => {
            if (root.pressable)
                ripple.burst(mouse.x, mouse.y);
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else if (mouse.button === Qt.MiddleButton)
                root.middleClicked();
            else
                root.clicked();
        }
        z: -1
    }
}
