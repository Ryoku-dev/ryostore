pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.waffle.looks

// The worn theme first, then the ones the catalogue leads with, one row of them.
Grid {
    id: themeRow
    Layout.fillWidth: true
    readonly property int fit: Math.max(2, Math.min(5, Math.floor((width + columnSpacing) / (Lattice.s(150) + columnSpacing))))
    columns: themeRow.fit
    columnSpacing: Lattice.space2
    // Settled when the page opens: a pick marks its tile, it never shuffles the row under the pointer.
    property var offered: []
    Component.onCompleted: {
        const worn = ThemePresets.getPreset(ThemeService.currentTheme)
        themeRow.offered = [worn].concat(ThemePresets.presets.filter(preset => preset.id !== worn?.id && preset.id !== "custom")).filter(Boolean)
    }
    Repeater {
        model: themeRow.offered.slice(0, themeRow.fit)
        WThemeTile {
            required property var modelData
            preset: modelData
            width: Math.floor((themeRow.width - themeRow.columnSpacing * (themeRow.columns - 1)) / themeRow.columns)
        }
    }
}
