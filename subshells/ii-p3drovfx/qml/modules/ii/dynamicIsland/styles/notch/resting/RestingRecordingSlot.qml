pragma ComponentBehavior: Bound
import QtQuick
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common"
import "../../../../../common/widgets"
import "../../../bubble"

RestingSideSlot {
id: recordingSlot
sideId: "recording"
contentWidth: recordingGlance.preferredWidth

AuxiliaryBubbleContent {
    id: recordingGlance
    anchors.verticalCenter: parent.verticalCenter
    width: recordingGlance.preferredWidth
    activityId: recordingSlot.present || recordingSlot.width > 0.5 ? recordingSlot.sideId : ""
    diameter: face.glanceSize
    glanceOnly: true
}
}
