import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.waffle.looks
import inir.modules.waffle.bar

WButton {
    id: root

    readonly property var currentScreen: root.QsWindow?.window?.screen ?? null
    property alias iconName: iconContent.icon
    property alias monochrome: iconContent.monochrome
    implicitWidth: Looks.scaled(40, currentScreen)
    implicitHeight: Looks.scaled(40, currentScreen)

    contentItem: FluentIcon {
        id: iconContent
        anchors.centerIn: parent
        implicitSize: Looks.scaled(18, root.currentScreen)
        icon: root.iconName
    }
}
