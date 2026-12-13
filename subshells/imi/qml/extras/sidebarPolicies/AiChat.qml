import QtQuick
import QtQuick.Layouts
import "../.."
import "../../shared"
import "../../shared/common"
import "../../shared/common/widgets"
import "../../shared/services"

Item {
    id: root
    property int entranceTrigger: -1

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - Appearance.spacing.space400, 320)
        spacing: Appearance.spacing.space200

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: Translation.tr("Open Ryoku's command bar to search and run actions.")
            color: Appearance.colors.colOnLayer1
        }
        RippleButton {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: label.implicitWidth + Appearance.spacing.space400
            implicitHeight: Appearance.sizes.minimumTouchTarget
            buttonRadius: Appearance.rounding.normal
            onClicked: {
                GlobalStates.sidebarLeftOpen = false;
                Routes.toggle("ask", GlobalStates.activeLeftSidebarMonitor);
            }
            contentItem: StyledText {
                id: label
                anchors.centerIn: parent
                text: Translation.tr("Open command bar")
            }
        }
    }
}
