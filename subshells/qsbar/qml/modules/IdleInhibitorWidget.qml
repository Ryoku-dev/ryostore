import QtQuick
import Ryoku.Ui.Singletons
import shell.services as Ryoku

Item {
    id: rootMod
    required property var root

    implicitWidth: root.v2ActionIconCellWidth
    implicitHeight: 28

    readonly property bool on: Ryoku.Toggles.keepAwake
    readonly property string tooltipText: on ? I18n.tr("Idle inhibited: ON") : I18n.tr("Idle inhibited: OFF")
    readonly property color contentColor: root.widgetContentColor("G10", root.widgetIconColor)

    UiText {
        anchors.centerIn: parent
        // 󰛨 U+F06E8 = activated / 󰛩 U+F06E9 = deactivated
        text: rootMod.on ? String.fromCodePoint(0xF06E8) : String.fromCodePoint(0xF06E9)
        renderType: Text.QtRendering
        font.family: root.mono
        font.pixelSize: 14
        color: rootMod.on
            ? (root.widgetHasFill("G10") ? rootMod.contentColor : root.seal)
            : rootMod.contentColor
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onEntered: tip.show()
        onExited:  tip.hide()
        onClicked: { tip.hide(); Ryoku.Toggles.toggleCaffeine() }
    }
}
