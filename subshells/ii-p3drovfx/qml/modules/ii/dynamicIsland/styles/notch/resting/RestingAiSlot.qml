pragma ComponentBehavior: Bound
import QtQuick
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common"
import "../../../../../common/widgets"
import "../../../bubble"

RestingSideSlot {
id: aiSlot
sideId: "ai"
contentWidth: face.glanceSize

AuxiliaryBubbleContent {
    anchors.verticalCenter: parent.verticalCenter
    width: face.glanceSize
    activityId: face.isPresent("ai") ? "ai" : ""
    diameter: face.glanceSize
    glanceOnly: true
}
}
