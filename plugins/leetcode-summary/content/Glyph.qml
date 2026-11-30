pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Ryoku.PluginKit.Singletons

// The bar host's view: a small LeetCode monogram plus the solved count. Clicking
// toggles the summary panel; a tooltip carries the key numbers. The desktop
// host mounts Card.qml instead; both read the same service instance.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 220
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var stats: service && service.stats ? service.stats : ({})
    readonly property int solved: stats.solved || 0
    readonly property int streak: stats.streak || 0

    implicitWidth: Math.max(22 * root.s, row.implicitWidth)
    implicitHeight: 24 * root.s

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "LC"
            color: (root.active || root.open || hover.containsMouse) ? Theme.accent : Theme.bright
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 11 * root.s
            font.bold: true
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !!service && !!service.showCount
            text: root.solved
            color: Theme.dim
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 11 * root.s
        }
    }

    MouseArea {
        id: hover
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            if (root.pluginApi && root.pluginApi.togglePanel)
                root.pluginApi.togglePanel();
        }
        ToolTip.visible: containsMouse
        ToolTip.text: stats.username
            ? "@" + stats.username + "  ·  " + root.solved + " solved  ·  "
              + (stats.rankText || "-") + " rank  ·  " + root.streak + "d streak"
              + "  ·  " + (stats.acceptance || 0) + "% accept"
            : "LeetCode Summary"
        ToolTip.delay: 450
        ToolTip.timeout: 3000
    }
}
