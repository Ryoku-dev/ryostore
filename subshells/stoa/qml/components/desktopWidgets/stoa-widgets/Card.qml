import QtQuick
import "../../../kit"

// The ground every widget is printed on.
Item {
    id: root
    property var opts: ({})
    property bool sheet: true
    property real pad: Look.px(16)
    default property alias content: body.data
    Slip { anchors.fill: parent; visible: root.sheet; edge: Look.dim }
    Item { id: body; anchors.fill: parent; anchors.margins: root.pad }
}
