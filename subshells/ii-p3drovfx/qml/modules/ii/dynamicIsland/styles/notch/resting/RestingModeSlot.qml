pragma ComponentBehavior: Bound
import QtQuick
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common"
import "../../../../../common/widgets"
import "../../../bubble"

RestingSideSlot {
id: modeSlot
sideId: "mode"
contentWidth: face.glanceSize

AuxiliaryBubbleContent {
    anchors.verticalCenter: parent.verticalCenter
    width: face.glanceSize
    activityId: face.isPresent("mode") ? "mode" : ""
    diameter: face.glanceSize
    glanceOnly: true
}

MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: {
        if (Modes.activeModeId)
            Modes.openAndReveal("mode", Modes.activeModeId);
        else
            GlobalStates.modesOpen = true;
    }
}
}
