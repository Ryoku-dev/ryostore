import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

StyledText {
    text: "Section"
    font {
        family: Appearance.font.family.title
        pixelSize: Appearance.font.pixelSize.large
        variableAxes: Appearance.editorialEverywhere ? ({}) : Appearance.font.variableAxes.title
        weight: Appearance.editorialEverywhere ? Appearance.editorial.titleWeight : Font.Normal
        letterSpacing: Appearance.editorialEverywhere ? Appearance.editorial.titleTracking : 0
    }
}
