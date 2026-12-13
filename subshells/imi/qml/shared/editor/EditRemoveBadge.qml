import "../common"
import "../common/widgets"
import QtQuick
import shell.barkit as HyperionShape
import shell.services as HyperionTheme

/**
 * The small "take this off" badge Edit Mode pins to a bar widget or a dock
 * app: a click is the whole gesture, nothing to confirm - Ctrl+Z is the
 * confirmation.
 */
HyperionShape.StyleRect {
    id: root

    signal clicked()

    width: 16
    height: 16
    radius: HyperionTheme.Theme.designRadius(8, HyperionTheme.Theme.cuts.small)
    color: Appearance.m3colors.m3error

    MaterialSymbol {
        anchors.centerIn: parent
        text: "close"
        iconSize: 12
        color: Appearance.m3colors.m3onError
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
