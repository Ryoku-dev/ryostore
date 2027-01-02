import QtQuick
import "kit"
import "look.js" as Look

// The calendar strip's face (Strip.qml): the date and the time on one line,
// turned along a side edge as the names are, or there `stacked` upright.
Item {
    id: root

    required property date now
    required property string timeFormat
    property string style: "cyber"
    property color ink: Theme.accent
    property bool outlined: false
    property bool vertical: false
    property bool stacked: false
    readonly property bool upright: root.vertical && root.stacked
    readonly property bool turned: root.vertical && !root.stacked

    implicitWidth: root.upright ? stack.implicitWidth : root.turned ? line.implicitHeight : line.implicitWidth
    implicitHeight: root.upright ? stack.implicitHeight : root.turned ? line.implicitWidth : line.implicitHeight

    component Part: Text {
        color: root.ink
        style: root.outlined ? Text.Outline : Text.Normal
        styleColor: Qt.rgba(Theme.cardTop.r, Theme.cardTop.g, Theme.cardTop.b, 0.6)
        font.family: Look.font(root.style, Theme.font)
        font.capitalization: Look.of(root.style).caps ? Font.AllUppercase : Font.MixedCase
        font.pixelSize: 13
        font.weight: Font.Bold
        // digits as wide as each other, so the strip keeps still
        font.features: ({ tnum: 1 })
    }

    Row {
        id: line
        visible: !root.upright
        anchors.centerIn: parent
        rotation: root.turned ? -90 : 0
        spacing: 9
        Part { text: Qt.formatDate(root.now, "ddd d MMM"); font.weight: Font.Medium }
        Part { objectName: "time"; text: Qt.formatTime(root.now, root.timeFormat) }
    }
    Column {
        id: stack
        visible: root.upright
        // hours over minutes; am or pm, if the format has it, below them
        Repeater {
            model: Qt.formatTime(root.now, root.timeFormat).split(/[: ]/)
            Part {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                font.pixelSize: /\d/.test(modelData) ? 14 : 10
                lineHeight: 0.95
            }
        }
        Item { width: 1; height: 5 }
        Repeater {
            model: [Qt.formatDate(root.now, "ddd"), Qt.formatDate(root.now, "d")]
            Part {
                required property string modelData
                anchors.horizontalCenter: parent.horizontalCenter
                text: modelData
                font.pixelSize: 10
                font.weight: Font.Medium
            }
        }
    }
}
