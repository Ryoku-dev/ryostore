import QtQuick
import Quickshell
import inir.modules.waffle.looks

Item {
    id: root
    anchors.centerIn: parent
    required property Item realContentItem
    property alias radius: realContent.radius
    property real verticalPadding: Looks.dp(8)
    property real horizontalPadding: Looks.dp(10)
    implicitWidth: realContent.implicitWidth + (Looks.glassActive ? 6 : 4)
    implicitHeight: realContent.implicitHeight + (Looks.glassActive ? 6 : 4)

    WAmbientShadow {
        target: realContent
    }
    
    Rectangle {
        id: realContent
        z: 1
        anchors.centerIn: parent
        implicitWidth: root.realContentItem.implicitWidth + root.horizontalPadding * 2
        implicitHeight: root.realContentItem.implicitHeight + root.verticalPadding * 2
        color: Looks.colors.tooltipSurface
        radius: Looks.radius.medium + Looks.dp(1)
        border.width: 1
        border.color: Looks.glassActive ? Looks.colors.tooltipBorder : Looks.colors.ring

        children: [root.realContentItem]
    }
}
