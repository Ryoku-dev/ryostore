import QtQuick

// What is chosen or under the pointer in a list: light whole at the near end and gone by the far one, never a box.
Rectangle {
    id: root
    property color tone: Lattice.subtleHover
    property real far: 0
    radius: Lattice.radiusControl
    function faded(share: real): color { return Lattice.veil(root.tone, root.tone.a * share) }
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: root.tone }
        GradientStop { position: 0.5; color: root.faded(root.far + (1 - root.far) * 0.5) }
        GradientStop { position: 1; color: root.faded(root.far) }
    }
    Behavior on tone { ColorAnimation { duration: Lattice.quick } }
}
