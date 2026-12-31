import QtQuick

// Muybridge's horse of 1887, fifteen photographs. It runs as hard as the processor does and stands when the desk is still.
Item {
    id: root
    property real load: 0                 // 0 to 1
    property int frame: 6
    readonly property bool go: load > 0.02 && visible && !Look.calm
    implicitWidth: Look.px(150); implicitHeight: width * 2 / 3
    clip: true
    Image {
        source: Look.art("horse"); asynchronous: true; mipmap: true
        width: root.width * 5; height: root.height * 3
        x: -(root.frame % 5) * root.width; y: -Math.floor(root.frame / 5) * root.height
        opacity: Look.dark ? 0.95 : 0
    }
    // on white paper the horse is dark, as it was photographed
    Etching { visible: !Look.dark; width: root.width * 5; height: root.height * 3; source: Look.art("horse"); light: Look.paper; dark: Look.paper; x: -(root.frame % 5) * root.width; y: -Math.floor(root.frame / 5) * root.height }
    Timer { interval: Math.round(180 - 95 * Math.min(1, root.load)); repeat: true; running: root.go; onTriggered: root.frame = (root.frame + 1) % 15 }
}
