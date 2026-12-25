pragma ComponentBehavior: Bound
import QtQuick
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common"
import "../../../../../common/widgets"
import "../../../bubble"

RestingSideSlot {
id: timerSlot
sideId: "timer"
contentWidth: timerGlance.preferredWidth

AuxiliaryBubbleContent {
    id: timerGlance
    anchors.verticalCenter: parent.verticalCenter
    width: timerGlance.preferredWidth
    activityId: timerSlot.present || timerSlot.width > 0.5 ? timerSlot.sideId : ""
    diameter: face.glanceSize
    glanceOnly: true
}
}
