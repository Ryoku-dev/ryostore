import QtQuick

// A zero-padded counter with the padding greyed: 0042.
Row {
    id: root
    property int value: 0
    property int digits: 4
    property real size: 20
    property string voice: "digits"
    property color color: Look.paper
    property color ghost: Look.mute
    readonly property string plain: String(Math.max(0, value))
    Say { voice: root.voice; size: root.size; text: "0".repeat(Math.max(0, root.digits - root.plain.length)); color: root.ghost; visible: text !== "" }
    Say { voice: root.voice; size: root.size; text: root.plain; color: root.color }
}
