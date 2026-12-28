import QtQuick
import Quickshell
import inir
import inir.services
import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.common.m3

RippleButton {
    id: root

    property bool vertical: Config.options?.material?.bar?.vertical ?? false
    property bool isMaterial: (Config.options?.material?.bar?.m3?.cornerStyle ?? 0) === 3
    readonly property string screenName: root.QsWindow.window?.screen?.name ?? ""

    implicitWidth: 32
    implicitHeight: 32
    buttonRadius: Appearance.rounding.full

    colBackground: isMaterial ? M3Palette.primaryContainer : "transparent"
    colBackgroundHover: isMaterial ? M3Palette.primaryContainerHover : Appearance.colInkHover
    colRipple: isMaterial ? M3Palette.primaryContainerActive : Appearance.colInkPressed
    colBackgroundToggled: isMaterial ? M3Palette.secondaryContainer : Appearance.colors.colSecondaryContainer
    colBackgroundToggledHover: isMaterial ? M3Palette.secondaryContainerHover : Appearance.colors.colSecondaryContainerHover
    colRippleToggled: isMaterial ? M3Palette.secondaryContainerActive : Appearance.colors.colSecondaryContainerActive
    toggled: ShellLayoutController.sidebarOpenAtSlot("right", screenName)

    onPressed: ShellLayoutController.toggleSidebarAtSlot("right", screenName)

    MaterialSymbol {
        anchors.centerIn: parent
        text: root.toggled ? "right_panel_close" : "right_panel_open"
        iconSize: root.vertical ? 22 : 20
        color: (Config.options?.material?.bar?.m3?.cornerStyle ?? 0) !== 3
            ? Appearance.colors.colPrimary
            : root.toggled
                ? M3Palette.pillInk("sidebarToggle")
                : M3Palette.pillInk("rightSidebarButton")
    }
}
