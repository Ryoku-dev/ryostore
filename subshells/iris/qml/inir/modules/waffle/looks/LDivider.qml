import QtQuick

// A hairline that fades before it meets the far edge.
Rectangle {
    id: root
    property bool vertical: false

    implicitWidth: vertical ? 1 : Lattice.s(16)
    implicitHeight: vertical ? Lattice.s(16) : 1
    color: Lattice.divider
    gradient: Gradient {
        orientation: root.height > root.width ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0; color: root.color }
        GradientStop { position: 0.6; color: root.color }
        GradientStop { position: 1; color: Lattice.veil(root.color, 0) }
    }
}
