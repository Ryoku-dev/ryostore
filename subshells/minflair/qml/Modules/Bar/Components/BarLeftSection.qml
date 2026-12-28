import QtQuick
import QtQuick.Layouts
import "../../../Core"
import "../../../Core/Components"
import "../../../Core/Services"
import ".."
import "."

Rectangle {
    id: root

    property var mainPanelWidget: null
    property var notificationService: null
    property QtObject mainBar: null
    property real sidePadding: Constants.size3Xl
    property real contentMargin: Constants.sizeLg
    readonly property real targetWidth: contentRow.implicitWidth + root.sidePadding

    height: parent ? parent.height : implicitHeight
    width: targetWidth
    color: "transparent"

    RowLayout {
        id: contentRow

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.contentMargin
        spacing: Constants.sizeXs

        MinflairButton {
            id: minflairBtn

            Layout.alignment: Qt.AlignVCenter
        }

        Workspaces {
            id: workspacesWidget

            Layout.alignment: Qt.AlignVCenter
            availableWidth: (root.mainBar?.width ?? 0) / 2 - Constants.barCenterReserve
                - root.sidePadding - minflairBtn.implicitWidth - contentRow.spacing
                - (appLabel.visible ? appLabel.implicitWidth + contentRow.spacing : 0)
        }

        ActiveApp {
            id: appLabel
            visible: SettingsService.barShowApp && (root.mainBar?.width ?? 0) >= Constants.barAppMinWidth
        }

    }

}
