import QtQuick
import inir.modules.iris.prism.core

// A wash of light over a line: whole at its near end, gone by the far one (`far`: what is left there). What is chosen,
// pointed or just found wears it, so nothing on the page is boxed in.
Rectangle {
    id: root
    property color tone: PrismTheme.fill
    property real far: 0.08
    property bool upright: false
    radius: PrismTheme.dp(10)
    function faded(share: real): color { return Qt.alpha(root.tone, root.tone.a * share) }
    gradient: Gradient {
        orientation: root.upright ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0; color: root.tone }
        GradientStop { position: 0.45; color: root.faded(root.far + (1 - root.far) * 0.52) }
        GradientStop { position: 1; color: root.faded(root.far) }
    }
    Behavior on tone { ColorAnimation { duration: PrismTheme.ms(140); easing.type: Easing.OutCubic } }
}
