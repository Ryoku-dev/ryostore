pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../../../../../.."
import "../../../../../../services"
import "../../../../../common"
import "../../../../../common/widgets"
import "../../../bubble"

RestingSideSlot {
id: phoneLinkSlot
sideId: "phoneLink"
contentWidth: phoneLinkGlance.preferredWidth

AuxiliaryBubbleContent {
    id: phoneLinkGlance
    anchors.verticalCenter: parent.verticalCenter
    width: phoneLinkGlance.preferredWidth
    activityId: phoneLinkSlot.present || phoneLinkSlot.width > 0.5 ? phoneLinkSlot.sideId : ""
    diameter: face.glanceSize
    glanceOnly: true
}

MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: {
        const page = GlobalStates.phoneCameraRunning ? "PhoneWebcamPage.qml" : "PhoneMicPage.qml";
        GlobalStates.phoneRequestSubPage = Qt.resolvedUrl(
            Directories.shellPath("modules/ii/sidebarPolicies/phone/" + page));
        GlobalStates.policiesRequestTabIcon = "smartphone";
        GlobalStates.openLeftSidebar();
    }
}
}
