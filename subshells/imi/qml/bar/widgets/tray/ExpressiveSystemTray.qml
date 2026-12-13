import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import "../../../shared/services"
import "../../../shared/common"
import "../../../shared/common/widgets"

Item {
    id: root
    property bool vertical: false
    property bool isMaterial: true // Forced expressive
    visible: tray.hasItems

    BarWidgetPalette {
        id: palette
        colorMode: Config.options.bar.systray.colorMode
    }

    readonly property real pillPadding: 4
    readonly property real contentW: tray.implicitWidth + pillPadding * 2
    readonly property real contentH: tray.implicitHeight + pillPadding * 2
    readonly property real pillW: vertical ? Appearance.sizes.verticalBarWidth - 8 : Math.max(Appearance.sizes.baseBarHeight - 8, contentW)
    readonly property real pillH: vertical ? Math.max(Appearance.sizes.verticalBarWidth - 8, contentH) : Appearance.sizes.baseBarHeight - 8

    implicitWidth: tray.hasItems ? (vertical ? Appearance.sizes.verticalBarWidth : (pill.visible ? pillW : 0)) : 0
    implicitHeight: tray.hasItems ? (vertical ? (pill.visible ? pillH : 0) : Appearance.sizes.baseBarHeight) : 0

    HyperionShape.StyleRect {
        id: pill
        anchors.centerIn: parent
        color: palette.colBackground
        radius: Appearance.rounding.large
        width: root.pillW
        height: root.pillH
        visible: tray.hasItems

        SysTray {
            id: tray
            anchors.centerIn: parent
            vertical: root.vertical
            circleItems: true
        }
    }
}
