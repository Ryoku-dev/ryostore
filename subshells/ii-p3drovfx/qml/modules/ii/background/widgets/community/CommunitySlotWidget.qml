import QtQuick
import "../../../../../services"
import "../../../../common"
import "../../../../common/widgets"
import ".."

// Ryoku: what a "Community widget" slot shows while no widget by others fills it.
AbstractBackgroundWidget {
    id: root

    implicitWidth: 240
    implicitHeight: 96

    Rectangle {
        anchors.fill: parent
        radius: Appearance.rounding.large
        color: Appearance.colors.colLayer1

        StyledText {
            anchors.fill: parent
            anchors.margins: 12
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: Appearance.colors.colOnLayer1
            text: Translation.tr("A widget made by others goes here. Add one in ii's settings, under Widgets.")
        }
    }
}
