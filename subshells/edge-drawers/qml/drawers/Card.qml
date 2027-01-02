import QtQuick
import "kit"

// What a list or a page lies on. Only Ryoku's own style draws it: under a list in
// the designs that box their lists, the others make each row a tile (RowPlate.qml).
// It never changes the height of what is on it.
Item {
    id: card
    required property var cfg
    property bool sheet: false           // not a list: on a card in every design
    property real pad: 0                 // kept clear above and below what is on it
    default property alias content: inner.data
    readonly property bool drawn: card.sheet ? Theme.trim.sheets : Theme.trim.sheets && !Theme.trim.tiled
    readonly property real inset: !card.drawn ? 0 : card.sheet ? 8 : 4

    Plate {
        anchors.fill: parent
        anchors.topMargin: -2
        anchors.bottomMargin: -2
        visible: card.drawn
        style: card.cfg.stripStyle
        part: "card"
    }
    Item {
        id: inner
        anchors.fill: parent
        anchors.topMargin: card.drawn && card.sheet ? card.pad : 0
        anchors.bottomMargin: anchors.topMargin
        anchors.leftMargin: card.inset
        anchors.rightMargin: card.inset
    }
}
