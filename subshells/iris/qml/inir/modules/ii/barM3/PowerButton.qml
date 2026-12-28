import QtQuick
import inir
import inir.services
import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.m3

RippleButton {
    id: root
    property bool isMaterial: Config.options.material.bar.m3.cornerStyle === 3
    property bool vertical: Config.options.material.bar.vertical
    property real buttonPadding: 5

    implicitWidth: 32
    implicitHeight: implicitWidth

    buttonRadius: Appearance.rounding.full
    colBackground: isMaterial ? M3Palette.primary : "transparent"
    colBackgroundHover: isMaterial
        ? ColorUtils.mix(M3Palette.primary, M3Palette.primaryForeground, 0.90)
        : Appearance.colInkHover
    colRipple: isMaterial
        ? ColorUtils.mix(M3Palette.primary, M3Palette.primaryForeground, 0.78)
        : Appearance.colInkPressed

    onPressed: {
        GlobalStates.sessionOpen = !GlobalStates.sessionOpen
    }

    MaterialSymbol {
        anchors.centerIn: parent
        visible: !root.isMaterial
        text: "power_settings_new"
        iconSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colOnLayer0
    }

    MaterialShapeWrappedMaterialSymbol {
        anchors.centerIn: parent
        visible: root.isMaterial
        text: "power_settings_new"
        iconSize: Appearance.font.pixelSize.normal
        color: M3Palette.primaryForeground
        colSymbol: M3Palette.primary
        shape: MaterialShape.Shape.Cookie12Sided
        padding: 2
    }
}
