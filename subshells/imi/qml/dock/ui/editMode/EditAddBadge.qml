import "../.."
import QtQuick
import shell.barkit as HyperionShape
import shell.services as HyperionTheme

/**
 * The counterpart to EditRemoveBadge: the "put this one on" badge Edit Mode
 * pins to a dock app that is only open, not kept. A click is the whole
 * gesture, and Ctrl+Z is the confirmation.
 */
HyperionShape.StyleRect {
    id: root

    signal clicked()

    width: 16
    height: 16
    radius: HyperionTheme.Theme.designRadius(8, HyperionTheme.Theme.cuts.small)
    color: Appearance.colors.colPrimary

    MaterialSymbol {
        anchors.centerIn: parent
        text: "add"
        iconSize: 12
        color: Appearance.colors.colOnPrimary
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
