import inir.modules.ii.bar as StockBar
import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.m3
import inir.modules.common.widgets
import inir.services
import QtQuick
import Quickshell
import Quickshell.Widgets

// Along a top or bottom bar it is iNiR's two-line app and title stack, which locks both rows to baselines and settles
// the title; on a side bar there is room for the app's icon alone, named on hover. The M3 bar seats it inside a tonal
// pill, so the ink comes down from the group instead of from the layer.
Item {
    id: root
    property bool vertical: BarEdge.vertical
    readonly property bool isMaterial: Config.options.material.bar.m3.cornerStyle === 3
    readonly property string appId: stock.focusedAppId
    implicitWidth: root.vertical ? 32 : Math.min(260 * Appearance.fontSizeScale, stock.contentImplicitWidth + 12)
    implicitHeight: root.vertical ? 32 : Appearance.sizes.baseBarHeight

    StockBar.ActiveWindow {
        id: stock
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        visible: !root.vertical
        titleColor: root.isMaterial ? M3Palette.pillInk("activeWindow") : Appearance.colors.colOnLayer0
        appNameColor: root.isMaterial
            ? ColorUtils.readableSubtext(M3Palette.pillInk("activeWindow"),
                M3Palette.pillContainer("activeWindow"), 0.72)
            : Appearance.colors.colSubtext
    }

    Loader {
        anchors.centerIn: parent
        active: root.vertical
        sourceComponent: Item {
            implicitWidth: 32
            implicitHeight: 32
            IconImage {
                anchors.centerIn: parent
                visible: root.appId.length > 0
                implicitSize: 22
                source: root.appId.length > 0 ? Quickshell.iconPath(AppSearch.guessIcon(root.appId), "image-missing") : ""
            }
            MaterialSymbol {
                anchors.centerIn: parent
                visible: root.appId.length === 0
                text: "desktop_windows"
                iconSize: Appearance.font.pixelSize.larger
                color: root.isMaterial ? M3Palette.pillInk("activeWindow") : Appearance.colors.colOnLayer0
            }
            MouseArea {
                id: iconHover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }
            M3ToolTip {
                text: stock.stableDisplayTitle
                extraVisibleCondition: text.length > 0 && iconHover.containsMouse
                alternativeVisibleCondition: extraVisibleCondition
                anchorEdges: BarEdge.inward
            }
        }
    }
}
