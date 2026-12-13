import QtQuick
import Quickshell
import "../../.."
import "../../../services"
import "../../common"
import "."
import "../bar"

WButton {
    id: root

    property alias iconName: iconContent.icon
    property alias iconSize: iconContent.implicitSize
    property alias monochrome: iconContent.monochrome
    implicitWidth: 40
    implicitHeight: 40

    contentItem: Item {
        FluentIcon {
            id: iconContent
            anchors.centerIn: parent
            implicitSize: 18
            icon: root.iconName
        }
    }
}
