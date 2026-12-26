import QtQuick
import inir.modules.iris.style

/// The line between two rows of a list: it starts under the words and leaves before the list's far edge, so a list is
/// spaced by it, never caged. Anchor it as any line; its height is its own.
Rectangle {
    property color tone: IrisStyle.hairline
    /// Where along it the line starts to leave.
    property real hold: 0.25
    implicitHeight: 1
    height: 1
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: tone }
        GradientStop { position: hold; color: tone }
        GradientStop { position: 1; color: Qt.alpha(tone, 0) }
    }
}
