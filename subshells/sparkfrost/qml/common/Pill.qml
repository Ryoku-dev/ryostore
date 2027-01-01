import QtQuick

// A capsule with a 2 px grey border, like the game's map pills and currency
// counters. Hover draws the border in warm khaki; click reports the centre
// x on screen, so a panel can open under it.
Rectangle {
    id: root

    default property alias content: row.data
    property string icon: ""
    property string value: ""
    property color iconColor: Theme.gold
    property color valueColor: Theme.text1
    property bool active: false
    property string label: root.value
    property real pad: 11 * root.k
    // Its size, 1 = as drawn.
    property real k: 1
    // The value holds a little markup (<font color=…>) for its colours.
    property bool rich: false
    // 0..1 draws the icon in a small ring gauge; below 0, bare.
    property real ratio: -1
    // The panel a click opens, and the screen: built as the pointer arrives.
    property string opens: ""
    property var on: null

    signal clicked(real centerX)
    signal scrolled(int delta)

    implicitHeight: 2 * Math.round(13 * root.k)
    implicitWidth: row.implicitWidth + 2 * root.pad
    radius: height / 2
    color: Theme.alpha(Theme.deepest, 0.84)
    border.width: 2
    border.color: root.active ? Theme.khaki : (mouse.containsMouse ? Theme.hoverEdge : Theme.hairlineStrong)

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked(root.mapToItem(null, root.width / 2, 0).x)

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.t200
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6 * root.k

        Dial {
            visible: root.ratio >= 0
            anchors.verticalCenter: parent.verticalCenter
            size: 2 * Math.round(10 * root.k)
            icon: root.icon
            ratio: root.ratio
            color: root.iconColor
        }
        Icon {
            visible: root.icon !== "" && root.ratio < 0
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 14 * root.k
            color: root.iconColor
        }
        Figure {
            visible: root.value !== ""
            anchors.verticalCenter: parent.verticalCenter
            textFormat: root.rich ? Text.StyledText : Text.PlainText
            text: root.value
            color: root.active ? Theme.select : root.valueColor
            weight: Font.Medium
            font.pixelSize: Math.round(13 * root.k)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onContainsMouseChanged: if (root.opens !== "")
            ShellState.expect(root.opens, root.on, mouse.containsMouse)
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked(root.mapToItem(null, root.width / 2, 0).x)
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
