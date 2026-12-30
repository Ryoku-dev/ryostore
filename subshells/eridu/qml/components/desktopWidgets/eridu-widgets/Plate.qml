import QtQuick
import "../../../kit"

// The black moulded slab every widget sits on.
Item {
    id: root
    property var opts: ({})
    default property alias content: body.data
    Capsule { anchors.fill: parent; radius: Look.px(30); rim: Look.px(6); dotted: true }
    Ear {}
    Item { id: body; anchors.fill: parent; anchors.margins: Look.px(18) }
}
