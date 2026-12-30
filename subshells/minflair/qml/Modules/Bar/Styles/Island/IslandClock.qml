import QtQuick
import QtQuick.Layouts
import "../../../../Core"
import "../../../../Core/Components"
import "../../../../Core/Services"
import "../../Components"

Item {
    id: root

    property bool clickable: true

    implicitWidth: clockRow.implicitWidth
    implicitHeight: clockRow.implicitHeight
    width: implicitWidth
    height: implicitHeight

    RowLayout {
        id: clockRow

        anchors.centerIn: parent
        spacing: RecorderService.counting ? Constants.sizeXs : 0

        ClockButton {
            clickable: root.clickable
        }

        RecordingIndicator {
            id: recIndicator

            customHeight: Constants.size2Xl
            Layout.alignment: Qt.AlignVCenter
        }

    }

}
