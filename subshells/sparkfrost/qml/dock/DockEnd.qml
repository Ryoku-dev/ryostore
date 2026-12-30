import QtQuick
import "../common"
import "../services"

// What stands at an end of the dock: the edition's mark (the launcher) or a
// drawn icon in a ring.
Item {
    id: root

    property var plate: null
    property real centre: 0
    property string icon: ""
    property string label: ""
    property bool mark: false
    property bool over: false
    property bool on: false
    signal clicked
    signal rightClicked

    readonly property bool lit: root.over || root.on
    // Drawn at one size and scaled: a line icon whose size changes before its
    // first frame is never drawn.
    readonly property real size: Math.min(Docked.size, 48)
    readonly property real fit: Math.min(1, root.plate.size / root.size)

    x: root.plate.upright ? 0 : root.centre - width / 2
    y: root.plate.upright ? root.centre - height / 2 : 0
    width: root.plate.upright ? root.plate.depth : root.plate.cell
    height: root.plate.upright ? root.plate.cell : root.plate.depth

    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Accessible.onPressAction: root.clicked()

    Item {
        anchors.centerIn: parent
        width: root.size
        height: root.size
        scale: root.fit * (tap.pressed ? 0.92 : root.lit ? 1.07 : 1)
        Behavior on scale {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutBack
            }
        }

        Sigil {
            anchors.centerIn: parent
            radius: root.size / 2
            swift: true
            bare: true
            lit: root.lit
            icon: root.mark ? "" : root.icon
            iconSize: root.size * 0.44
            iconColor: root.lit ? Theme.select : Theme.gold
        }
        RyokuMark {
            visible: root.mark && Theme.ryoku
            anchors.centerIn: parent
            size: root.size * 0.42
            color: root.lit ? Theme.select : Theme.text1
            tip: Theme.accent
        }
        Star {
            visible: root.mark && !Theme.ryoku
            anchors.centerIn: parent
            size: root.size * 0.56
            color: root.lit ? Theme.select : Theme.warmGold
            glow: root.lit ? 0.9 : 0.45
        }
    }
    MouseArea {
        id: tap
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
    }
}
