import QtQuick
import inir.modules.iris.prism.core

// The light a sidebar line is lit from when it is the place you are: a short bar in its tone's voice at the line's near
// edge, and the glow it throws into the line. One component, so Home, a chapter and a page are lit the same way.
Item {
    id: root
    property color tone: PrismTheme.navVoice
    property bool shown: false
    width: PrismTheme.dp(22)
    opacity: root.shown ? 1 : 0
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: PrismTheme.ms(180); easing.type: Easing.OutCubic } }

    Rectangle {
        x: PrismTheme.dp(3)
        anchors.verticalCenter: parent.verticalCenter
        width: PrismTheme.dp(18)
        height: Math.min(root.height - PrismTheme.dp(6), PrismTheme.dp(24))
        radius: PrismTheme.dp(6)
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(root.tone, PrismTheme.light ? 0.22 : 0.3) }
            GradientStop { position: 1; color: Qt.alpha(root.tone, 0) }
        }
    }
    Rectangle {
        x: PrismTheme.dp(3)
        anchors.verticalCenter: parent.verticalCenter
        width: PrismTheme.dp(3)
        height: root.shown ? Math.min(root.height - PrismTheme.dp(14), PrismTheme.dp(16)) : 0
        radius: width / 2
        color: root.tone
        Behavior on height {
            enabled: PrismTheme.motion
            NumberAnimation { duration: PrismTheme.ms(240); easing.type: Easing.OutBack; easing.overshoot: 1.6 }
        }
    }
}
