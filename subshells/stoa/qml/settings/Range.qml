import QtQuick
import "../kit"

Row_ {
    id: root
    property string key: ""
    property real from: 0
    property real to: 1
    Say { width: Look.px(58); anchors.verticalCenter: parent.verticalCenter; voice: "gothic"; size: 26; text: Math.round(Prefs[root.key] * 100) }
    Rake { width: Look.px(250); anchors.verticalCenter: parent.verticalCenter; label: root.label; from: root.from; to: root.to; step: 0.05; value: Prefs[root.key]; onDone: v => Prefs.set(root.key, v) }
}
