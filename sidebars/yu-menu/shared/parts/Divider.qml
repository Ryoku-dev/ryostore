import QtQuick

// A hairline that fades out at both ends.
Rectangle {
    id: root

    property var look

    implicitHeight: 1
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "transparent" }
        GradientStop { position: 0.08; color: root.look.line }
        GradientStop { position: 0.92; color: root.look.line }
        GradientStop { position: 1; color: "transparent" }
    }
}
