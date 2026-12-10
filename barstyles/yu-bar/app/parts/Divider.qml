import QtQuick

// A hairline that fades out at both ends.
Rectangle {
    id: root

    property var look

    height: 1
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0.0; color: root.look.alpha(root.look.text, 0) }
        GradientStop { position: 0.18; color: root.look.line }
        GradientStop { position: 0.82; color: root.look.line }
        GradientStop { position: 1.0; color: root.look.alpha(root.look.text, 0) }
    }
}
