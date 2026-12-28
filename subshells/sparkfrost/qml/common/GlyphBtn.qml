import QtQuick

// A bare icon button in the game's manner: no tile. Hover lights the glyph
// and draws a diamond edge behind it; a press leaves a diamond ripple.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property real iconSize: 18
    property bool active: false
    // Red glyph for a state worth noticing (muted).
    property bool alert: false
    property color iconColor: root.alert ? Theme.badge : (root.active || mouse.containsMouse || root.activeFocus ? Theme.select : Theme.text2)

    readonly property alias hovered: mouse.containsMouse
    // A small number at its shoulder; none for 0.
    property int count: 0

    signal clicked

    readonly property real square: root.iconSize + 14
    implicitWidth: root.square + (root.count > 0 ? Math.max(0, badge.width - 11) : 0)
    implicitHeight: root.iconSize + 14
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.press()
    Keys.onSpacePressed: root.press()

    function press() {
        ripple.burstCentre();
        root.clicked();
    }

    Rectangle {
        x: (root.square - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        width: root.iconSize + 4
        height: width
        rotation: 45
        antialiasing: true
        color: root.active ? Theme.alpha(Theme.lift, 0.6) : "transparent"
        border.width: 1
        border.color: root.active ? Theme.khaki : Theme.hoverEdge
        opacity: mouse.containsMouse || root.activeFocus || root.active ? 1 : 0
        scale: mouse.pressed ? 0.88 : (mouse.containsMouse || root.active ? 1 : 0.6)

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

    Icon {
        x: (root.square - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: root.iconSize
        color: root.iconColor

        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Rectangle {
        id: badge
        visible: root.count > 0
        x: root.square / 2 + 2
        y: root.height / 2 - height + 1
        width: Math.max(height, number.implicitWidth + 7)
        height: 13
        radius: height / 2
        color: Theme.deepest
        border.width: 1
        border.color: Theme.khaki

        Txt {
            id: number
            anchors.centerIn: parent
            text: root.count > 999 ? "999+" : String(root.count)
            font.pixelSize: 9
            weight: Font.DemiBold
            color: Theme.select
        }
    }

    Ripple {
        id: ripple
        size: root.width + 12
        diamond: true
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.press()
    }
}
