pragma ComponentBehavior: Bound

import QtQuick
import inir.modules.ansi.style

// The way in: the terminal clears its screen cell by cell and writes its name.
Item {
    id: root
    required property var overlay
    readonly property real blur: 0
    readonly property real tint: 0
    readonly property color plate: Tui.bg
    anchors.fill: parent
    property bool entered: false
    readonly property bool lit: !root.overlay._phase && root.entered
    Component.onCompleted: Qt.callLater(() => root.entered = true)
    property int typed: 0
    readonly property string name: "ANSi"
    Timer { interval: Math.max(1, Tui.ms(70)); repeat: true; running: root.lit && root.typed < root.name.length; onTriggered: root.typed++ }

    Item {
        id: sheet
        anchors.fill: parent
        layer.enabled: true
        layer.effect: ShaderEffect {
            property real progress: root.lit ? 1 : 0
            Behavior on progress { NumberAnimation { duration: Math.max(1, Tui.ms(root.overlay._phase ? 260 : 320)); easing.type: Easing.InOutCubic } }
            property real sweep: 0.5
            property vector2d box: Qt.vector2d(sheet.width, sheet.height)
            property vector2d cell: Qt.vector2d(Tui.cw * 4, Tui.ch * 2)
            property color ink: Tui.accent
            fragmentShader: Qt.resolvedUrl("style/dissolve.frag.qsb")
        }
        Rectangle { anchors.fill: parent; color: Tui.bg }
        Row {
            anchors.centerIn: parent
            spacing: Tui.cw * 3
            TBig { text: root.name.slice(0, Math.max(1, root.typed)); size: 3; opacity: root.typed > 0 ? 1 : 0 }
            Rectangle { anchors.bottom: parent.bottom; width: Tui.cw * 6; height: Math.round(Tui.ch / 2) * 3; color: Tui.accent }
        }
    }
}
