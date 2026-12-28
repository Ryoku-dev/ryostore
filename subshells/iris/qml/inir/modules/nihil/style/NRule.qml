import QtQuick

// The hairline between two rows: it leaves toward the far end instead of closing a box.
Rectangle {
    property bool upright: false
    implicitWidth: 1
    implicitHeight: 1
    gradient: Gradient {
        orientation: upright ? Gradient.Vertical : Gradient.Horizontal
        GradientStop { position: 0; color: Qt.alpha(NihilStyle.text, upright ? 0 : 0.13) }
        GradientStop { position: 0.4; color: Qt.alpha(NihilStyle.text, 0.1) }
        GradientStop { position: 1; color: Qt.alpha(NihilStyle.text, 0) }
    }
}
