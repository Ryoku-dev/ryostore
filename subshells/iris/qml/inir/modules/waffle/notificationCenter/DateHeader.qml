pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

Item {
    id: root
    property bool collapsed
    implicitHeight: Lattice.s(48)
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Lattice.space5
        anchors.rightMargin: Lattice.space4
        LText {
            Layout.fillWidth: true
            text: Translation.locale.toString(DateTime.clock.date, "dddd d MMMM")
            strong: true
        }
        LButton {
            kind: "subtle"
            icon: root.collapsed ? "chevron-up" : "chevron-down"
            tip: root.collapsed ? Translation.tr("Expand") : Translation.tr("Collapse")
            onClicked: root.collapsed = !root.collapsed
        }
    }
}
