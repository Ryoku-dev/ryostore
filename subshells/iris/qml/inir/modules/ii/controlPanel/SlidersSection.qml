pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.common.functions
import inir.modules.ii.sidebarRight

PanelSurface {
    id: root
    islandSkin: (Config.options?.material?.controlPanel?.style ?? "panel") === "island"
    Layout.fillWidth: true
    implicitHeight: slidersRow.implicitHeight + 12
    readonly property bool compactMode: Config.options?.material?.controlPanel?.compactMode ?? true

    readonly property bool inirEverywhere: Appearance.inirEverywhere
    readonly property bool auroraEverywhere: Appearance.auroraEverywhere

    elevation: 1
    radiusOverride: islandSkin ? -1
        : inirEverywhere ? Appearance.inir.roundingNormal
        : Appearance.zzzEverywhere ? Appearance.zzz.panelRadius
        : Appearance.rounding.normal

    AngelPartialBorder { targetRadius: root.radiusOverride; coverage: 0.45; visible: Appearance.angelEverywhere && !root.islandSkin }

    QuickSliders {
        id: slidersRow
        anchors.fill: parent
        compactSurface: true
    }
}
