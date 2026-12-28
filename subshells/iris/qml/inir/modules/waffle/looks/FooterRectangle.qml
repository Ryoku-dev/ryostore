import QtQuick
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

Rectangle {
    Layout.fillHeight: false
    Layout.fillWidth: true
    color: Lattice.footer
    bottomLeftRadius: Math.max(0, Lattice.radiusPanel - 1)
    bottomRightRadius: bottomLeftRadius

    implicitWidth: Lattice.s(358)
    implicitHeight: Lattice.s(47)
}
