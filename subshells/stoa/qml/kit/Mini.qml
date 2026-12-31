import QtQuick

// A poster in small: its word and its figure.
Item {
    id: root
    property var p: Posters.all[0]
    property bool lit: true
    clip: true
    Rectangle { anchors.fill: parent; color: Look.ground }
    Worn { x: parent.width * 0.05; y: x; width: parent.width - 2 * x; height: parent.height * 0.17; text: root.p.word; color: root.p.red ? Look.red : Look.paper }
    Etching { source: Look.art(root.p.art); mode: root.p.mode; whole: true; height: parent.height * 0.78; width: height * aspect; x: (parent.width - width) / 2; y: parent.height * 0.24; light: root.p.red ? "#E0302F" : Look.stone; opacity: root.lit ? 1 : 0.6; Behavior on opacity { NumberAnimation { duration: Look.quick } } }
}
