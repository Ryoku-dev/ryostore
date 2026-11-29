pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Shapes
import Ryoku.PluginKit.Singletons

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
    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property int count: root.service ? root.service.count : 0
    readonly property bool showCount: root.service ? root.service.showCount : false
    signal requestClose()

    implicitWidth: 24 * root.s
    implicitHeight: 24 * root.s

    Shape {
        anchors.centerIn: parent
        width: 24
        height: 24
        scale: root.s * 0.78
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: hover.containsMouse ? Theme.bright : Theme.dim
            strokeWidth: 1.5
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: "transparent"
            startX: 6
            startY: 20
            PathLine { x: 18; y: 20 }
            PathMove { x: 12; y: 4 }
            PathLine { x: 12; y: 16 }
            PathLine { x: 15.5; y: 12.5 }
            PathMove { x: 12; y: 16 }
            PathLine { x: 8.5; y: 12.5 }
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
        ToolTip.text: "Recent Downloads" + (root.showCount && root.count > 0
            ? " · " + (root.count > 99 ? "99+" : root.count) + " files" : "")
        ToolTip.delay: 450
        ToolTip.timeout: 3000
    }

    Rectangle {
        visible: root.showCount && root.count > 0
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: badgeLabel.text.length > 2 ? 16 * root.s : 12 * root.s
        height: 12 * root.s
        radius: 6 * root.s
        color: Theme.accent
        Text {
            id: badgeLabel
            anchors.centerIn: parent
            text: root.count > 99 ? "99+" : String(root.count)
            color: Theme.cardBot
            font.family: "JetBrainsMono Nerd Font Mono"
            font.pixelSize: 8 * root.s
            textFormat: Text.PlainText
        }
    }
}
