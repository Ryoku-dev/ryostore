import QtQuick

// Words in a row; the chosen one is circled by hand.
Row {
    id: root
    property var model: []
    property int index: 0
    property real size: 12
    signal chosen(int i)
    spacing: Look.px(20)
    activeFocusOnTab: true
    Keys.onLeftPressed: root.chosen(Math.max(0, index - 1))
    Keys.onRightPressed: root.chosen(Math.min(model.length - 1, index + 1))
    Repeater {
        model: root.model
        Item {
            id: t
            required property string modelData
            required property int index
            readonly property bool on: root.index === index
            width: word.implicitWidth; height: Look.px(root.size * 2.3)
            Accessible.role: Accessible.PageTab; Accessible.name: modelData
            Say { id: word; anchors.verticalCenter: parent.verticalCenter; voice: "micro"; weight: 640; size: root.size; text: t.modelData; color: t.on || press.containsMouse ? Look.paper : Look.dim }
            Scrawl { kind: "circle"; seed: 3 + t.index * 5; anchors.fill: parent; anchors.leftMargin: -Look.px(8) - t.width * 0.05; anchors.rightMargin: anchors.leftMargin; anchors.topMargin: -Look.px(1); anchors.bottomMargin: -Look.px(1); on: t.on; hot: t.on && (press.containsMouse || root.activeFocus) }
            Press { id: press; anchors.fill: parent; anchors.margins: -Look.px(6); onActed: root.chosen(t.index) }
        }
    }
}
