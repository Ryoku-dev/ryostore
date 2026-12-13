import QtQuick
import Quickshell
import shell.services as Platform
import Ryoku.Ui.Singletons

Item {
    id: rootMod
    required property var root
    readonly property color contentColor: root.widgetContentColor("G8", root.seal)

    // "Stay awake" mode active; Theme maps this to the active Ryoku idle backend.
    readonly property bool awake: Platform.Toggles.keepAwake

    visible: awake
    implicitWidth: awake ? 20 : 0
    implicitHeight: 28


    readonly property string tooltipText: I18n.tr("Idle lock disabled")

    Text {
        anchors.centerIn: parent
        text: "\uDB86\uDED6"   // coffee (Nerd Font / JetBrainsMono)
        color: rootMod.contentColor
        font.family: root.mono
        font.pixelSize: 13
    }


    TooltipMixin { id: tip; root: rootMod.root; owner: rootMod; text: rootMod.tooltipText }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true; cursorShape: Qt.PointingHandCursor
        onEntered: tip.show()
        onExited:  { tip.hide() }
        onClicked: {
            tip.hide()
            Platform.Toggles.toggleCaffeine()
        }
    }
}
