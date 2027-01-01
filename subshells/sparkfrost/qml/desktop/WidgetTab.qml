import QtQuick
import "../common"

// A small button at a card's foot that pulls the drawer out on its page, with
// how many are waiting there.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property int count: 0
    // A longer name than this ends in dots; 0 is as long as it is.
    property real longest: 0
    // No more than this are read: from here on it is "or more".
    property int most: 99
    property bool on: false
    // Something new behind it.
    property bool mark: false
    signal clicked

    implicitWidth: line.implicitWidth + 24
    implicitHeight: 30
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label + (root.count > 0 ? " " + root.count : "")
    Keys.onReturnPressed: root.clicked()

    Crystal {
        anchors.fill: parent
        cut: 6
        sweep: false
        frosted: false
        tint: Theme.alpha(root.on ? Theme.lift : Theme.deepest, root.on ? 0.85 : 0.45)
        tintTop: Theme.alpha(Theme.lift, mouse.containsMouse || root.on ? 0.8 : 0.4)
        opacity: 1
    }
    Row {
        id: line
        anchors.centerIn: parent
        spacing: 7
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            size: 14
            color: root.mark ? Theme.accent : root.on || mouse.containsMouse ? Theme.select : Theme.gold
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: root.longest > 0 ? Math.min(implicitWidth, root.longest) : implicitWidth
            text: root.label
            font.pixelSize: 13
            weight: Font.Medium
            color: root.on || mouse.containsMouse ? Theme.select : Theme.text1
        }
        Txt {
            visible: root.count > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.count > 99 ? "99+" : root.count >= root.most ? root.most + "+" : root.count
            font.pixelSize: 13
            color: root.mark ? Theme.accent : Theme.text2
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
