import QtQuick
import "../kit"

// A grey caption over its rows.
Column {
    id: root
    property string title: ""
    width: parent?.width ?? 0
    spacing: Look.px(10)
    topPadding: Look.px(6); bottomPadding: Look.px(14)
    Say { text: root.title; size: 16; font.weight: Font.Bold; color: Look.mute }
}
