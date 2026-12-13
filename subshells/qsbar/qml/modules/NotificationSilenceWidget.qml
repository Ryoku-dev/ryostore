import QtQuick
import Quickshell
import shell.services as Platform
import Ryoku.Ui.Singletons

Item {
    id: rootMod
    required property var root
    readonly property color contentColor: root.widgetContentColor("G8", root.seal)

    readonly property bool silenced: Platform.Toggles.dnd

    visible: silenced
    implicitWidth: silenced ? 20 : 0
    implicitHeight: 28


    readonly property string tooltipText: I18n.tr("Notifications silenced")

    IconText {
        anchors.centerIn: parent
        text: "\uE7F6"   // notifications_off
        color: rootMod.contentColor
        font.pixelSize: 14
    }


    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onEntered: tip.show()
        onExited:  { tip.hide() }
        onClicked: {
            tip.hide()
            Platform.Toggles.toggleDnd()
        }
    }
}
