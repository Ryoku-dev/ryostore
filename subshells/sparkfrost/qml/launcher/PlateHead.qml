import QtQuick
import "../common"

// A heading over a run of things, at their left edge.
Item {
    id: root

    property string text: ""
    // Where the things under it begin.
    property int inset: 5

    Txt {
        x: root.inset
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        font.pixelSize: 15
        weight: Font.DemiBold
    }
}
