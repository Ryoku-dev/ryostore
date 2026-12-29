import inir.modules.ii.barM3
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.common.m3
import QtQuick

Revealer { // Scroll hint
    id: root
    property string icon
    property string side: "left"
    property string tooltipText: ""
    // Over the bare desktop the hint stands on a plate of its own, readable on any wallpaper.
    property bool plated: false
    readonly property real plateMargin: root.plated ? Appearance.sizes.spacingSmall / 2 : 0
    readonly property real demand: root.vertical ? contentColumn.implicitHeight : contentColumn.implicitWidth + 2 * root.plateMargin

    MouseArea {
        id: mouseArea
        anchors.right: root.side === "left" ? parent.right : undefined
        anchors.left: root.side === "right" ? parent.left : undefined
        implicitWidth: contentColumn.implicitWidth + 2 * root.plateMargin
        implicitHeight: contentColumn.implicitHeight
        property bool hovered: false

        hoverEnabled: true
        onEntered: hovered = true
        onExited: hovered = false
        acceptedButtons: Qt.NoButton

        property bool showHintTimedOut: false
        onHoveredChanged: showHintTimedOut = false
        Timer {
            running: mouseArea.hovered
            interval: 500
            onTriggered: mouseArea.showHintTimedOut = true
        }

        M3ToolTip {
            anchorEdges: BarEdge.inward
            extraVisibleCondition: (tooltipText.length > 0 && mouseArea.showHintTimedOut)
            text: tooltipText
        }

        Rectangle {
            visible: root.plated
            anchors.fill: parent
            radius: Math.min(width, height) / 2
            color: ColorUtils.applyAlpha(Appearance.colors.colLayer0, 1)
        }

        Column {
            id: contentColumn
            anchors {
                fill: parent
                leftMargin: root.plateMargin
                rightMargin: root.plateMargin
            }
            spacing: -5
            MaterialSymbol {
                text: "keyboard_arrow_up"
                iconSize: 14
                color: Appearance.colors.colSubtext
            }
            MaterialSymbol {
                text: root.icon
                iconSize: 14
                color: Appearance.colors.colSubtext
            }
            MaterialSymbol {
                text: "keyboard_arrow_down"
                iconSize: 14
                color: Appearance.colors.colSubtext
            }
        }
    }
}
