import QtQuick

// The filled run of a slider or meter: thin light at its start that gathers toward its end.
Rectangle {
    id: root
    property color tone: Lattice.accent
    radius: height / 2
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: Lattice.veil(root.tone, root.tone.a * 0.32) }
        GradientStop { position: 0.72; color: root.tone }
        GradientStop { position: 1; color: root.tone }
    }
}
