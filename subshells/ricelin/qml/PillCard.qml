import shell.barkit as Style
import QtQuick
import QtQuick.Effects
import "Singletons"

/**
 * The pill's body (Pill.qml `body`) on its own: the washi gradient at the pill
 * opacity, its hairline edge, the top sheen and the soft drop shadow. The OSD
 * and toast parts draw on it when they show outside the bar's own pill.
 */
Style.StyleRect {
    id: root

    property real s: 1

    radius: 22 * root.s
    border.width: 1
    border.color: Theme.border
    gradient: Gradient {
        GradientStop { position: 0.0; color: Qt.alpha(Theme.cardTop, Flags.pillOpacity) }
        GradientStop { position: 1.0; color: Qt.alpha(Theme.cardBot, Flags.pillOpacity) }
    }

    layer.enabled: root.visible
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Qt.rgba(0, 0, 0, Theme.shadowOpacity)
        shadowBlur: 0.7
        shadowVerticalOffset: 3 * root.s
    }

    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: root.radius * 0.6
        anchors.rightMargin: root.radius * 0.6
        height: 1
        color: Theme.sheen
    }
}
