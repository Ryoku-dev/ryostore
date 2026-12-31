import QtQuick
import "../../../services"
import "../../common"

// Ryoku: upstream gives every plugin widget a window of its own. A Store item has no layer
// of its own, so the desktop widget plugins sit together in one Ryoku widget slot.
Column {
    id: root

    property var screen: null

    spacing: 16

    Repeater {
        model: PluginService.widgetPlugins

        delegate: PluginWidgetHost {
            required property var modelData
            pluginId: modelData.plugin.id
            screen: root.screen
        }
    }

    Rectangle {
        visible: PluginService.widgetPlugins.length === 0
        width: 320
        height: note.implicitHeight + 28
        radius: 14
        color: Theme.of(root.screen).pSurface

        Text {
            id: note
            anchors.centerIn: parent
            width: parent.width - 28
            wrapMode: Text.WordWrap
            horizontalAlignment: Text.AlignHCenter
            text: PluginRepoService.allOff ? "Plugins are off." : "No plugin widgets yet. Get one in Tansu's Settings, About."
            color: Theme.of(root.screen).pInk
            font.family: Theme.of(root.screen).fontFamily
            font.pixelSize: 15
        }
    }
}
