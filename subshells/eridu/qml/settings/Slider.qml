import QtQuick
import "../kit"

// One preference on a scale, as a percentage. It is written when the hand lets go.
Option {
    id: root
    property string key: ""
    property real from: 0.8
    property real to: 1.3
    width: parent?.width ?? 0
    Slide {
        width: Math.min(Look.px(300), root.width * 0.42); implicitHeight: Look.px(42)
        label: root.label; from: root.from; to: root.to; step: 0.05; format: v => Math.round(v * 100)
        property var held: null
        value: held ?? Prefs[root.key]
        onMoved: v => held = v
        onDone: v => { Prefs.set(root.key, Math.round(v * 100) / 100); held = null }
    }
}
