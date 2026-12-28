import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.waffle.looks

// The same interactive level control serves both audio and display brightness.
WBarAttachedPanelContent {
    id: root
    required property string iconName
    property string label: ""
    property real value
    property bool muted: false
    property bool showNumber: true
    property bool canMute: false
    property bool adjustable: true
    signal setLevel(real level)
    signal muteRequested()
    readonly property real shown: Math.max(0, Math.min(1, root.value))

    property Timer timer: Timer {
        id: autoCloseTimer
        running: true
        interval: Config.options?.osd?.timeout ?? 3000
        repeat: false
        onTriggered: {
            if (hover.hovered || slider.pressed) restart()
            else root.close()
        }
    }

    contentItem: WPane {
        anchors.centerIn: parent
        radius: Lattice.liquid ? height / 2 : Lattice.radiusPanel
        screenX: root.panelScreenX + root.visualMargin
        screenY: root.panelScreenY + root.visualMargin
        screenWidth: root._screenW
        screenHeight: root._screenH
        contentItem: Item {
            implicitWidth: Lattice.s(230)
            implicitHeight: Lattice.s(50)
            HoverHandler { id: hover }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Lattice.space3
                anchors.rightMargin: Lattice.space5
                spacing: Lattice.space3
                LButton {
                    visible: root.canMute
                    kind: "subtle"
                    icon: root.iconName
                    tip: root.muted ? Translation.tr("Unmute") : Translation.tr("Mute")
                    onClicked: root.muteRequested()
                }
                LIcon {
                    visible: !root.canMute
                    Layout.leftMargin: Lattice.space3
                    size: Lattice.s(18)
                    name: root.iconName
                }
                WSlider {
                    id: slider
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.preferredWidth: 1
                    enabled: root.adjustable
                    Accessible.name: root.label
                    scrollable: true
                    trackWidth: Lattice.s(4)
                    thumbSize: Lattice.s(18)
                    opacity: root.muted ? 0.6 : 1
                    onMoved: root.setLevel(value)
                    Binding on value {
                        value: root.shown
                        when: !slider.pressed && !slider._userInteracting
                        restoreMode: Binding.RestoreNone
                    }
                }
                LText {
                    visible: root.showNumber
                    Layout.preferredWidth: Lattice.s(28)
                    horizontalAlignment: Text.AlignRight
                    text: String(Math.round(root.value * 100))
                    tabular: true
                    color: root.muted ? Lattice.textSecondary : Lattice.text
                }
            }
        }
    }
}
