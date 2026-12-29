import QtQuick
import inir.services
import inir.modules.waffle.looks
import inir.modules.waffle.state

BarButton {
    id: root

    property string outputName: ""
    checked: WaffleState.taskViewOpen
    squeeze: true
    tip: Translation.tr("Task View")
    onClicked: {
        if (WaffleState.taskViewOpen) WaffleState.taskViewOpen = false
        else WaffleState.openTaskView(root.outputName)
    }

    Item {
        anchors.centerIn: parent
        width: Lattice.s(20)
        height: Lattice.s(18)
        Rectangle {
            anchors.bottom: parent.bottom
            width: Lattice.s(13)
            height: width
            radius: Lattice.radiusIndicator
            color: "transparent"
            border.width: 1
            border.color: Lattice.text
        }
        Rectangle {
            anchors.right: parent.right
            width: Lattice.s(13)
            height: width
            radius: Lattice.radiusIndicator
            color: Lattice.accent
        }
    }
}
