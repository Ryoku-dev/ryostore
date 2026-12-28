import QtQuick

// Light laid on the sheet, whole at its near end and gone by the far one: what is chosen or under the pointer wears it,
// so a row is never boxed in.
Rectangle {
    id: root
    property color tone: NihilStyle.fillHover
    property real far: 0
    radius: Math.min(height / 2, NihilStyle.radiusSmall)
    function faded(share: real): color { return Qt.alpha(root.tone, root.tone.a * share) }
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: root.tone }
        GradientStop { position: 0.5; color: root.faded(root.far + (1 - root.far) * 0.48) }
        GradientStop { position: 1; color: root.faded(root.far) }
    }
    Behavior on tone { ColorAnimation { duration: NihilStyle.durationShort } }
}
