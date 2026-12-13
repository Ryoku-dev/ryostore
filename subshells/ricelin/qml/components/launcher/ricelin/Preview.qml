import QtQuick
import shell.services as Platform
import shell.barkit as Bar

Bar.StyleRect {
    implicitWidth: 720
    implicitHeight: 250
    radius: 18
    color: Platform.Theme.surface
    border.width: 1
    border.color: Platform.Theme.outlineVariant
    Column {
        x: 28; y: 28; spacing: 18
        Text { text: "探  Ricelin Search"; color: Platform.Theme.primary; font.family: Platform.Theme.fontPrimary; font.pixelSize: 24 }
        Text { text: "Search applications or calculate"; color: Platform.Theme.onSurface; font.family: Platform.Theme.fontPrimary; font.pixelSize: 18 }
        Text { text: "↑ ↓ select    Enter open    Escape close"; color: Platform.Theme.onSurfaceVariant; font.family: Platform.Theme.mono; font.pixelSize: 13 }
    }
}
