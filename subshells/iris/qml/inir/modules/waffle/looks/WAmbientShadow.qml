pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

Rectangle {
    id: root

    required property var target
    z: 0

    anchors {
        fill: target
        margins: -border.width
    }

    border.color: Looks.colors.ambientShadow
    border.width: 1
    color: "transparent"
    radius: target.radius + border.width
}
