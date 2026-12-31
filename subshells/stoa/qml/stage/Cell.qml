import QtQuick
import "../kit"

// A field of the board: hairlines that draw themselves in, and a line of small print at its head when it has something to say.
Plate {
    id: root
    property int order: 0
    property bool ready: true
    property string head: ""
    property string tail: ""
    property real hair: 1
    readonly property bool hot: hover.hovered
    thick: hair
    k: 0
    Component.onCompleted: if (ready) begin.start()
    onReadyChanged: if (ready) begin.start()
    SequentialAnimation { id: begin; PauseAnimation { duration: Look.ms(90 + root.order * 55) } NumberAnimation { target: root; property: "k"; to: 1; duration: Look.ms(520); easing.type: Easing.InOutCubic } }
    HoverHandler { id: hover }
    // the pointer prints the corners in
    Marks { anchors.fill: parent; anchors.margins: -root.pad; arm: Look.px(12) * grow; property real grow: root.hot ? 1 : 0; visible: grow > 0; thick: Look.px(2); Behavior on grow { NumberAnimation { duration: Look.quick; easing.type: Easing.OutCubic } } }
    Say { visible: text !== ""; voice: "micro"; size: 9.5; text: root.head; width: parent.width * 0.62 }
    Say { visible: text !== ""; voice: "micro"; size: 9.5; text: root.tail; anchors.right: parent.right; width: Math.min(implicitWidth, parent.width * 0.5) }
}
