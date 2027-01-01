import QtQuick
import QtQuick.Layouts
import Quickshell
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets

StyledText {
    // Wraps inside the dialog; a long one would push everything under it out of the edge.
    Layout.fillWidth: true
    text: "Dialog Title"
    color: Appearance.colors.colOnSurface
    wrapMode: Text.Wrap
    font {
        family: Appearance.font.family.title
        pixelSize: Appearance.font.pixelSize.title
        variableAxes: Appearance.editorialEverywhere ? ({}) : Appearance.font.variableAxes.title
        weight: Appearance.editorialEverywhere ? Appearance.editorial.titleWeight : Font.Normal
        letterSpacing: Appearance.editorialEverywhere ? Appearance.editorial.titleTracking : 0
    }
}
