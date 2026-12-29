import QtQuick
import inir.modules.iris.style

// Album under the widgets it does not print itself: its cover, and its inks for the family's own drawing.
Item {
    id: root
    property var face: null
    readonly property color ink: IrisTone.ink
    readonly property color accent: IrisTone.ink
    readonly property color accent2: IrisTone.ink2
    readonly property int bolder: 200
    anchors.fill: parent
    Plate { anchors.fill: parent; face: root.face }
}
