import QtQuick

// Counting by hand: four strokes and a bar across.
Row {
    id: root
    property int count: 0
    property color ink: Look.paper
    property int most: 40
    spacing: height * 0.34
    Repeater {
        model: Math.ceil(Math.min(root.most, root.count) / 5)
        Item {
            id: five
            required property int index
            readonly property int n: Math.min(5, root.count - index * 5)
            width: Math.min(4, n) * root.height * 0.26; height: root.height
            Repeater { model: Math.min(4, five.n); Scrawl { required property int index; kind: "line"; width: root.height; height: root.height * 0.2; rotation: 84 + (index * 37 % 9); x: (index + 0.5) * root.height * 0.26 - width / 2; y: root.height / 2 - height / 2; ink: root.ink; thick: Math.max(1.4, root.height * 0.085); seed: five.index * 5 + index; span: 130 } }
            Scrawl { visible: five.n === 5; on: visible; kind: "line"; width: parent.width * 1.25; height: root.height * 0.2; anchors.centerIn: parent; rotation: -22; ink: root.ink; thick: Math.max(1.4, root.height * 0.09); seed: five.index; span: 160 }
        }
    }
}
