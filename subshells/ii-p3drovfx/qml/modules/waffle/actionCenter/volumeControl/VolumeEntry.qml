import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../../../.."
import "../../../../services"
import "../../../common"
import "../../../common/functions"
import "../../../common/widgets"
import "../../looks"
import ".."

RowLayout {
    id: root
    required property PwNode node
    property alias icon: iconButton.iconName
    property alias monochrome: iconButton.monochrome
    monochrome: false

    PwObjectTracker { // Necessary for useful info to be present in 'node'
        objects: [root.node]
    }

    WPanelIconButton {
        id: iconButton
        iconName: WIcons.audioAppIcon(root.node)
        onClicked: root.node.audio.muted = !root.node?.audio.muted

        FluentIcon {
            id: muteIcon
            visible: root.node?.audio.muted ?? false
            anchors {
                bottom: parent.bottom
                right: parent.right
                margins: -1
            }
            implicitSize: 16
            icon: "speaker-mute"
        }

        WToolTip {
            extraVisibleCondition: iconButton.shouldShowTooltip
            text: Audio.appNodeDisplayName(root.node)
        }
    }

    WSlider {
        Layout.fillWidth: true
        Layout.rightMargin: 10
        value: root.node?.audio.volume ?? 0
        onMoved: root.node.audio.volume = value
    }
}
