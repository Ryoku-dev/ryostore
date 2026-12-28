import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks
import inir.modules.waffle.actionCenter

// One sheet: the quick settings, then the bars. Screen Time moved to the footer, by the battery.
BodyRectangle {
    id: root
    implicitWidth: Lattice.s(358)
    color: "transparent"
    implicitHeight: contentLayout.implicitHeight

    ColumnLayout {
        id: contentLayout
        anchors.fill: parent
        spacing: 0

        MainPageBodyToggles {
            id: togglesContainer
            Layout.fillWidth: true
        }

        MainPageBodySliders {
            Layout.fillWidth: true
            Layout.leftMargin: Looks.dp(16)
            Layout.rightMargin: Looks.dp(16)
            Layout.topMargin: Looks.dp(12)
            Layout.bottomMargin: Looks.dp(16)
        }
    }
}
