import QtQuick
import Ryoku.Ui.Singletons
import shell.services
import shell.barkit as Style

// The plate both popups of the dock sit on. It belongs to one icon, stands clear
// of the dock on the dock's edge and fades in from there.
Style.StyleRect {
    id: card

    required property string edge
    // distance from the screen edge, and the icon's center along the dock
    required property real off
    required property real along
    required property bool open
    readonly property real rowHeight: 34
    readonly property real inset: 6
    signal gone()

    x: card.edge === "left" ? card.off : card.edge === "right" ? parent.width - card.off - width
        : Math.round(Math.max(8, Math.min(parent.width - width - 8, card.along - width / 2)))
    y: card.edge === "top" ? card.off : card.edge === "bottom" ? parent.height - card.off - height
        : Math.round(Math.max(8, Math.min(parent.height - height - 8, card.along - height / 2)))
    // runs parallel to the round rows inside
    radius: Theme.designRadius(card.rowHeight / 2 + card.inset, Theme.cuts.small)
    color: Qt.rgba(Theme.surfaceContainerLow.r, Theme.surfaceContainerLow.g, Theme.surfaceContainerLow.b, 0.94)
    border.width: 1
    border.color: Qt.rgba(Theme.outlineVariant.r, Theme.outlineVariant.g, Theme.outlineVariant.b, 0.55)

    transformOrigin: card.edge === "top" ? Item.Top : card.edge === "left" ? Item.Left
        : card.edge === "right" ? Item.Right : Item.Bottom
    property real reveal: 0
    opacity: card.reveal
    scale: 0.94 + 0.06 * card.reveal
    Component.onCompleted: card.reveal = Qt.binding(() => card.open ? 1 : 0)
    Behavior on reveal {
        NumberAnimation {
            duration: Tokens.snap
            easing.type: Tokens.ease
            onRunningChanged: if (!running && !card.open) card.gone()
        }
    }

    // a click between the rows does nothing
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }
}
